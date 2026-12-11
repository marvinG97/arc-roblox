# Arc Roblox

Jeu Roblox de type tycoon, nommé « Arc Tycoon » sur Roblox, codé en Luau avec l'aide d'outils d'IA générative.

**État** : phase 4 en cours. Tout le contenu de `docs/ressources.md` est codé et vu en jeu par l'auteur, sauf les effets de sortie des blocs rares, testés par Claude seulement. Il reste la mise en forme, l'essai sur un vrai téléphone avec de vrais joueurs, et la publication. Les nouveautés sont listées dans `docs/changements.md`. Le jeu est jouable à plusieurs, et l'argent comme les améliorations sont conservés entre deux parties. Il est enregistré sur Roblox en privé ; il n'est pas encore public.

## Le jeu

Un distributeur crée des blocs, un convoyeur les transporte et une machine de traitement les transforme en argent (5 $ par bloc de fer commun au départ). Marcher sur un bouton rouge achète l'amélioration suivante. La chaîne 1 est à droite, la chaîne 2 à gauche. Un bouton n'apparaît que lorsque la ressource précédente est débloquée.

| Ressource | Chaîne | Déblocage | Bloc commun au départ | Cadences suivantes |
| --- | --- | --- | --- | --- |
| Fer | 1 | offert | 5 $ | voir plus bas |
| Cuivre | 2 | 300 $ | 20 $ | 90, 150, 240, 360 $ |
| Argent | 1 | 1 500 $ | 60 $ | 450, 750, 1 200, 1 800 $ |
| Améthyste | 2 | 8 000 $ | 200 $ | 2 400, 4 000, 6 400, 9 600 $ |
| Or | 1 | 40 000 $ | 600 $ | 12 000, 20 000, 32 000, 48 000 $ |
| Saphir | 2 | 200 000 $ | 2 000 $ | 60 000, 100 000, 160 000, 240 000 $ |
| Platine | 1 | 900 000 $ | 6 000 $ | 270 000, 450 000, 720 000, 1,1 M $ |
| Diamant | 2 | 4 M $ | 20 000 $ | 1,2, 2, 3,2, 4,8 M $ |
| Iridium | 1 | 18 M $ | 60 000 $ | 5,4, 9, 14, 22 M $ |
| Arcite | 2 | 80 M $ | 200 000 $ | 24, 40, 64, 96 M $ |

Sauf pour le fer, un bloc sort toutes les 2,5 s au déblocage, puis toutes les 2,1 s, 1,8 s, 1,5 s et 1,2 s.

Cadence du fer :

| Niveau | Prix | Cadence obtenue | Attente avant l'achat |
| --- | --- | --- | --- |
| Départ | | 1 bloc toutes les 1,5 s | |
| 1 | 50 $ | 1,2 s | 15 s |
| 2 | 190 $ | 1 s | 46 s |
| 3 | 450 $ | 0,75 s | 90 s |
| 4 | 1 200 $ | 0,5 s | 180 s |
| 5 | 2 700 $ | 0,35 s | 270 s |

Une meilleure machine abîme moins le produit, donc chaque bloc rapporte plus.

| Machine | Prix, chaîne 1 | Prix, chaîne 2 | Rendement | Fer commun | Cuivre commun |
| --- | --- | --- | --- | --- | --- |
| Broyeur usé | départ | incluse avec le cuivre | 50 % | 5 $ | 20 $ |
| Broyeur réglé | 250 $ | 500 $ | 60 % | 6 $ | 24 $ |
| Four classique | 2 500 $ | 10 000 $ | 70 % | 7 $ | 28 $ |
| Four à arc | 50 000 $ | 250 000 $ | 80 % | 8 $ | 32 $ |
| Four à arc sous vide | 1,2 M $ | 5 M $ | 88 % | 9 $ | 35 $ |
| Raffinerie à plasma | 24 M $ | 100 M $ | 95 % | 10 $ | 38 $ |

Quatre bonus agissent sur toute l'usine. Leurs boutons sont au bout de l'allée centrale.

| Bonus | Effet, niveau par niveau | Prix |
| --- | --- | --- |
| Prospection | chances de rareté ×1,5 / ×2 / ×3 / ×4 / ×5 | 1 000 / 15 000 / 300 000 / 5 M / 60 M $ |
| Filon double | 5 / 10 / 15 / 20 / 25 % de chance qu'un bloc soit payé deux fois | 800 / 12 000 / 200 000 / 4 M / 50 M $ |
| Tapis rapide | 8 → 10 / 12 / 16 studs par seconde | 400 / 20 000 / 600 000 $ |
| Bottes de chantier | marche à 16 → 18 / 20 / 22 studs par seconde | 150 / 5 000 / 100 000 $ |

