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

## 11/12/2026 : audit du travail de l'IA (phases 0 à 3)

- **Consigne** : relever ce que l'IA a bien ou mal fait depuis le début et en tirer des règles d'or.
- **Produit par l'IA** : relecture des quatre sessions, du code et des notes, puis huit règles dans `CLAUDE.md` (Claude).
- **À corriger** :
  - Les règles générales étaient lues à chaque session, mais pas toujours appliquées : le cadrage n'a été affiché qu'en phase 0.
  - L'IA a écrit tout le code, alors que le projet sert aussi à apprendre.
  - La phase 2 a été déclarée terminée sans partie jouée par l'auteur du projet.
  - Le message aux testeurs demande 10 minutes de jeu, mais il n'y a plus rien à acheter après 5 min 30.
- **Preuve** : constats tirés de l'historique des sessions et du dépôt. Aucun nouveau test en jeu.

## 11/12/2026 : niveau 5 (phase 3)

- **Consigne** : tenir les 10 minutes de jeu demandées aux testeurs, en ajoutant un cinquième niveau.
- **Produit par l'IA** : niveau 5 à 2 700 $ et 0,35 s par bloc dans `Config.luau`, tableur et textes mis en accord (Claude). L'IA avait proposé à l'auteur du projet d'écrire cette ligne ; l'auteur a choisi de déléguer.
- **À corriger** : rien dans le code. La description en ligne sur Roblox et le jeu privé en sont encore à quatre niveaux.
- **Preuve** : testé par Claude, partie neuve dans Studio sans sauvegarde. Niveau 5 acheté 277 s après le niveau 4, pour 270 s prévues, et 10 min 24 s après l'arrivée. Ensuite, un bloc encaissé toutes les 0,36 s environ, sans blocage sur le tapis ni erreur de script. Non testé : téléphone, plusieurs joueurs au niveau 5.

## 11/12/2026 : raretés du fer (phase 4, étape 1)

- **Consigne** : ajouter les quatre variantes du fer (chance, aspect, prix) et un réglage de test. L'auteur du projet voulait écrire lui-même le tirage au hasard ; après une explication comparée à Python, il a choisi de le déléguer.
- **Produit par l'IA** : `Variantes.luau` (aspect et prix), valeurs et réglage de test dans `Config.luau`, tirage dans `Tirage.luau` (Claude).
- **À corriger** :
  - À la cadence maximale, les gros blocs s'empilaient et tombaient du tapis. Les blocs se traversent maintenant.
  - Les couleurs lumineuses viraient au cyan et au jaune. Elles ont été assombries.
- **Remplacé** : le premier code de l'auteur, un bloc bleu-vert sur dix (`if math.random(1, 10) == 5 then bloc.Color = Color3.fromRGB(0, 70, 70) end`), laisse la place aux raretés, comme prévu dans `docs/ressources.md`.
- **Preuve** : testé par Claude dans Studio, sur une copie où les quatre raretés tombent à tour de rôle. Prix encaissés : 5, 50, 1 000 et 10 000 $. Vrai tirage contrôlé sur 20 millions d'essais : 100 024 rares, 965 épiques et 106 légendaires, pour 100 000, 1 000 et 100 attendus. Puis partie jouée avec ce tirage et le réglage de test : les quatre variantes sont sorties, sans erreur de script. Non testé : le téléphone, plusieurs joueurs. Les quatre variantes ont ensuite été vues en jeu et validées par l'auteur.

## 11/12/2026 : machine de traitement (phase 4, étape 2)

- **Consigne** : continuer la phase 4 avec la machine et ses boutons. L'auteur du projet a délégué le code.
- **Produit par l'IA** : cinq machines dans `Config.luau`, un deuxième bouton, une machine visible au bout du tapis, et un seul code d'achat pour tous les boutons dans `Tycoon.server.luau` (Claude).
- **Choix de l'IA** : la couleur de la machine change à chaque achat ; la fiche ne donnait pas d'aspect.
- **Preuve** : testé par Claude dans Studio, avec une ancienne sauvegarde simulée (sans machine) et 25 millions de dollars. Elle se charge, les cinq achats passent, le bloc commun monte de 5 à 10 $ et la machine est enregistrée. Aucune erreur de script. Non testé : le vrai DataStore, le téléphone, plusieurs joueurs. Vu ensuite en jeu par l'auteur.

## 11/12/2026 : cuivre et deuxième chaîne (phase 4, étape 3)

