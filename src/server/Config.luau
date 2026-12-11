-- Réglages de l'économie, réunis ici pour équilibrer le jeu sans toucher à la logique.
-- Un ModuleScript se charge avec require(), comme un import en Python.

return {
	CADENCE_DEPART = 1.5, -- secondes entre deux blocs
	VITESSE_CONVOYEUR = 8, -- studs par seconde (1 stud = environ 28 cm)
	GAIN_PAR_BLOC = 5,
	DUREE_VIE_BLOC = 30, -- secondes avant suppression d'un bloc perdu
	INTERVALLE_SAUVEGARDE = 60, -- secondes entre deux sauvegardes automatiques

	-- Améliorations achetées l'une après l'autre (une liste de dictionnaires, en Python).
	NIVEAUX = {
		{ prix = 50, cadence = 0.75 },
	},
}
