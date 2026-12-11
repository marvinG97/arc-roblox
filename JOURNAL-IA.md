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

## 11/12/2026 : sauvegarde de la progression (phase 2)

- **Consigne** : conserver l'argent et les améliorations entre deux parties, sans qu'un chargement raté puisse écraser une sauvegarde existante.
- **Produit par l'IA** : `Sauvegarde.luau` et l'adaptation de `Tycoon.server.luau` (Claude). Claude a aussi enregistré le jeu en privé, activé l'accès de Studio aux API, avec accord préalable, et joué les parties de test.
- **À corriger** :
  - La place de test créée par `rojo build` empile toutes les pièces au centre, donc aucun bloc n'est encaissé. Les tests se font maintenant dans un modèle « Baseplate » connecté à Rojo.
  - À l'enregistrement du jeu, Roblox active d'office le partage de données pour entraîner son IA. Cette option a été désactivée.
- **Preuve** : partie quittée à 175 $, niveau 1 ; même valeur au retour. Panne de lecture simulée alors que 460 $ étaient enregistrés : rien n'a été écrit, et les 460 $ sont revenus à la partie suivante.

## 11/12/2026 : équilibrage des prix (phase 2)

- **Consigne** : fixer les prix à partir du temps d'attente voulu pour chaque achat.
- **Produit par l'IA** : tableur `docs/economie.xlsx` et quatre niveaux de cadence dans `Config.luau` (Claude). Le choix entre un seul achat et quatre niveaux a été fait par l'auteur du projet.
- **À corriger** : le premier prix (50 $) était atteint en 15 s, puis il n'y avait plus rien à acheter. Les attentes passent à 15, 46, 90 et 180 s.
- **Preuve** : niveau 4 acheté 184 s après le niveau 3, pour 180 s prévues. Après relance, 170 $ et le niveau 4 sont conservés. Aucune erreur de script dans le journal de Studio.

## 11/12/2026 : un tycoon par joueur (phase 3)

- **Consigne** : commencer la phase 3 (publication et tests). Avant de publier, régler le cas du deuxième joueur, qui ne pouvait que regarder.
- **Produit par l'IA** : `Tycoon.server.luau` réécrit pour copier un modèle de tycoon à chaque arrivée, six emplacements dans `Config.luau`, une enseigne au nom du joueur et la grille `docs/tests-joueurs.md` (Claude).
- **À corriger** :
  - La première version cherchait un joueur dans la liste des emplacements avec `table.find`, qui s'arrête à la première case vide. Erreur repérée à la relecture, avant le test.
  - L'étiquette du bouton cachait l'enseigne, qui a été relevée.
  - Les pièces empilées au centre (phase 2) venaient de la propriété `Position`, que `rojo build` n'enregistre pas. Le projet utilise maintenant `CFrame`.
- **Preuve** : partie à deux joueurs dans Studio. Chacun gagne son argent ; Player2 achète chez lui, puis reste avec 170 $ sur le bouton de Player1 sans rien dépenser ; il réapparaît chez lui ; à son départ, son emplacement est libéré et Player1 continue. Dans le vrai jeu, la sauvegarde de la phase 2 est reprise (280 $, niveau 4) puis enregistrée à 655 $. Aucune erreur de script. Non testé : plus de deux joueurs à la fois.

## 11/12/2026 : première tentative de publication (phase 3)

- **Consigne** : rendre le jeu public pour les 16 ans et plus.
- **Produit par l'IA** : version publiée en privé et questionnaire de contenu rempli depuis Studio (Claude). Le contrôle d'âge a été fait par l'auteur du projet.
- **À corriger** :
  - L'IA a relancé plusieurs fois la demande de contrôle d'âge, ce qui remplaçait le code QR à scanner. Le code a ensuite été affiché en grand.
  - Roblox refuse la mise en public des comptes trop récents. D'après sa documentation, il faut deux jours d'ancienneté, soit le 13/12/2026.
- **Preuve** : contrôle d'âge accepté ; le jeu reste privé en attendant ce délai.

## 11/12/2026 : serveur plein et page du jeu (phase 3)

- **Consigne** : avancer sur ce qui ne dépend pas du délai de Roblox.
- **Produit par l'IA** : test du serveur plein et texte de présentation `docs/page-du-jeu.md` (Claude).
- **À corriger** : au premier essai, les deux clients de test ont planté faute de mémoire, car trop de fenêtres Studio étaient ouvertes. Le test a réussi après leur fermeture.
- **Preuve** : copie de test à un seul emplacement, deux joueurs. Player2 est mis en attente, reçoit l'emplacement dès le départ de Player1, puis gagne de l'argent.

## 11/12/2026 : nom, icône et miniature (phase 3)

- **Consigne** : proposer une icône et une miniature pour la page du jeu.
- **Produit par l'IA** : script `docs/visuels/generer.py`, qui dessine deux icônes et une miniature à partir du décor du jeu, puis mise en ligne (Claude). L'icône et le nom ont été choisis par l'auteur du projet.
- **À corriger** :
  - Au premier rendu, le titre passait sur le distributeur et des éléments étaient coupés.
  - Le nom « Arc Roblox » n'était pas permis : Roblox interdit son propre nom dans le titre d'un jeu. Il devient « Arc Tycoon ».
- **Preuve** : nom, icône et miniature enregistrés sur la page du jeu, toujours privée.
