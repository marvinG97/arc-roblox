# Journal IA

## 11/12/2026 : installation des outils (phase 0)

- **Consigne** : installer Roblox Studio, Rokit et Rojo.
- **Produit par l'IA** : Rokit 1.2.0 et Rojo 7.7.1 installés et vérifiés (Claude).
- **À corriger** : winget a refusé deux fois l'installateur de Studio (empreinte non conforme). Studio a été installé à la main depuis le site officiel ; sa signature « Roblox Corporation » a été contrôlée.

## 11/12/2026 : premier script (phase 0)

- **Consigne** : un bloc qui change de couleur quand on le touche.
- **Produit par l'IA** : projet Rojo et script `BlocCouleur.server.luau` (Claude).
- **À corriger** : rien dans le script. Test en jeu réussi : le bloc change de couleur, et 14 contacts sont enregistrés dans le journal de Studio, sans erreur de script.

## 11/12/2026 : déplacement de Studio sur D: (phase 0)

- **Consigne** : mettre Studio sur D:, où il y a plus d'espace.
- **Produit par l'IA** : script qui copie le dossier, compare les deux versions et crée une jonction (renvoi) sur C: (Claude).
- **À corriger** : deux lancements automatiques interrompus dans le terminal de l'application, remplacés par un fichier à double-cliquer. L'IA a d'abord insisté pour garder Studio sur C: alors que la demande était claire.

## 11/12/2026 : boucle de base du tycoon (phase 1)

- **Consigne** : un distributeur crée des blocs, un convoyeur les transporte, un collecteur les transforme en argent, et l'argent achète une amélioration. Avancer étape par étape, avec une preuve à chaque fois.
- **Produit par l'IA** : `Config.luau`, `Tycoon.server.luau` et les pièces du décor dans `default.project.json` (Claude). Claude a aussi lancé les parties de test dans Studio et lu les journaux.
- **À corriger** :
  - Un joueur immobile sur le bouton ne pouvait pas acheter, car `Touched` ne se déclenche qu'au mouvement. Le serveur vérifie maintenant le bouton à chaque gain.
  - Rojo a placé le distributeur au centre de la carte après un changement de position en direct. Se déconnecter puis se reconnecter dans le plugin a réglé le problème.
  - Rojo a refusé les tailles d'interface écrites en simple liste. Il faut préciser le type `UDim2`.
- **Preuve** : dans la même partie, achat refusé à 35 $, accepté à 50 $ (reste 0 $), puis un bloc toutes les 0,77 s environ au lieu de 1,5 s. Aucune erreur de script dans le journal de Studio.
