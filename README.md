# ⚔️ Maths Monde — La Table de 6

Jeu vidéo 2D **side-scrolling runner** éducatif pour apprendre la table de multiplication de 6,
fait avec **Godot 4.4.1** (comme les autres jeux Maths Monde).

Style **heroic fantasy** : tombée de la nuit, volcan en éruption, lune géante, dragon volant,
chevalier enfant avec cape au vent et épée magique. Palette et univers de la chaîne Maths Monde.

## 🎮 Comment jouer

- **Espace / Flèche haut / W / Clic / Tactile** : sauter
- **Maintenir appuyé en l'air** : planer (descente ralentie)

Un calcul de la table de 6 s'affiche en haut de l'écran. Trois diamants magiques apparaissent
avec 3 réponses :
- **Toucher le diamant de la bonne réponse** (en courant dessus ou en sautant à travers)
- **Sauter par-dessus les mauvaises réponses** : les toucher fait perdre une vie

Réponds correctement à toutes les questions du niveau pour remporter la victoire !
Des combos augmentent les points gagnés.

## 🏰 Niveaux

| Niveau | Questions | Vitesse | Vies |
|--------|-----------|---------|------|
| 1 — Initiation | 8 | Lente | 3 |
| 2 — Aventure | 10 | Moyenne | 3 |
| 3 — Chevalier | 12 | Rapide | 3 |
| 4 — Légendaire | 15 | Très rapide | 2 |

Les niveaux se débloquent en progression. Les meilleurs scores sont sauvegardés
(localStorage sur le web, `user://` sur desktop).

## 🛠️ Technique

- **Moteur** : Godot 4.4.1, GDScript, renderer `gl_compatibility`
- **Graphismes** : 100 % procéduraux (`_draw()`), aucune image de décor requise
- **Audio** : musique MP3 (`assets/music.mp3`) + bruitages synthétisés en `AudioStreamWAV`
- **Polices** : Pirata One & Uncial Antiqua (Google Fonts, licence OFL)

### Structure

```
project.godot          Configuration du projet (autoloads Audio & Store)
export_presets.cfg     Preset d'export Web
scenes/main.tscn       Scène d'entrée
scripts/
  main.gd              Menu, panneaux niveaux/scores, écrans de fin
  game.gd              Logique du runner (physique, vagues, collisions)
  background.gd        Parallaxe heroic fantasy procédural
  knight.gd            Chevalier animé procédural
  diamond.gd           Diamants de réponses
  fx.gd                Particules magiques et confettis
  hud.gd               Score, vies, question, combo
  fancy_button.gd      Boutons style Maths Monde
  theme_mm.gd          Palette, polices, niveaux
  quiz.gd              Génération des questions de la table de 6
  audio_mm.gd          Autoload Audio (musique + synthèse des bruitages)
  storage.gd           Autoload Store (scores et progression)
assets/
  music.mp3            Musique du jeu
  fonts/               Polices fantasy
.github/workflows/export-web.yml   Export web + publication GitHub Pages
```

## ▶️ Lancer en local

Ouvrez le projet avec Godot 4.4.1 et lancez la scène `scenes/main.tscn`,
ou en ligne de commande :

```bash
godot --path .
```

## 🌐 Publication (GitHub Pages)

Le workflow `.github/workflows/export-web.yml` installe Godot 4.4.1, exporte le jeu
au format Web et le publie sur GitHub Pages à chaque push sur `main`.

Dans les réglages du repository : **Settings → Pages → Build and deployment →
Source : GitHub Actions**.

URL du jeu : https://mathsmonde-education.github.io/jeu-table-de-6/
