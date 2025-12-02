class_name Niveau


enum typeCase {vide, air, acier, bois, clou}

const hauteurEtage:    int = 20
const largeurMinEtage: int = 20
const tailleCase:      int = 48
const limiteChangement: float = 2

var carte: Array [Array] = []
var parametresGenetiques: Dictionary = {
	"probaBois":  .2,
	"probaAcier": .2,
	"probaClou":  .1,
}
var y: float = Joueur. pointApparition. y
var x: float = Joueur. pointApparition. x
var nbEtagesEnleves:   int = -3
var nbTronconsEnleves: int = 0


"Génère un premier étage vide"

func _init () -> void:

	self. etageVide ()


"Affiche l'état de la carte"

func _to_string () -> String:
	
	var apercu: String = ""
	for ligne: Array in self. carte:
		apercu += "". join (ligne) + '\n'
	
	return apercu


"Initialise des cases pour un nouvel étage"

func etage () -> void:
	
	# On met l'état des cases à "vide"
	var yFin: int = len (self. carte)
	var xFin: int = len (self. carte [-1])
	self. etageVide (xFin)
	
	# On simule des sauts du personnage
	while self. y < yFin:
		self. trajectoireSaut ()
		self. atterrir ()
	
	# Et enfin, on remplit la carte aléatoirement par les objets restants
	self. enleverDroite ()
	self. enleverGauche ()
	self. poutres ()


"Enlève la partie droite de l'étage pour des questions de performance"

func enleverGauche () -> void:
	
	# On ne supprime des cases que sur les 2 derniers étages
	var taille:  int = len (self. carte)
	var fin:     int = taille - hauteurEtage
	var debut:   int = fin    - hauteurEtage
	
	# On continue jusqu'à trouver un tronçon utilisé
	var vide: bool = true
	while vide:
		for ligne: int in range (debut, fin):
			vide = vide \
			and self. carte [ligne] [largeurMinEtage - 1]
		
		# En enfin, on supprime le tronçon s'il est vide
		if vide:
			self. x -= largeurMinEtage
			self. nbTronconsEnleves += 1
			for ligne: int in range (debut, taille):
				for colonne: int in range (largeurMinEtage):
					self. carte [ligne]. remove_at (colonne)


"Enlève la partie droite de l'étage pour des questions de performance"

func enleverDroite () -> void:
	
	# On ne supprime des cases que sur les 2 derniers étages
	var taille:  int = len (self. carte)
	var fin:     int = taille - hauteurEtage
	var debut:   int = fin    - hauteurEtage
	
	# On continue jusqu'à trouver un tronçon utilisé
	var vide: bool = true
	while vide:
		for ligne: int in range (debut, fin):
			vide = vide \
			and self. carte [ligne] [len (self. carte [-1]) - largeurMinEtage]
		
		# En enfin, on supprime le tronçon s'il est vide
		if vide:
			for ligne: int in range (debut, taille):
				self. carte [ligne]. resize (len (self. carte [-1]) - largeurMinEtage)


"Enlève l'étage du bas pour des questions de performance"

func enleverBas () -> void:
	
	# On laisse une marge de 3 étages dans laquelle le joueur va évoluer
	if self. nbEtagesEnleves >= 0:
		self. y -= hauteurEtage
		for ligne: int in range (hauteurEtage):
			self. carte. remove_at (ligne)
	self. nbEtagesEnleves += 1


"Initialise des cases vides pour un nouvel étage"

func etageVide (largeurEtage: int = largeurMinEtage) -> void:
	
	for _ligne in range (hauteurEtage):
		self. carte. append ([])
		for _colonne in range (largeurEtage):
			self. carte [-1]. append (typeCase. vide)


"Rajoute des colonnes vides à droite de la carte"

func agrandirDroite () -> void:
	
	for ligne: int in range (len (self. carte)):
		for _colonne in range (largeurMinEtage):
			self. carte [-ligne - 1]. append (typeCase. vide)


"Insère des colonnes vides à gauche de la carte"

func agrandirGauche () -> void:
	
	Joueur. pointApparition. x += largeurMinEtage
	for ligne: int in range (len (self. carte)):
		for _colonne in range (largeurMinEtage):
			self. carte [-ligne - 1]. insert (0, typeCase. vide)


