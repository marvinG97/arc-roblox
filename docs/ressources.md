# Ressources et achats d'Arc Tycoon

Fiche de conception, validée par Joel. Tout est codé : les dix ressources et leurs variantes, les effets de sortie (à la sortie de l'extracteur), les machines des deux chaînes, les quatre bonus et le rebirth. Les durées viennent d'une partie simulée, pas d'une partie jouée.

## 1. La règle

Une ressource sort **brute** de l'extracteur. La machine de traitement, au bout du tapis, la rend vendable, mais elle en abîme une partie.

> **Prix payé = valeur théorique × rareté × rendement de la machine × doublement × rebirth**, arrondi au dollar.

- **Exemple, fer commun :** 10 $ × 50 % = **5 $**, comme dans le jeu actuel.
- **Même bloc, machine au maximum :** 10 $ × 95 % = 9,50 $, payé **10 $**.
- **Fer rare, machine de départ :** 10 $ × 10 × 50 % = **50 $**.

La vente est automatique à la sortie de la machine. Le futur système de vente remplacera seulement cette dernière étape.

## 2. Les quatre raretés

Les mêmes pour toutes les ressources.

| Rareté | Chance de base | Soit | Valeur | Chance au maximum (×5) |
| --- | --- | --- | --- | --- |
| Commune | le reste (99,4945 %) |  | ×1 | le reste |
| Rare | 0,5 % | 1 bloc sur 200 | ×10 | 2,5 % |
| Épique | 0,005 % | 1 bloc sur 20 000 | ×200 | 0,025 % |
| Légendaire | 0,0005 % | 1 bloc sur 200 000 | ×2 000 | 0,0025 % |

Les blocs rares ajoutent environ 6 % aux gains au départ et 32 % avec la chance au maximum. Ils créent des surprises sans casser les prix.

| Rareté | Aspect du bloc | À la sortie |
| --- | --- | --- |
| Commune | couleur de base, mate, taille normale | rien |
| Rare | même couleur plus claire, brillante, taille +10 % | petit reflet |
| Épique | lumineuse, taille +25 %, halo de lumière | son, message au joueur |
| Légendaire | lumineuse, taille +50 %, étincelles et traînée dorée | son, annonce à tout le serveur |

La taille et les effets changent aussi, pas seulement la couleur : la rareté reste lisible sur téléphone et pour les daltoniens.

## 3. Les dix ressources

Les ressources se débloquent dans l'ordre, en alternant entre les deux chaînes. Chacune a son extracteur ; les cinq extracteurs d'une chaîne partagent son tapis et sa machine.

| N° | Ressource | Chaîne | Déblocage | Valeur théorique | Commune payée (50 % → 95 %) |
| --- | --- | --- | --- | --- | --- |
| 1 | Fer | 1 | offert | 10 $ | 5 → 10 $ |
| 2 | Cuivre | 2 | 300 $ | 40 $ | 20 → 38 $ |
| 3 | Argent | 1 | 1 500 $ | 120 $ | 60 → 114 $ |
| 4 | Améthyste | 2 | 8 000 $ | 400 $ | 200 → 380 $ |
| 5 | Or | 1 | 40 000 $ | 1 200 $ | 600 → 1 140 $ |
| 6 | Saphir | 2 | 200 000 $ | 4 000 $ | 2 000 → 3 800 $ |
| 7 | Platine | 1 | 900 000 $ | 12 000 $ | 6 000 → 11 400 $ |
| 8 | Diamant | 2 | 4 000 000 $ | 40 000 $ | 20 000 → 38 000 $ |
| 9 | Iridium | 1 | 18 000 000 $ | 120 000 $ | 60 000 → 114 000 $ |
| 10 | Arcite | 2 | 80 000 000 $ | 400 000 $ | 200 000 → 380 000 $ |

### Valeur théorique par rareté

| Ressource | Commune | Rare | Épique | Légendaire |
| --- | --- | --- | --- | --- |
| Fer | 10 $ | 100 $ | 2 000 $ | 20 000 $ |
| Cuivre | 40 $ | 400 $ | 8 000 $ | 80 000 $ |
| Argent | 120 $ | 1 200 $ | 24 000 $ | 240 000 $ |
| Améthyste | 400 $ | 4 000 $ | 80 000 $ | 800 000 $ |
| Or | 1 200 $ | 12 000 $ | 240 000 $ | 2 400 000 $ |
| Saphir | 4 000 $ | 40 000 $ | 800 000 $ | 8 000 000 $ |
| Platine | 12 000 $ | 120 000 $ | 2 400 000 $ | 24 000 000 $ |
| Diamant | 40 000 $ | 400 000 $ | 8 000 000 $ | 80 000 000 $ |
| Iridium | 120 000 $ | 1 200 000 $ | 24 000 000 $ | 240 000 000 $ |
| Arcite | 400 000 $ | 4 000 000 $ | 80 000 000 $ | 800 000 000 $ |

### Noms et couleurs des variantes

| Couleur de base | Commune | Rare | Épique | Légendaire |
| --- | --- | --- | --- | --- |
| gris rouille `#8A6A5C` | Fer brut | Fer poli | Acier bleui | Fer météorique |
| orange mat `#B8683A` | Cuivre brut | Cuivre poli | Cuivre vert-de-gris | Cuivre solaire |
| gris clair `#A9ADB3` | Argent brut | Argent poli | Argent lunaire | Argent stellaire |
| violet pâle `#8E6BB0` | Améthyste brute | Améthyste taillée | Améthyste royale | Améthyste du vide |
| jaune terne `#C9A227` | Pépite d'or | Or poli | Or rose | Or impérial |
| bleu nuit `#2F4FA3` | Saphir brut | Saphir taillé | Saphir étoilé | Saphir abyssal |
| blanc gris `#D5D8DC` | Platine brut | Platine poli | Platine glacé | Platine polaire |
| blanc bleuté `#BFE6F2` | Diamant brut | Diamant taillé | Diamant bleu | Diamant noir |
| gris acier sombre `#4A4F5A` | Iridium brut | Iridium poli | Iridium irisé | Iridium cosmique |
| cyan électrique `#19C3D9` | Arcite brute | Arcite chargée | Arcite foudroyante | Cœur d'arc |

L'arcite est inventée : c'est un cristal chargé d'électricité, qui donne un sens au nom du jeu.

## 4. Les achats

76 achats au total, contre 5 aujourd'hui.

### Vitesse d'extraction, par ressource

| Ressource | Départ | Niveau 1 | Niveau 2 | Niveau 3 | Niveau 4 | Niveau 5 |
| --- | --- | --- | --- | --- | --- | --- |
| Fer | 1,5 s | 1,2 s : 50 $ | 1,0 s : 190 $ | 0,75 s : 450 $ | 0,5 s : 1 200 $ | 0,35 s : 2 700 $ |
| Cuivre | 2,5 s | 2,1 s : 90 $ | 1,8 s : 150 $ | 1,5 s : 240 $ | 1,2 s : 360 $ |  |
| Argent | 2,5 s | 2,1 s : 450 $ | 1,8 s : 750 $ | 1,5 s : 1 200 $ | 1,2 s : 1 800 $ |  |
| Améthyste | 2,5 s | 2,1 s : 2 400 $ | 1,8 s : 4 000 $ | 1,5 s : 6 400 $ | 1,2 s : 9 600 $ |  |
| Or | 2,5 s | 2,1 s : 12 000 $ | 1,8 s : 20 000 $ | 1,5 s : 32 000 $ | 1,2 s : 48 000 $ |  |
| Saphir | 2,5 s | 2,1 s : 60 000 $ | 1,8 s : 100 000 $ | 1,5 s : 160 000 $ | 1,2 s : 240 000 $ |  |
| Platine | 2,5 s | 2,1 s : 270 000 $ | 1,8 s : 450 000 $ | 1,5 s : 720 000 $ | 1,2 s : 1 100 000 $ |  |
| Diamant | 2,5 s | 2,1 s : 1 200 000 $ | 1,8 s : 2 000 000 $ | 1,5 s : 3 200 000 $ | 1,2 s : 4 800 000 $ |  |
| Iridium | 2,5 s | 2,1 s : 5 400 000 $ | 1,8 s : 9 000 000 $ | 1,5 s : 14 000 000 $ | 1,2 s : 22 000 000 $ |  |
| Arcite | 2,5 s | 2,1 s : 24 000 000 $ | 1,8 s : 40 000 000 $ | 1,5 s : 64 000 000 $ | 1,2 s : 96 000 000 $ |  |

Les prix du fer sont ceux du jeu actuel.

### Rendement de la machine, par chaîne

C'est l'achat qui augmente la valeur des ressources : une meilleure machine abîme moins le produit.

| Machine | Rendement | Perte | Prix chaîne 1 | Prix chaîne 2 |
| --- | --- | --- | --- | --- |
| Broyeur usé (départ) | 50 % | 50 % | offert | incluse avec le cuivre |
| Broyeur réglé | 60 % | 40 % | 250 $ | 500 $ |
| Four classique | 70 % | 30 % | 2 500 $ | 10 000 $ |
| Four à arc | 80 % | 20 % | 50 000 $ | 250 000 $ |
| Four à arc sous vide | 88 % | 12 % | 1 200 000 $ | 5 000 000 $ |
| Raffinerie à plasma | 95 % | 5 % | 24 000 000 $ | 100 000 000 $ |

### Bonus pour toute l'usine

| Bonus | Effet, niveau par niveau | Prix |
| --- | --- | --- |
| Prospection | chance de rareté ×1,5 / ×2 / ×3 / ×4 / ×5 | 1 000 / 15 000 / 300 000 / 5 000 000 / 60 000 000 $ |
| Filon double | 5 / 10 / 15 / 20 / 25 % de chance qu'un bloc soit payé deux fois | 800 / 12 000 / 200 000 / 4 000 000 / 50 000 000 $ |
| Tapis rapide | 8 → 10 / 12 / 16 studs par seconde | 400 / 20 000 / 600 000 $ |
| Bottes de chantier | marche 16 → 18 / 20 / 22 studs par seconde | 150 / 5 000 / 100 000 $ |

Le tapis rapide n'augmente presque pas les gains : il fait arriver les blocs plus tôt et désencombre la chaîne. Les bottes sont un achat de confort.

### Rebirth (règles validées le 11/12/2026)

- **Quand :** dès que l'arcite est débloquée.
- **Ce qui repart de zéro :** l'argent, les extracteurs, les machines et les bonus, sauf les bottes.
- **Effet :** gains ×2 après le premier, puis ×3, ×4, sans limite.

## 5. Ce que donne la simulation

Deux façons de jouer, en revenu moyen : acheter toujours le plus rentable, ou toujours le moins cher.

| Étape | Le plus rentable | Le moins cher |
| --- | --- | --- |
| Cuivre débloqué | 1 min | 3 min |
| Or débloqué | 10 min | 16 min |
| Arcite débloquée | 56 min | 79 min |
| Tout acheté | 70 min | 88 min |
| Plus longue attente | 8 min | 6 min |
| Tout acheté, gains ×2 (après 1 rebirth) | 35 min | 44 min |

- **Raretés vues pendant cette première partie :** environ 500 à 700 rares et 5 à 7 épiques. Environ 40 à 50 % de chances de voir un légendaire.
- **Usine au maximum :** un épique toutes les 6 minutes environ, un légendaire toutes les heures.
- **Non compté :** les déplacements, les hésitations et les blocs perdus. La vraie durée sera plus longue.

## 6. À savoir avant de coder

- **Ce qui change par rapport à la liste validée :** le bloc bleu-vert passe de 1 sur 10 à 1 sur 200, la machine de traitement remplace la presse, et « tout acheté » arrive après plus d'une heure au lieu de 20 minutes.
- **Tests :** prévoir dans `Config.luau` un réglage qui multiplie les chances, sinon un légendaire est presque impossible à voir.
- **Tirage :** un seul nombre au hasard par bloc, comparé d'abord au légendaire, puis à l'épique, puis au rare.
- **Calcul côté serveur :** la ressource, la rareté et le prix sont décidés par le serveur.
- **Sauvegarde :** à ajouter, avec 0 par défaut : niveau des 9 nouveaux extracteurs, des 2 machines et des 4 bonus, plus les rebirths. `argent` et `niveau` (vitesse du fer) restent, dans `Progression_v1`. L'argent reste un nombre entier.
- **Nombre de blocs :** au maximum, environ 30 blocs par joueur sur les tapis, ou 15 avec le tapis rapide, soit jusqu'à 180 à six joueurs. À tester sur téléphone.
- **Place :** cinq extracteurs par tapis de 40 studs, soit un tous les 7 studs environ. À vérifier dans Studio.
- **Affichage :** abréger les grands nombres (1,2 M $), car un légendaire d'arcite vaut 800 millions.

**Ordre conseillé :** raretés sur le fer, puis machine et boutons, puis cuivre, puis les trois ressources suivantes, puis les bonus, puis le reste et le rebirth.
