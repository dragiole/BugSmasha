# Insectes écrasés

Jeu d'action en vue isométrique développé avec **Godot 4.7** (GDScript). Survivez à des vagues d'insectes de plus en plus fortes, améliorez votre personnage à chaque niveau, puis affrontez le boss pour écraser tous les insectes.

## Le jeu

Vous incarnez un survivant attaqué de toutes parts. Éliminez les insectes pour gagner de l'expérience, choisissez vos améliorations et tenez bon jusqu'à l'apparition du portail menant au boss.

### Fonctionnalités

- **Combat à distance**: le personnage tire des projectiles dans la direction où il fait face, avec coups critiques et plusieurs projectiles possibles.
- **Ennemis qui poursuivent le joueur**: intelligence basée sur une machine d'états (repos, poursuite, attaque, mort).
- **Ennemis rares (élites)**: plus résistants et plus dangereux, mais ils rapportent plus de points.
- **Difficulté progressive**: le rythme d'apparition, la vie, l'attaque et l'armure des ennemis augmentent avec le temps.
- **Apparition hors caméra**: les ennemis apparaissent juste hors de l'écran, jamais dans un mur ni dans une zone interdite.
- **Progression**: barre d'expérience, montée de niveau et écran d'améliorations avec raretés (Normal, Rare, Epic, Legendary) et chance.
- **Améliorations**: vie max, attaque, vitesse d'attaque, armure, régénération, chance de critique, dégâts critiques, chance, vitesse de déplacement, distance d'esquive et nombre de projectiles.
- **Esquive** et régénération de vie.
- **Portail et boss**: le portail apparaît après 2 minutes ou dès le niveau 5. Le boss alterne poursuite, charge et tirs en éventail, avec une barre de vie au-dessus de sa tête.
- **Score**: points selon le temps survécu, le niveau atteint et les ennemis tués.
- **Interface complète**: HUD (vie, chrono, jauge d'attaque, XP, score), flèche vers le portail, menu pause, options, instructions, écran Game Over et écran de victoire avec le détail des points.
- **Progression conservée**: le niveau, l'XP et les améliorations passent du monde au niveau du boss.

## Contrôles

| Action | Touche |
| --- | --- |
| Déplacement | `W` `A` `S` `D` ou flèches |
| Attaquer | Clic gauche de la souris |
| Esquive | `Shift` |
| Interagir / entrer dans le portail | `E` |
| Pause | `Échap` |

## Lancer le projet

1. Installez [Godot 4.7](https://godotengine.org/download) (version standard, sans .NET).
2. Clonez le dépôt:
   ```bash
   git clone <url-du-depot>
   ```
3. Ouvrez Godot, cliquez sur **Importer** et sélectionnez le fichier `project.godot`.
4. Lancez le jeu avec **F5**.

## Structure du projet

| Dossier | Contenu |
| --- | --- |
| `scenes/` | Scènes du jeu: menu principal, monde, niveau du boss, joueur, ennemis, boss, portail |
| `scripts/` | Scripts GDScript: joueur, ennemis, machine d'états, boss, HUD, menus, score |
| `assets/` | Sprites, effets visuels (VFX), audio |

## Pour les développeurs

Touches de test, actives seulement dans l'éditeur ou en build de débogage:

| Touche | Effet |
| --- | --- |
| `F10` | Monter d'un niveau |
| `F9` | Tuer le joueur |
| `P` | Faire apparaître le portail |
| `K` | Tuer le boss (dans son niveau) |

## Technologies

- Godot 4.7
- GDScript

## Auteur

Projet réalisé dans le cadre d'un cours de développement de jeu vidéo.
