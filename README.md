# Arc Roblox

Jeu Roblox de type tycoon, codé en Luau avec l'aide d'outils d'IA générative.

**État** : phase 1 terminée. La boucle de base est jouable en local. L'argent n'est pas encore sauvegardé entre deux parties.

## Le jeu

Un distributeur crée des blocs, un convoyeur les transporte et un collecteur les transforme en argent. À 50 $, marcher sur le bouton rouge double la cadence.

| Réglage | Valeur |
| --- | --- |
| Cadence de départ | 1 bloc toutes les 1,5 s |
| Gain par bloc | 5 $ |
| Prix de l'amélioration | 50 $ (10 blocs) |
| Cadence améliorée | 1 bloc toutes les 0,75 s |

L'argent et les achats sont calculés par le serveur. Il y a un seul tycoon, attribué au premier joueur arrivé.

## Lancer le projet

1. Installer Roblox Studio et [Rokit](https://github.com/rojo-rbx/rokit).
2. Dans ce dossier : `rokit install`, puis `rojo plugin install`.
3. Lancer `rojo serve`.
4. Dans Studio, ouvrir un modèle « Baseplate », puis cliquer sur **Connect** dans le plugin Rojo et accepter la synchronisation.
5. Lancer la partie avec F5.

## Organisation

- `default.project.json` : correspondance entre les fichiers et l'arborescence de Studio.
- `src/server` : scripts exécutés par le serveur.
  - `Config.luau` : réglages de l'économie.
  - `Tycoon.server.luau` : boucle de jeu.
  - `BlocCouleur.server.luau` : premier script d'essai (phase 0).
- `JOURNAL-IA.md` : consignes données à l'IA, résultats et corrections.
