# Arc Roblox

Jeu Roblox de type tycoon, nommé « Arc Tycoon » sur Roblox, codé en Luau avec l'aide d'outils d'IA générative.

**État** : phase 3 en cours. Le jeu est jouable à plusieurs, et l'argent comme les améliorations sont conservés entre deux parties. Il est enregistré sur Roblox en privé ; il n'est pas encore public.

## Le jeu

Un distributeur crée des blocs, un convoyeur les transporte et un collecteur les transforme en argent (5 $ par bloc). Marcher sur le bouton rouge achète le niveau de cadence suivant.

| Niveau | Prix | Cadence obtenue | Attente avant l'achat |
| --- | --- | --- | --- |
| Départ | | 1 bloc toutes les 1,5 s | |
| 1 | 50 $ | 1,2 s | 15 s |
| 2 | 190 $ | 1 s | 46 s |
| 3 | 450 $ | 0,75 s | 90 s |
| 4 | 1 200 $ | 0,5 s | 180 s |

Les prix sont calculés dans `docs/economie.xlsx` : prix = attente visée × revenu par seconde, puis arrondi.

L'argent et les achats sont calculés par le serveur. Chaque joueur reçoit son propre tycoon à l'arrivée, parmi six emplacements, et lui seul peut y acheter. Le tycoon est retiré à son départ.

## Sauvegarde

- **Données** : l'argent et le niveau de cadence, dans le DataStore de Roblox, sous l'identifiant du joueur.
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
- `src/server` : scripts exécutés par le serveur.
  - `Config.luau` : réglages de l'économie.
  - `Sauvegarde.luau` : lecture et écriture des progressions.
  - `Tycoon.server.luau` : boucle de jeu.
  - `BlocCouleur.server.luau` : premier script d'essai (phase 0).
- `docs/tests-joueurs.md` : message aux testeurs et relevé de leurs retours.
- `docs/page-du-jeu.md` : présentation et réglages de la page Roblox.
- `docs/visuels` : icône, miniature et script Python qui les dessine.
- `docs/economie.xlsx` : calcul des prix et des temps d'attente.
- `JOURNAL-IA.md` : consignes données à l'IA, résultats et corrections.
