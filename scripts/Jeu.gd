class_name Jeu
extends Node2D


const interface = preload ("res://scenes/Introduction.tscn")
const ips:    int = 60
const nbFils: int = 8

static var debut:   bool = true
static var enCours: bool = false
static var joueurA: CharacterBody2D
static var intro: Control
static var descendance: Dictionary
static var tour = Niveau. new ()
static var clous:   TileMapLayer
static var poutres: TileMapLayer


"Permet d'ajouter plusieurs valeurs à une même clef dans un dictionnaire"

static func ajouterDictionnaire (dictionnaire: Dictionary, clef, valeur) -> void:
	
	if dictionnaire. has (clef):
		dictionnaire [clef]. append (valeur)
	else:
		dictionnaire [clef] = [valeur]


"Génère un nouvel étage (lent)"

static func nouvelEtage () -> void:
	
	# Le jeu se met en pause alors qu'on génère de nouveaux embranchements du niveau
	enCours = false
	filsAleatoires ()
	
	# On trie les scores de difficulté correspondants
	var meilleursFils:   Array [Genetique] = []
	var meilleursScores: Array [int] = []
	for score in descendance. keys ():
		meilleursScores. append (score)
	meilleursScores. sort ()
	
	# On garde les embranchements dans le même ordre
	for score: int in meilleursScores:
		for fils in descendance [score]:
			meilleursFils. append (fils)
	
	# On construit la tour avec le meilleur fils
	tour = meilleursFils [-1]. niveau
	majNiveau ()
	
	# On les sélectionne la 1re moitié,
	# et on croise les meilleurs avec les pires de cette moitié
	descendance. clear ()
	var milieu = int (len (meilleursFils) / 2)
	for indice: int in range (1, milieu / 2):
		meilleursFils [-indice]. croiser (meilleursFils [milieu + indice])
		ajouterDictionnaire ( \
			descendance, \
			meilleursFils [-indice]. evaluation, \
			meilleursFils [-indice] \
		)
	
	# Le jeu peut reprendre
	enCours = true


"Génère de nouveaux fils à partir de la tour actuelle"

static func filsAleatoires () -> void:
	
	# On garde la tour actuelle comme base
	var fils: Genetique
	var base: Niveau = tour
	
	# On génère les nouveaux fils
	for _numFils in range (nbFils):
		tour. etage ()
		fils = Genetique. new (tour)
		ajouterDictionnaire (descendance, fils. evaluer (), fils)
		tour = base


"Oriente un clou en fonction des poutres en bois adjacentes"

static func orienter (y: int, x: int) -> int:
	
	# Initialisation
	var taille = Vector2i (len (tour. carte [y]), len (tour. carte))
	var case: Vector2i
	var natureCase: Niveau. typeCase
	
	# Parcours des cases adjacentes
	for decalage: Vector2i in [
		# Case du bas
		Vector2i (0, -1),
		# Case du haut
		Vector2i (0, 1),
		# Case à gauche
		Vector2i (-1, 0),
		# Case à droite
		Vector2i (1, 0)
	]:
		
		# On vérifie les limites de la carte
		case = Vector2i (x + decalage. x, y + decalage. y)
		if  case. y >= 0 \
		and case. x >= 0 \
		and case. y < taille. y \
		and case. x < taille. x:
			natureCase = tour. carte [case. y] [case. x]
			
			# On retrouve l'orientation à l'aide d'une opération
			if natureCase == Niveau. typeCase. bois:
				return (decalage. y + decalage. x + abs (decalage. x)) % 4
	
	# Pas de clou sinon
	return -1


"Applique les changements de carte au véritable niveau"

static func majNiveau () -> void:
	
	# Adaptation du niveau en fonction de la carte
	var decalageY: int = max (0, tour. nbEtagesEnleves) * Niveau. hauteurEtage
	var decalageX: int = tour. nbTronconsEnleves * Niveau. largeurMinEtage
	var tuile: Niveau. typeCase
	for y: int in range (len (tour. carte)):
		for x: int in range (len (tour. carte [y])):
			
			# Case par case
			tuile = tour. carte [y] [x]
			
			# La case est un clou
			if tuile == Niveau. typeCase. clou:
				clous. set_cell (
					Vector2i (decalageX + x, decalageY - y), 0,
					Vector2i (orienter (y, x), tuile)
				)
			
			# La case est une poutre
			else:
				poutres. set_cell (
					Vector2i (decalageX + x, decalageY - y), 0,
					Vector2i (0, tuile)
				)


"Fait apparaitre une poutre en bois sous le joueur"

static func plateformeDepart () -> void:
	
	# Initialisation
	var y: int = Joueur. pointApparition. y
	var x: int = Joueur. pointApparition. x
	
	# Cases de la poutre
	for numCase: int in range (4):
		poutres. set_cell (
			Vector2i (numCase + x - 2, y + 2), 0,
			Vector2i (numCase + round (1 / (numCase + .9)), Niveau. typeCase. bois)
		)
	
	# Cases au dessus de la poutre
	for decalageY: int in range (5):
		for decalageX: int in range (4):
			poutres. set_cell (
				Vector2i (x + decalageX - 2, y + decalageY - 5), 0,
				Vector2i (0, Niveau. typeCase. air)
			)
			clous. set_cell (
				Vector2i (x + decalageX - 2, y + decalageY - 5), 0,
				Vector2i (0, Niveau. typeCase. air)
			)


func _ready () -> void:
	
	# Obtention des noeuds
	clous   = get_node ("clous")
	joueurA = get_node ("joueur")
	poutres = get_node ("poutres")
	
	# Affichage de l'écran d'introduction
	intro = interface. instantiate ()
	add_child (intro)
	
	# Génération du niveau
	nouvelEtage ()
	nouvelEtage ()
	
	# Apparition du joueur
	joueurA. position = Joueur. pointApparition * Niveau. tailleCase
	plateformeDepart ()


func _process (_periode: float) -> void:
	
	# Démarrage du jeu
	if debut \
	and Input. is_anything_pressed ():
		intro. free ()
		debut = false
		enCours = true