Le rebirth, sur le socle doré au fond de l'allée, apparaît quand l'arcite est débloquée. Il demande un appui de 3 secondes, remet l'usine et l'argent à zéro (sauf les bottes) et augmente tous les gains pour toujours : ×2, puis ×3, ×4, sans limite.

Un bloc rare sort avec quelques éclats. Un épique affiche un message à son propriétaire, un légendaire une annonce à tout le serveur, avec un son dans les deux cas.

Chaque ressource existe en quatre raretés, avec les mêmes chances. Voici celles du fer ; les autres suivent les mêmes multiplicateurs. Les chances et les valeurs viennent de `docs/ressources.md`.

| Variante | Chance | Payé au départ |
| --- | --- | --- |
| Fer brut (commune) | le reste | 5 $ |
| Fer poli (rare) | 0,5 % | 50 $ |
| Acier bleui (épique) | 0,005 % | 1 000 $ |
| Fer météorique (légendaire) | 0,0005 % | 10 000 $ |

Pour les voir sans attendre, mettre `TEST_RARETES` à `true` dans `Config.luau` : les chances augmentent, dans Studio seulement.

Les prix de la cadence du fer sont calculés dans `docs/economie.xlsx` : prix = attente visée × revenu par seconde, puis arrondi.

L'argent et les achats sont calculés par le serveur. Chaque joueur reçoit son propre tycoon à l'arrivée, parmi six emplacements, et lui seul peut y acheter. Le tycoon est retiré à son départ.

## Sauvegarde

- **Données** : l'argent, le nombre de rebirths et le niveau de chaque amélioration, dans le DataStore de Roblox, sous l'identifiant du joueur.
- **Moments** : au départ du joueur, toutes les 60 s et à la fermeture du serveur.
- **En cas de panne** : trois essais. Si le chargement échoue, le joueur peut jouer, mais rien n'est enregistré pendant cette partie, pour ne pas écraser sa vraie sauvegarde. Le bouton affiche « sauvegarde indisponible ».
- **Limite connue** : un joueur qui change de serveur très vite peut recharger la sauvegarde précédente, car il n'y a pas de verrou entre serveurs.

## Lancer le projet

1. Installer Roblox Studio et [Rokit](https://github.com/rojo-rbx/rokit).
2. Dans ce dossier : `rokit install`, puis `rojo plugin install`.
3. Lancer `rojo serve`.
4. Dans Studio, ouvrir un modèle « Baseplate », puis cliquer sur **Connect** dans le plugin Rojo et accepter la synchronisation.
5. Lancer la partie avec F5, ou choisir « Serveur & Clients » pour simuler plusieurs joueurs.
6. Pour tester la sauvegarde : enregistrer le jeu sur Roblox (Fichier > Sauvegarder sur Roblox), puis activer « Permettre à Studio d'accéder aux services API » dans Paramètres d'expérience > Sécurité.

## Organisation

- `default.project.json` : correspondance entre les fichiers et l'arborescence de Studio.
- `src/client/Compteur.client.luau` : argent affiché à l'écran du joueur, téléphone compris.
- `src/client/Annonces.client.luau` : message et son à la sortie d'un bloc épique ou légendaire.
- `src/shared/Nombres.luau` : écriture des montants, commune au serveur et au joueur.
- `src/server` : scripts exécutés par le serveur.
  - `Config.luau` : réglages de l'économie.
  - `Tirage.luau` : tirage au hasard de la rareté.
  - `Variantes.luau` : aspect et prix de chaque variante.
  - `Sauvegarde.luau` : lecture et écriture des progressions.
  - `Tycoon.server.luau` : boucle de jeu.
  - `BlocCouleur.server.luau` : premier script d'essai (phase 0).
- `docs/tests-joueurs.md` : message aux testeurs et relevé de leurs retours.
- `docs/page-du-jeu.md` : présentation et réglages de la page Roblox.
- `docs/visuels` : icône, miniature et script Python qui les dessine.
- `docs/economie.xlsx` : calcul des prix et des temps d'attente.
- `JOURNAL-IA.md` : consignes données à l'IA, résultats et corrections.
