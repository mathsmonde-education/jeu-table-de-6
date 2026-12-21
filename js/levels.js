// Configuration des niveaux de la table de 6
const LEVELS = [
  {
    id: 1,
    name: 'Niveau 1 — Initiation',
    multiplierRange: [1, 5],   // questions de 6x1 à 6x5
    speed: 280,
    spawnInterval: 2600,
    questionsPerLevel: 8,
    lives: 3,
    diamondSpeed: 220,
  },
  {
    id: 2,
    name: 'Niveau 2 — Aventure',
    multiplierRange: [1, 8],
    speed: 330,
    spawnInterval: 2300,
    questionsPerLevel: 10,
    lives: 3,
    diamondSpeed: 250,
  },
  {
    id: 3,
    name: 'Niveau 3 — Chevalier',
    multiplierRange: [1, 10],
    speed: 380,
    spawnInterval: 2000,
    questionsPerLevel: 12,
    lives: 3,
    diamondSpeed: 280,
  },
  {
    id: 4,
    name: 'Niveau 4 — Légendaire',
    multiplierRange: [1, 10],
    speed: 440,
    spawnInterval: 1700,
    questionsPerLevel: 15,
    lives: 2,
    diamondSpeed: 320,
  },
];

// Génère une question de la table de 6 avec 3 réponses (1 bonne, 2 mauvaises)
function generateQuestion(level) {
  const [min, max] = level.multiplierRange;
  const multiplier = Math.floor(Math.random() * (max - min + 1)) + min;
  const answer = 6 * multiplier;

  const wrongAnswers = new Set();
  while (wrongAnswers.size < 2) {
    // Erreurs fréquentes : ajouter/soustraire 6, inverser les chiffres, ±1, ±10
    const offsets = [6, -6, 1, -1, 10, -10, 12, -12];
    const offset = offsets[Math.floor(Math.random() * offsets.length)];
    const wrong = answer + offset;
    if (wrong > 0 && wrong !== answer) wrongAnswers.add(wrong);
  }

  const answers = [answer, ...wrongAnswers];
  // Mélanger
  for (let i = answers.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [answers[i], answers[j]] = [answers[j], answers[i]];
  }

  return { multiplier, answer, answers };
}
