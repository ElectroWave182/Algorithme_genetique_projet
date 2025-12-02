class_name Genetique


var evaluation: int
var niveau: Niveau


"Construction du niveau"

func _init (n: Niveau) -> void:
	
	self. niveau = n


"Evaluation du niveau"

func evaluer () -> int:
	
	 # Initialisation
	var score: int = 0
	
	# Parcours des cases
	for ligne in self. niveau. carte:
		for case in ligne:
			match case:
				
				# Score en fonction des cases
				Niveau. typeCase. air:
					score -= 2
				Niveau. typeCase. acier | Niveau. typeCase. bois:
					score -= 1
				Niveau. typeCase. clou:
					score += 2
	
	# On pondère par la largeur de la carte
	score /= len (self. niveau. carte [-1])
	self. evaluation = score
	return score


"Croise ce fils avec un autre"

func croiser (autre: Genetique) -> void:
	
	# On parcourt les paramètres de génération du niveau
	var probaCroisement: float = autre. evaluation / float (autre. evaluation + self. evaluation)
	var attributsAutres: Dictionary = autre. niveau. parametresGenetiques
	for parametre: String in attributsAutres. keys ():
		
		# Et on croise selon une certaine probabilité
		if randf () < probaCroisement:
			self. niveau. parametresGenetiques [parametre] = attributsAutres [parametre]