- **Consigne** : enchaîner sur l'étape suivante en l'absence de l'auteur du projet.
- **Produit par l'IA** : deuxième chaîne à gauche (extracteur, tapis, machine), cuivre à débloquer pour 300 $, quatre niveaux de cadence et cinq machines. Le code décrit chaque chaîne et chaque bouton dans une liste, pour ajouter les ressources suivantes sans le recopier (Claude).
- **Choix de l'IA** :
  - Les emplacements passent de 45 à 56 studs d'écart, car un tycoon fait maintenant 48 studs de large.
  - Les étiquettes des boutons ont une taille fixée dans le décor, pour ne pas se chevaucher de loin.
  - Les couleurs des cuivres rares, épiques et légendaires ; la fiche ne donnait que la couleur de base.
- **Preuve** : testé par Claude dans Studio, avec d'anciennes sauvegardes simulées. Cuivre débloqué puis monté au maximum, machine achetée deux fois, achat trop cher refusé. Cuivre commun payé 20 $, puis 28 $ avec le four classique. Les huit variantes ont été payées au bon prix, sans erreur de script. Non testé : le vrai DataStore, le téléphone, plusieurs joueurs avec les nouveaux écarts. Vu ensuite en jeu par l'auteur.

## 11/12/2026 : argent, améthyste et or (phase 4, étape 4)

- **Consigne** : passer à l'étape suivante.
- **Produit par l'IA** : trois ressources, leurs douze variantes et leurs cadences. Toutes les ressources sont maintenant dans une seule liste de `Config.luau` ; le reste du code la parcourt (Claude).
- **Choix de l'IA** :
  - Chaque bouton est à côté de son extracteur, et ce qui n'est pas encore accessible est caché.
  - Le joueur arrive plus en arrière, pour voir toute l'usine.
  - Les couleurs des variantes rares, épiques et légendaires.
- **À corriger** :
  - `argent` désignait déjà la monnaie dans la sauvegarde. Le métal s'appelle `argentMetal`.
  - Les étiquettes devenaient énormes de près et coupaient « 1 200 $ » en deux. Leur taille est limitée et le prix a sa ligne.
- **Preuve** : testé par Claude dans Studio, avec des sauvegardes simulées. Cuivre, argent, améthyste et or débloqués dans l'ordre et montés au maximum ; les vingt variantes payées au bon prix ; début de partie d'un joueur neuf. Aucune erreur de script. Non testé : le vrai DataStore, le téléphone, plusieurs joueurs. Vu ensuite en jeu par l'auteur.

## 11/12/2026 : bonus d'usine (phase 4, étape 5)

- **Consigne** : passer à l'étape suivante.
- **Produit par l'IA** : prospection, filon double, tapis rapide et bottes, dans une liste `BONUS` de `Config.luau` (Claude).
- **Choix de l'IA** : les quatre boutons sont au bout de l'allée centrale et visibles dès le début.
- **À corriger** : la limite de taille des étiquettes posée à l'étape 4 ne marchait pas ; une étiquette prenait la moitié de l'écran de près. Elle est remplacée par une taille maximale en pixels, contrôlée à l'écran.
- **Preuve** : testé par Claude dans Studio, avec une sauvegarde simulée.
  - Prospection ×5, sur 10 millions de tirages : 250 654 rares, contre 50 437 sans bonus.
  - Filon double à 25 % : 32 blocs doublés sur 125.
  - Tapis : 10 puis 16 studs par seconde. Marche : 18 puis 22, conservée après une réapparition.
  - Aucune erreur de script. Non testé : le vrai DataStore, le téléphone, plusieurs joueurs. Vu ensuite en jeu par l'auteur.

## 11/12/2026 : cinq dernières ressources (phase 4, étape 6)

- **Consigne** : passer à l'étape suivante. Le rebirth est mis de côté, car ses règles ne sont pas fixées.
- **Produit par l'IA** : saphir, platine, diamant, iridium et arcite, ajoutés à la liste `RESSOURCES` et au décor. Les 76 achats de la fiche sont en place (Claude).
- **Choix de l'IA** : les couleurs des variantes rares, épiques et légendaires.
- **À corriger** : les étiquettes « au maximum » s'entassaient au loin. Elles ne s'affichent plus que de près.
- **Preuve** : testé par Claude dans Studio, avec une sauvegarde simulée.
  - Prix, cadences, valeurs et noms des dix ressources comparés à la fiche par un script : aucun écart.
  - Passage sur l'arcite verrouillée : aucun achat. Puis déblocage dans l'ordre.
  - Quarante variantes payées au bon prix avec les machines au maximum.
  - 30 à 35 blocs à la fois, serveur à 60 images par seconde.
  - Aucune erreur de script. Non testé : le vrai DataStore, le téléphone, plusieurs joueurs. Vu ensuite en jeu par l'auteur.