"Remplit un carré de 3x3 d'air"

func carre (caseY: int, caseX: int) -> void:
	
	# Initialisation
	var carreY: int
	var carreX: int
	
	# Carré de 3x3
	for decalageY: int in range (-1, 2):
		for decalageX: int in range (-1, 2):
			
			# Nouvelle case d'air si l'on n'est pas sorti de la carte
			carreY = caseY + decalageY
			carreX = caseX + decalageX
			if  carreX >= 0 \
			and carreX < len (self. carte [carreY]):
				self. carte [carreY] [carreX] = typeCase. air


"Remplit des cases d'air (immuables) selon la trajectoire d'un saut,
et pose des plateformes aux points d'atterrissage"

func trajectoireSaut () -> void:
	
	# On génère un déplacement horizontal aléatoire
	var derniereDirection: int = Joueur. directionLaterale. size () - 1
	var direction: int = randi_range (0, derniereDirection)
	var duree: float = randf_range (0, limiteChangement)
	var nouveauX: float = self. x + Joueur. deplacementHorizontal (direction) * duree
	
	# On vérifie si l'on dispose d'assez de largeur à gauche, et l'on se décale sinon
	if nouveauX < 0:
		nouveauX += largeurMinEtage
		self. x  += largeurMinEtage
		self. agrandirGauche ()
	
	# On vérifie si l'on dispose d'assez de largeur à droite
	if nouveauX >= len (self. carte [-1]):
		self. agrandirDroite ()
	
	# Parcours des cases sur la trajectoire
	var temps: float
	var xGauche: float = min (self. x, nouveauX)
	var xDroite: float = max (self. x, nouveauX)
	var caseY: int
	for caseX: int in range (xGauche, xDroite):
		
		# Calcul de la coordonnée verticale
		temps = abs (self. x - caseX) / Joueur. vitesseCourse
		caseY = Joueur. deplacementVertical (temps) + self. y
		
		# Cases d'air
		self. carre (caseY, caseX)
	
	# On actualise le déplacement
	temps = abs (self. x - nouveauX) / Joueur. vitesseCourse
	self. y += Joueur. deplacementVertical (temps)
	self. x = nouveauX


"Pose de l'acier ou du bois (immuables) sous une trajectoire de saut"

func atterrir () -> void:
	
	if self. x > len (self. carte [int (self. y)]):
		print (self)
	
	# Après un saut, on regarde au dessous
	while self. carte [int (self. y)] [int (self. x)] == typeCase. air \
	and self. y >= 1:
		self. y -= 1
	
	# Et l'on pose une plateforme d'atterrissage
	var plateforme: int = typeCase. acier + randi_range (0, 1)
	self. carte [int (self. y)] [int (self. x)] = plateforme


"Décide aléatoirement de placer un clou sur la case indiquée,
si celle-ci est vide"

func clou (caseY: int, caseX: int) -> void:
	
	var bordDroite: int = len (self. carte [caseY])
	if  0 <= caseY \
	and 0 <= caseX \
	and caseX < bordDroite \
	and randf () < self. parametresGenetiques ["probaClou"] \
	and self. carte [caseY] [caseX] == typeCase. vide:
		self. carte [caseY] [caseX] = typeCase. clou


"Met aléatoirement des poutres à la place du vide"

func poutres () -> void:
	
	# On parcourt l'étage actuel
	var derniereLigne: int = len (self. carte) - hauteurEtage
	for ligne: int in range (derniereLigne - hauteurEtage, derniereLigne):
		for colonne: int in range (len (self. carte [ligne])):
			
			# On place des poutres en bois là où il y a du vide
			if self. carte [ligne] [colonne] == typeCase. vide:
				if randf () < self. parametresGenetiques ["probaBois"]:
					self. carte [ligne] [colonne] = typeCase. bois
					
					# Et l'on place éventuellement des clous autour
					clou (ligne - 1, colonne)
					clou (ligne + 1, colonne)
					clou (ligne, colonne - 1)
					clou (ligne, colonne + 1)
				
				# Ou des poutres en acier
				elif randf () < self. parametresGenetiques ["probaAcier"]:
					self. carte [ligne] [colonne] = typeCase. acier
				
				# Ou sinon de l'air
				else:
					self. carte [ligne] [colonne] = typeCase. air
