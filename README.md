# ⚔️ Maths Monde — La Table de 6

Jeu vidéo 2D side-scrolling runner éducatif pour apprendre la table de multiplication de 6.
Style **heroic fantasy** vectoriel : tombée de la nuit, volcan en éruption, lune géante, dragon volant.

## 🎮 Comment jouer

- **Espace / Clic / Tactile** : sauter
- **Maintenir appuyé en l'air** : planer (descente ralentie)

Un calcul de la table de 6 s'affiche en haut de l'écran. Trois diamants magiques apparaissent avec
3 réponses. Il faut :
- **Toucher le diamant de la bonne réponse** (en courant dessus ou en sautant à travers)
- **Sauter par-dessus les mauvaises réponses** (les toucher fait perdre une vie)

Réponds correctement à toutes les questions du niveau pour remporter la victoire !

## 🏰 Niveaux

| Niveau | Questions | Vitesse | Vies |
|--------|-----------|---------|------|
| 1 — Initiation | 8 | Lente | 3 |
| 2 — Aventure | 10 | Moyenne | 3 |
| 3 — Chevalier | 12 | Rapid | 3 |
| 4 — Légendaire | 15 | Rapide | 2 |

Les niveaux se débloquent en progression. Les meilleurs scores sont sauvegardés localement.

## 🛠️ Tech

- HTML5 Canvas 2D + JavaScript vanilla (aucune dépendance)
- Bruitages générés avec la Web Audio API
- Musique : `assets/music.mp3`

## ▶️ Lancer

Ouvrez `index.html` dans un navigateur, ou servez le dossier :

```bash
python3 -m http.server 8000
# puis http://localhost:8000
```