## 11/12/2026 : rebirth (phase 4, étape 7)

- **Consigne** : appliquer les règles proposées par Claude et validées par l'auteur (dès l'arcite, on garde les bottes, gains ×2 puis ×3, ×4, sans limite).
- **Produit par l'IA** : le socle, la remise à zéro, le multiplicateur et la colonne « Rebirths » du tableau des scores (Claude).
- **Choix de l'IA** : un appui de 3 secondes, pour ne pas tout effacer par erreur ; les blocs restés sur les tapis disparaissent aussi.
- **À corriger** : un extracteur déjà en attente aurait sorti un bloc d'arcite après le rebirth. La cadence est maintenant relue après l'attente. L'étiquette du socle, trop petite, a été agrandie.
- **Preuve** : testé par Claude dans Studio.
  - Socle absent avant l'arcite ; un appui d'une seconde ne fait rien.
  - Après le rebirth : 0 $, seul le fer tourne, marche toujours à 22. Fer brut payé 10 $ au lieu de 5, puis 15 $ après le deuxième.
  - Vrai DataStore, dans un magasin d'essai séparé (`Essai_phase4`) : les 18 champs écrits puis relus à l'identique dans une autre partie.
  - Aucune erreur de script. Non testé : le téléphone, plusieurs joueurs. Vu ensuite en jeu par l'auteur.

## 11/12/2026 : téléphone et serveur plein (phase 4, étape 8)

- **Consigne** : passer à l'étape suivante, les tests sur téléphone et à plusieurs.
- **Produit par l'IA** : les essais, le compteur d'argent `Compteur.client.luau` et le module partagé `Nombres.luau` (Claude).
- **À corriger** : sur téléphone, l'argent n'était affiché nulle part, car Roblox y cache le tableau des scores. Les noms longs de machines étaient illisibles. Un visiteur voyait « Tout recommencer » sans savoir que le socle n'était pas le sien.
- **Échec** : un serveur et deux joueurs dans Studio demandent plus de mémoire vive que ce PC n'en a de libre. Méthode remplacée par un vrai joueur et cinq joueurs simulés côté serveur.
- **Preuve** : testé par Claude dans Studio.
  - iPhone XR simulé : compteur lisible, appui bref sans effet, appui maintenu qui déclenche le rebirth.
  - Six usines au maximum, environ 200 blocs : 59 à 60 images par seconde pour le serveur et pour l'écran, une fois la partie lancée.
  - Rebirth du joueur 3 : les cinq autres usines ne changent pas.
  - Un visiteur ne peut ni déclencher le rebirth d'un autre ni acheter chez lui.
  - Aucune erreur de script. Non testé : un vrai téléphone, deux vrais joueurs connectés. Vu ensuite en jeu par l'auteur.

## 11/12/2026 : effets de sortie des blocs rares (phase 4, étape 9)

- **Consigne** : passer à l'étape suivante, le dernier contenu prévu dans la fiche.
- **Produit par l'IA** : le reflet des blocs rares, `Annonces.client.luau` et le message du serveur vers les écrans (Claude).
- **Choix de l'IA** : l'effet part à la sortie de l'extracteur, pour qu'on ait le temps d'aller voir le bloc. Les sons sont des notes faites avec un son fourni par Roblox, joué plus ou moins vite.
- **Preuve** : testé par Claude dans Studio, avec des raretés forcées.
  - Commun : rien. Rare : éclats seulement. Épique : message et deux notes. Légendaire : annonce avec le nom du joueur et cinq notes.
  - Son chargé et joué (niveau mesuré par le jeu), mais pas écouté.
  - iPhone XR simulé, usine pleine : messages lisibles, nom du propriétaire affiché sur le socle.
  - Aucune erreur de script. Non testé : la réception par un deuxième joueur, un vrai téléphone. Pas encore vu en jeu par l'auteur.

## 11/12/2026 : contrôle final du contenu (phase 4)

- **Consigne** : finir les ajouts, puis commiter. La mise en forme sera réfléchie ensuite.
- **Produit par l'IA** : `docs/changements.md`, la nouvelle description dans `docs/page-du-jeu.md` et ce contrôle (Claude).
- **À corriger** : une note de musique restait en mémoire si son fichier ne se chargeait pas. Elle est maintenant retirée après 3 secondes dans tous les cas.
- **Preuve** : testé par Claude dans Studio. Une ancienne sauvegarde simulée (argent et niveau du fer) est reprise, les dix ressources se débloquent, le rebirth fonctionne, deux messages au plus s'affichent. Aucune erreur de script.
- **Reste avant de publier** : mise en forme, relecture du code par une session séparée, vrai téléphone et vrais joueurs.
