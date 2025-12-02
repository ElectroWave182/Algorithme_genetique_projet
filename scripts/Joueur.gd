class_name Joueur
extends CharacterBody2D


enum directionLaterale {gauche, centre, droite}

const gravite:       float = 50
const vitesseMarche: float = gravite / 10
const vitesseCourse: float = gravite / 5
const vitesseSaut:   float = gravite / 2

static var pointApparition = Vector2i (10, 1)

var texture: AnimatedSprite2D
var corps: Area2D
var pieds: Area2D
var tete:  Area2D
var estEnLair: bool = true
var libre:     bool = true
var vitesseHorizontale: float = vitesseMarche
var vitesseVerticale:   float = vitesseMarche
var orientation: int
var objectif:    int = pointApparition. y + Niveau. hauteurEtage


"Renvoie le déplacement horizontal d'une seconde"

static func deplacementHorizontal (direction: directionLaterale) -> float:
	
	return (direction - 1) * vitesseMarche


"Renvoie le déplacement vertical d'un saut au bout temps donné"

static func deplacementVertical (temps: float) -> float:
	
	return temps * (vitesseSaut - temps * gravite / 2)


"Changements de vitesse"

func accelerer () -> void:
	self. vitesseHorizontale = vitesseCourse

func ralentir () -> void:
	self. vitesseHorizontale = vitesseMarche


"Détermine les objets qui collisionnent actuellement le joueur"

static func collision (zone: Area2D) -> Array [Node2D]:
	
	# Corps en contact avec le joueur
	var contact: Array [Node2D] = zone. get_overlapping_bodies ()
	
	# On supprime le joueur s'il est en contact avec lui-même
	for indice: int in range (len (contact)):
		if contact [indice]. name == "joueur":
			contact. remove_at (indice)
			return contact
	
	# Sortie si l'on a pas trouvé le joueur
	return contact


"Détermine si un nouvel objet collisionne les pieds du joueur"

func atterrit () -> bool:
	
	if not collision (self. pieds). is_empty () \
	and self. estEnLair:
		self. estEnLair = false
		return true
	return false


"Détermine si plus aucun objet ne collisionne les pieds du joueur"

func decolle () -> bool:
	
	if collision (self. pieds). is_empty () \
	and not self. estEnLair:
		self. estEnLair = true
		return true
	return false


"Détermine si un nouvel objet collisionne la tête du joueur"

func seCogne () -> bool:
	
	if not collision (self. tete). is_empty () \
	and self. libre:
		self. libre = false
		return true
	return false


"Détermine si plus aucun objet ne collisionne la tête du joueur"

func redescend () -> bool:
	
	if collision (self. tete). is_empty () \
	and not self. libre:
		self. libre = true
		return true
	return false


"Changements de hauteur"

func hauteur (periode: float) -> void:

	# Gravité
	if self. estEnLair:
		self. vitesseVerticale += gravite * periode
	
	# Saut
	elif Input. is_action_just_pressed ("sauter"):
		self. vitesseVerticale -= vitesseSaut
	
	# Collision avec une plateforme
	if self. atterrit ():
		self. vitesseVerticale = 0
	self. decolle ()
	
	# Collision avec le plafond
	if self. seCogne ():
		self. vitesseVerticale = 0
	self. redescend ()


"Gère les déplacements du joueur"

func deplacements (periode: float) -> void:

	# Changements d'orientation
	self. orientation = 0
	if Input. is_action_pressed ("droite"):
		self. orientation += 1
	if Input. is_action_pressed ("gauche"):
		self. orientation -= 1
	
	# Changements de vitesse horizontale
	if Input. is_action_just_pressed ("courir"):
		self. accelerer ()
	if Input. is_action_just_released ("courir"):
		self. ralentir ()
	
	# Changements de vitesse verticale
	self. hauteur (periode)
	
	# Déplacement du personnage
	velocity. x = vitesseHorizontale * self. orientation
	velocity. y = self. vitesseVerticale
	velocity *= periode * Jeu. ips ** 2
	move_and_slide ()


"Gère les animations du joueur"

func animer () -> void:
	
	match self. orientation:
		
		# Le joueur va à gauche
		-1:
			self. texture. play ("walk_left")
		
		# Le joueur est statique
		0:
			self. texture. play ("idle_down")
		
		# Le joueur va à droite
		1:
			self. texture. play ("walk_right")


"Déclenche la défaite du joueur s'il est mort"

func verifierMort () -> void:
	
	# Si le personnage est en contact avec des clous
	for contact: Node2D in collision (self. corps):
		if contact. name == "clous":
			
			# C'est perdu !
			position = pointApparition * Niveau. tailleCase
	
	# Si le personnage est en dessous de la tour
	if position. y > 1000:
		
		# C'est perdu !
		position = pointApparition * Niveau. tailleCase


func _ready () -> void:
	
	# Obtention des noeuds
	self. corps   = get_node ("detectionObstacles")
	self. pieds   = get_node ("detectionSol")
	self. tete    = get_node ("detectionPlafond")
	self. texture = get_node ("animations")


func _process (periode: float) -> void:
	
	# Boucle principale
	if Jeu. enCours:
		self. deplacements (periode)
	self. animer ()
	self. verifierMort ()
	
	# Prochain checkpoint
	if not self. estEnLair \
	and self. objectif * Niveau. tailleCase < -position. y:
		self. objectif += Niveau. hauteurEtage
		pointApparition = position / Niveau. tailleCase
		Jeu. nouvelEtage ()
		Jeu. tour. enleverBas ()
		position = pointApparition * Niveau. tailleCase
