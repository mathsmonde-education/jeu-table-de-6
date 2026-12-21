// ============================================================
// MATHS MONDE — La Table de 6
// Side-scrolling runner éducatif (Canvas 2D, vanilla JS)
// ============================================================

const canvas = document.getElementById('game-canvas');
const ctx = canvas.getContext('2d');
const GAME_W = canvas.width;
const GAME_H = canvas.height;
const GROUND_Y = 600;

// ---------- Utilitaires ----------
const rand = (min, max) => Math.random() * (max - min) + min;
const randInt = (min, max) => Math.floor(rand(min, max + 1));
const clamp = (v, min, max) => Math.max(min, Math.min(max, v));
const lerp = (a, b, t) => a + (b - a) * t;

// ---------- Input ----------
const input = { jumpHeld: false, jumpPressed: false };

function onJumpDown(e) {
  if (e) e.preventDefault();
  if (!input.jumpHeld) input.jumpPressed = true;
  input.jumpHeld = true;
  AudioManager.init();
}
function onJumpUp(e) {
  if (e) e.preventDefault();
  input.jumpHeld = false;
}

window.addEventListener('keydown', (e) => {
  if (e.code === 'Space' || e.code === 'ArrowUp' || e.code === 'KeyW') onJumpDown(e);
});
window.addEventListener('keyup', (e) => {
  if (e.code === 'Space' || e.code === 'ArrowUp' || e.code === 'KeyW') onJumpUp(e);
});
canvas.addEventListener('touchstart', onJumpDown, { passive: false });
canvas.addEventListener('touchend', onJumpUp, { passive: false });
canvas.addEventListener('mousedown', onJumpDown);
window.addEventListener('mouseup', onJumpUp);

// ---------- Joueur ----------
const player = {
  x: 300,
  y: GROUND_Y,
  vy: 0,
  onGround: true,
  gliding: false,
  runCycle: 0,
  invincible: 0,
  width: 46,
  height: 92,
};

const GRAVITY = 2200;
const GLIDE_GRAVITY = 700;
const JUMP_VY = -820;
const MAX_FALL = 1100;
const GLIDE_MAX_FALL = 220;

function resetPlayer() {
  player.y = GROUND_Y;
  player.vy = 0;
  player.onGround = true;
  player.gliding = false;
  player.invincible = 0;
}

function updatePlayer(dt) {
  // Saut
  if (input.jumpPressed && player.onGround) {
    player.vy = JUMP_VY;
    player.onGround = false;
    AudioManager.sfxJump();
    spawnDust(player.x, GROUND_Y, 8);
  }
  input.jumpPressed = false;

  // Physique verticale
  const wantGlide = input.jumpHeld && !player.onGround && player.vy > 0;
  player.gliding = wantGlide;
  const gravity = wantGlide ? GLIDE_GRAVITY : GRAVITY;
  player.vy += gravity * dt;
  const maxFall = wantGlide ? GLIDE_MAX_FALL : MAX_FALL;
  player.vy = Math.min(player.vy, maxFall);
  player.y += player.vy * dt;

  if (player.y >= GROUND_Y) {
    if (!player.onGround) spawnDust(player.x, GROUND_Y, 6);
    player.y = GROUND_Y;
    player.vy = 0;
    player.onGround = true;
    player.gliding = false;
  }

  // Animation course
  if (player.onGround) {
    player.runCycle += dt * 12;
  }

  if (player.invincible > 0) player.invincible -= dt;
}

// ---------- Particules ----------
const particles = [];

function spawnParticle(p) {
  particles.push({
    x: p.x, y: p.y,
    vx: p.vx || 0, vy: p.vy || 0,
    life: p.life || 1, maxLife: p.life || 1,
    size: p.size || 4,
    color: p.color || '#67e8f9',
    gravity: p.gravity ?? 300,
    shape: p.shape || 'circle',
    rot: p.rot || 0,
    vr: p.vr || 0,
  });
}

function spawnDust(x, y, n) {
  for (let i = 0; i < n; i++) {
    spawnParticle({
      x: x + rand(-15, 15), y: y - rand(0, 10),
      vx: rand(-120, -40), vy: rand(-160, -40),
      life: rand(0.3, 0.6), size: rand(3, 7),
      color: 'rgba(180,160,200,0.7)', gravity: 200,
    });
  }
}

function spawnMagicTrail() {
  // Étincelles de l'épée magique
  spawnParticle({
    x: player.x - rand(20, 50), y: player.y - rand(30, 80),
    vx: rand(-260, -120), vy: rand(-60, 60),
    life: rand(0.4, 0.8), size: rand(2, 5),
    color: Math.random() < 0.5 ? '#67e8f9' : '#a5f3fc',
    gravity: 60, shape: 'spark',
  });
}

function spawnBurst(x, y, colors, n, speed = 300) {
  for (let i = 0; i < n; i++) {
    const a = rand(0, Math.PI * 2);
    const s = rand(speed * 0.3, speed);
    spawnParticle({
      x, y,
      vx: Math.cos(a) * s, vy: Math.sin(a) * s - 100,
      life: rand(0.5, 1.1), size: rand(3, 7),
      color: colors[randInt(0, colors.length - 1)],
      gravity: 400, shape: Math.random() < 0.4 ? 'star' : 'circle',
      rot: rand(0, 6), vr: rand(-6, 6),
    });
  }
}

function updateParticles(dt) {
  for (let i = particles.length - 1; i >= 0; i--) {
    const p = particles[i];
    p.life -= dt;
    if (p.life <= 0) { particles.splice(i, 1); continue; }
    p.vy += p.gravity * dt;
    p.x += p.vx * dt;
    p.y += p.vy * dt;
    p.rot += p.vr * dt;
  }
}

// ---------- Diamants (questions) ----------
let diamonds = [];       // diamonds actifs à l'écran
let currentQuestion = null;
let waveActive = false;
let questionsAnswered = 0;
let score = 0;
let lives = 3;
let combo = 0;
let scrollX = 0;
let shakeTime = 0;
let flashColor = null;
let flashTime = 0;

function spawnWave() {
  const q = generateQuestion(game.level);
  currentQuestion = q;
  waveActive = true;

  const startX = GAME_W + 120;
  const gap = 250;
  const floatY = GROUND_Y - 90; // hauteur buste

  diamonds = q.answers.map((ans, i) => ({
    x: startX + i * gap,
    y: floatY,
    answer: ans,
    correct: ans === q.answer,
    size: 34,
    collected: false,
    hit: false,
    spawnT: 0,      // animation d'apparition
    passed: false,
  }));

  AudioManager.sfxDiamond();
}

function updateDiamonds(dt) {
  const diamondSpeed = game.level ? game.level.diamondSpeed : 240;
  let missedCorrect = false;

  for (let i = diamonds.length - 1; i >= 0; i--) {
    const d = diamonds[i];
    d.spawnT = Math.min(1, d.spawnT + dt * 3);
    d.x -= diamondSpeed * dt;

    // Collision avec le joueur
    if (!d.hit && player.invincible <= 0) {
      const px = player.x;
      const py = player.y - player.height / 2;
      const dx = d.x - px;
      const dy = d.y - py;
      const hitDist = d.size + 30;
      if (Math.abs(dx) < hitDist && Math.abs(dy) < hitDist + 20) {
        if (d.correct) {
          onCorrectAnswer(d);
          return; // la vague est nettoyée dans onCorrectAnswer
        } else {
          onWrongAnswer(d);
          continue;
        }
      }
    }

    // Diamond sorti de l'écran
    if (d.x < -100) {
      diamonds.splice(i, 1);
      if (d.correct && waveActive) missedCorrect = true;
    }
  }

  if (missedCorrect && waveActive) onQuestionMissed();

  if (waveActive && diamonds.length === 0) {
    waveActive = false;
    currentQuestion = null;
  }
}

function onCorrectAnswer(d) {
  combo++;
  const points = 100 + combo * 25;
  score += points;
  questionsAnswered++;
  AudioManager.sfxCorrect();
  spawnBurst(d.x, d.y, ['#fbbf24', '#fde68a', '#67e8f9', '#ffffff'], 30, 380);
  flashColor = 'rgba(251,191,36,0.25)';
  flashTime = 0.25;

  // Effet magique de disparition sur tout le reste de la vague
  diamonds.forEach((other) => {
    if (other !== d) spawnBurst(other.x, other.y, ['#a855f7', '#c4b5fd'], 8, 150);
  });
  diamonds = [];
  waveActive = false;
  currentQuestion = null;

  if (questionsAnswered >= game.level.questionsPerLevel) {
    winLevel();
  }
}

function onWrongAnswer(d) {
  combo = 0;
  lives--;
  player.invincible = 1.6;
  shakeTime = 0.4;
  flashColor = 'rgba(239,68,68,0.35)';
  flashTime = 0.35;
  AudioManager.sfxWrong();
  spawnBurst(d.x, d.y, ['#ef4444', '#f87171', '#7f1d1d'], 24, 320);

  // Supprime le diamant touché
  const idx = diamonds.indexOf(d);
  if (idx >= 0) diamonds.splice(idx, 1);

  if (lives <= 0) {
    loseLevel();
  }
}

function onQuestionMissed() {
  combo = 0;
  // Question ratée : pas de vie perdue, la vague suivante arrive
  diamonds.forEach((d) => spawnBurst(d.x, d.y, ['#64748b', '#94a3b8'], 6, 100));
  diamonds = [];
  waveActive = false;
  currentQuestion = null;
}

// ---------- État du jeu ----------
const game = {
  state: 'menu', // menu | playing | gameover | victory
  level: null,
  levelIndex: 0,
  spawnTimer: 0,
  time: 0,
};

function startLevel(levelIndex) {
  game.levelIndex = levelIndex;
  game.level = LEVELS[levelIndex];
  game.state = 'playing';
  game.spawnTimer = 1200; // première vague après 1.2s
  game.time = 0;
  score = 0;
  lives = game.level.lives;
  combo = 0;
  questionsAnswered = 0;
  scrollX = 0;
  diamonds = [];
  particles.length = 0;
  waveActive = false;
  currentQuestion = null;
  resetPlayer();

  hideAllScreens();
  AudioManager.init();
  AudioManager.playMusic();
}

function loseLevel() {
  game.state = 'gameover';
  AudioManager.sfxGameOver();
  AudioManager.stopMusic();
  saveScore();
  setTimeout(() => showScreen('gameover-screen'), 800);
  document.getElementById('final-score').innerHTML =
    `Score : <span class="highlight">${score}</span> · Table de 6 ×`;
}

function winLevel() {
  game.state = 'victory';
  AudioManager.sfxVictory();
  AudioManager.stopMusic();
  saveScore();
  unlockNextLevel();
  // Confettis
  for (let i = 0; i < 80; i++) {
    spawnParticle({
      x: rand(0, GAME_W), y: rand(-200, -10),
      vx: rand(-60, 60), vy: rand(40, 160),
      life: rand(2, 4), size: rand(4, 9),
      color: ['#fbbf24', '#f472b6', '#67e8f9', '#a855f7', '#ffffff'][randInt(0, 4)],
      gravity: 120, shape: 'rect', rot: rand(0, 6), vr: rand(-4, 4),
    });
  }
  setTimeout(() => {
    showScreen('victory-screen');
    const hasNext = game.levelIndex < LEVELS.length - 1;
    document.getElementById('btn-next-level').style.display = hasNext ? '' : 'none';
    document.getElementById('victory-score').innerHTML =
      `Score : <span class="highlight">${score}</span>`;
  }, 1200);
}

// ---------- Scores & progression (localStorage) ----------
function getScores() {
  try { return JSON.parse(localStorage.getItem('mathsworld6_scores')) || {}; }
  catch { return {}; }
}
function saveScore() {
  try {
    const scores = getScores();
    const key = `level_${game.levelIndex + 1}`;
    if (!scores[key] || score > scores[key]) scores[key] = score;
    localStorage.setItem('mathsworld6_scores', JSON.stringify(scores));
  } catch { /* stockage indisponible */ }
}
function getUnlocked() {
  try { return parseInt(localStorage.getItem('mathsworld6_unlocked')) || 1; }
  catch { return 1; }
}
function unlockNextLevel() {
  try {
    const unlocked = getUnlocked();
    if (game.levelIndex + 2 > unlocked) {
      localStorage.setItem('mathsworld6_unlocked', String(Math.min(game.levelIndex + 2, LEVELS.length)));
    }
  } catch { /* stockage indisponible */ }
}

// ---------- Écrans HTML ----------
function hideAllScreens() {
  document.querySelectorAll('.screen').forEach((s) => s.classList.add('hidden'));
}
function showScreen(id) {
  hideAllScreens();
  document.getElementById(id).classList.remove('hidden');
}

function buildLevelsList() {
  const list = document.getElementById('levels-list');
  list.innerHTML = '';
  const unlocked = getUnlocked();
  const scores = getScores();
  LEVELS.forEach((level, i) => {
    const btn = document.createElement('button');
    btn.className = 'level-btn';
    const locked = i >= unlocked;
    const best = scores[`level_${i + 1}`] || 0;
    btn.innerHTML = `${locked ? '🔒' : '⚔️'} ${level.name}${best ? ` <span class="level-stars">★ ${best}</span>` : ''}`;
    btn.disabled = locked;
    btn.onclick = () => { AudioManager.sfxClick(); startLevel(i); };
    list.appendChild(btn);
  });
}

function buildScoresList() {
  const list = document.getElementById('scores-list');
  list.innerHTML = '';
  const scores = getScores();
  LEVELS.forEach((level, i) => {
    const row = document.createElement('div');
    row.className = 'score-row';
    const best = scores[`level_${i + 1}`] || 0;
    row.innerHTML = `<span>${level.name}</span><span class="score-val">${best || '—'}</span>`;
    list.appendChild(row);
  });
}

// Boutons du menu
document.getElementById('btn-play').onclick = () => {
  AudioManager.sfxClick();
  startLevel(Math.min(getUnlocked(), LEVELS.length) - 1);
};
document.getElementById('btn-levels').onclick = () => {
  AudioManager.sfxClick();
  buildLevelsList();
  document.getElementById('levels-panel').classList.remove('hidden');
  document.getElementById('scores-panel').classList.add('hidden');
};
document.getElementById('btn-scores').onclick = () => {
  AudioManager.sfxClick();
  buildScoresList();
  document.getElementById('scores-panel').classList.remove('hidden');
  document.getElementById('levels-panel').classList.add('hidden');
};
document.querySelectorAll('.back-btn').forEach((btn) => {
  btn.onclick = () => {
    AudioManager.sfxClick();
    document.getElementById('levels-panel').classList.add('hidden');
    document.getElementById('scores-panel').classList.add('hidden');
  };
});
document.getElementById('btn-retry').onclick = () => { AudioManager.sfxClick(); startLevel(game.levelIndex); };
document.getElementById('btn-menu').onclick = () => { AudioManager.sfxClick(); toMenu(); };
document.getElementById('btn-victory-menu').onclick = () => { AudioManager.sfxClick(); toMenu(); };
document.getElementById('btn-next-level').onclick = () => {
  AudioManager.sfxClick();
  startLevel(Math.min(game.levelIndex + 1, LEVELS.length - 1));
};

function toMenu() {
  game.state = 'menu';
  AudioManager.stopMusic();
  showScreen('menu-screen');
}

// ---------- Background : éléments générés ----------
const stars = [];
const clouds = [];
const trees = [];
const rocks = [];

function initBackground() {
  stars.length = 0;
  for (let i = 0; i < 90; i++) {
    stars.push({ x: rand(0, GAME_W), y: rand(0, 380), r: rand(0.5, 2), tw: rand(0, 6), speed: rand(0.01, 0.05) });
  }
  clouds.length = 0;
  for (let i = 0; i < 7; i++) {
    clouds.push({ x: rand(0, GAME_W * 2), y: rand(60, 260), s: rand(0.6, 1.6), speed: rand(0.05, 0.15) });
  }
  trees.length = 0;
  for (let i = 0; i < 14; i++) {
    trees.push({ x: i * 170 + rand(-40, 40), s: rand(0.7, 1.4), type: Math.random() < 0.5 ? 'pine' : 'round' });
  }
  rocks.length = 0;
  for (let i = 0; i < 20; i++) {
    rocks.push({ x: i * 130 + rand(-30, 30), s: rand(0.5, 1.2), bush: Math.random() < 0.5 });
  }
}
initBackground();

// Dragon
const dragon = { x: 900, y: 160, t: 0, speed: 40 };

// ---------- Boucle de jeu ----------
let lastTime = performance.now();
let magicTimer = 0;

function loop(now) {
  const dt = Math.min((now - lastTime) / 1000, 0.05);
  lastTime = now;
  game.time += dt;

  if (game.state === 'playing') {
    update(dt);
  } else {
    //animations de fond même dans le menu
    scrollX += dt * 60;
    updateParticles(dt);
    dragon.t += dt;
    dragon.x -= dragon.speed * dt * 0.3;
    if (dragon.x < -150) { dragon.x = GAME_W + 150; dragon.y = rand(100, 260); }
  }

  render();
  requestAnimationFrame(loop);
}

function update(dt) {
  const speed = game.level.speed;
  scrollX += speed * dt;

  updatePlayer(dt);
  updateDiamonds(dt);
  updateParticles(dt);

  // Traînée magique
  magicTimer -= dt;
  if (magicTimer <= 0) {
    spawnMagicTrail();
    magicTimer = 0.04;
  }

  // Spawn des vagues
  if (!waveActive) {
    game.spawnTimer -= dt * 1000;
    if (game.spawnTimer <= 0) {
      spawnWave();
      game.spawnTimer = game.level.spawnInterval;
    }
  }

  // Dragon
  dragon.t += dt;
  dragon.x -= (dragon.speed + speed * 0.05) * dt;
  if (dragon.x < -150) { dragon.x = GAME_W + 150; dragon.y = rand(100, 260); }

  // Shake & flash
  if (shakeTime > 0) shakeTime -= dt;
  if (flashTime > 0) flashTime -= dt;
}

// ---------- Rendu ----------
function render() {
  ctx.save();

  // Screen shake
  if (shakeTime > 0) {
    ctx.translate(rand(-8, 8) * shakeTime * 2, rand(-8, 8) * shakeTime * 2);
  }

  drawSky();
  drawStars();
  drawMoon();
  drawDragon();
  drawClouds();
  drawVolcano();
  drawMountains();
  drawTrees();
  drawGround();
  drawRocks();

  if (game.state === 'playing' || game.state === 'gameover' || game.state === 'victory') {
    drawDiamonds();
    drawPlayer();
  }

  drawParticles();
  drawUI();

  // Flash
  if (flashTime > 0 && flashColor) {
    ctx.globalAlpha = flashTime * 2;
    ctx.fillStyle = flashColor;
    ctx.fillRect(-20, -20, GAME_W + 40, GAME_H + 40);
    ctx.globalAlpha = 1;
  }

  ctx.restore();
}

function drawSky() {
  const grad = ctx.createLinearGradient(0, 0, 0, GROUND_Y);
  grad.addColorStop(0, '#1e1b4b');
  grad.addColorStop(0.35, '#4c1d95');
  grad.addColorStop(0.6, '#9d174d');
  grad.addColorStop(0.8, '#be123c');
  grad.addColorStop(1, '#f97316');
  ctx.fillStyle = grad;
  ctx.fillRect(-20, -20, GAME_W + 40, GROUND_Y + 20);
}

function drawStars() {
  stars.forEach((s) => {
    const twinkle = 0.5 + 0.5 * Math.sin(game.time * 2 + s.tw);
    const x = ((s.x - scrollX * s.speed) % GAME_W + GAME_W) % GAME_W;
    ctx.globalAlpha = twinkle * 0.8;
    ctx.fillStyle = '#fff';
    ctx.beginPath();
    ctx.arc(x, s.y, s.r, 0, Math.PI * 2);
    ctx.fill();
  });
  ctx.globalAlpha = 1;
}

function drawMoon() {
  const mx = 1010, my = 180, mr = 105;
  // Halo
  const halo = ctx.createRadialGradient(mx, my, mr * 0.4, mx, my, mr * 2.2);
  halo.addColorStop(0, 'rgba(253,186,116,0.5)');
  halo.addColorStop(1, 'rgba(253,186,116,0)');
  ctx.fillStyle = halo;
  ctx.beginPath();
  ctx.arc(mx, my, mr * 2.2, 0, Math.PI * 2);
  ctx.fill();

  // Lune
  const moonGrad = ctx.createRadialGradient(mx - 30, my - 30, 20, mx, my, mr);
  moonGrad.addColorStop(0, '#fed7aa');
  moonGrad.addColorStop(0.7, '#fdba74');
  moonGrad.addColorStop(1, '#fb923c');
  ctx.fillStyle = moonGrad;
  ctx.beginPath();
  ctx.arc(mx, my, mr, 0, Math.PI * 2);
  ctx.fill();

  // Cratères
  ctx.fillStyle = 'rgba(194,120,60,0.35)';
  [[-35, -20, 18], [25, 15, 24], [10, -45, 12], [-15, 40, 14], [45, -25, 10]].forEach(([dx, dy, r]) => {
    ctx.beginPath();
    ctx.arc(mx + dx, my + dy, r, 0, Math.PI * 2);
    ctx.fill();
  });
}

function drawDragon() {
  const dx = dragon.x;
  const dy = dragon.y + Math.sin(dragon.t * 2) * 18;
  const flap = Math.sin(dragon.t * 8);

  ctx.save();
  ctx.translate(dx, dy);
  ctx.fillStyle = '#1a0a2a';

  // Corps
  ctx.beginPath();
  ctx.ellipse(0, 0, 26, 10, 0, 0, Math.PI * 2);
  ctx.fill();
  // Tête
  ctx.beginPath();
  ctx.ellipse(24, -4, 10, 7, 0, 0, Math.PI * 2);
  ctx.fill();
  // Queue
  ctx.beginPath();
  ctx.moveTo(-22, 0);
  ctx.quadraticCurveTo(-45, -8 + flap * 4, -58, 4);
  ctx.quadraticCurveTo(-45, 2, -22, 4);
  ctx.fill();
  // Ailes
  ctx.beginPath();
  ctx.moveTo(-4, -4);
  ctx.quadraticCurveTo(-20, -30 - flap * 14, -34, -22 - flap * 10);
  ctx.quadraticCurveTo(-20, -10, -4, 2);
  ctx.fill();
  ctx.beginPath();
  ctx.moveTo(2, -4);
  ctx.quadraticCurveTo(14, -28 - flap * 12, 26, -20 - flap * 8);
  ctx.quadraticCurveTo(14, -8, 2, 2);
  ctx.fill();
  ctx.restore();
}

function drawClouds() {
  clouds.forEach((c) => {
    const x = ((c.x - scrollX * c.speed) % (GAME_W + 400) + GAME_W + 400) % (GAME_W + 400) - 200;
    drawCloud(x, c.y, c.s);
  });
}

function drawCloud(x, y, s) {
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(s, s);
  const grad = ctx.createLinearGradient(0, -30, 0, 30);
  grad.addColorStop(0, 'rgba(196,181,253,0.55)');
  grad.addColorStop(1, 'rgba(124,58,237,0.35)');
  ctx.fillStyle = grad;
  ctx.beginPath();
  ctx.arc(-40, 0, 28, 0, Math.PI * 2);
  ctx.arc(0, -12, 36, 0, Math.PI * 2);
  ctx.arc(45, 0, 26, 0, Math.PI * 2);
  ctx.arc(10, 10, 30, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
}

function drawVolcano() {
  const period = GAME_W + 900;
  const offset = (scrollX * 0.12) % period;
  // Volcan principal
  let x1 = 330 - offset;
  if (x1 < -450) x1 += period;
  drawVolcanoAt(x1, GROUND_Y - 40, 1);
  // Second volcan, décalé
  let x2 = x1 + period / 2;
  if (x2 > GAME_W + 450) x2 -= period;
  drawVolcanoAt(x2, GROUND_Y - 30, 0.6);
}

function drawVolcanoAt(x, baseY, s) {
  ctx.save();
  ctx.translate(x, baseY);
  ctx.scale(s, s);

  // Montagne du volcan
  const grad = ctx.createLinearGradient(0, -320, 0, 0);
  grad.addColorStop(0, '#3b0764');
  grad.addColorStop(1, '#1e1b4b');
  ctx.fillStyle = grad;
  ctx.beginPath();
  ctx.moveTo(-190, 0);
  ctx.lineTo(-60, -290);
  ctx.lineTo(-30, -300);
  ctx.lineTo(30, -300);
  ctx.lineTo(60, -290);
  ctx.lineTo(190, 0);
  ctx.closePath();
  ctx.fill();

  // Crestère
  ctx.fillStyle = '#2a0a4a';
  ctx.beginPath();
  ctx.ellipse(0, -298, 34, 10, 0, 0, Math.PI * 2);
  ctx.fill();

  // Lave
  const t = game.time;
  ctx.fillStyle = '#f97316';
  ctx.beginPath();
  ctx.ellipse(0, -298, 26, 7, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = '#fbbf24';
  ctx.beginPath();
  ctx.ellipse(0, -298, 14, 4, 0, 0, Math.PI * 2);
  ctx.fill();

  // Coulée de lave
  ctx.strokeStyle = '#ea580c';
  ctx.lineWidth = 5;
  ctx.beginPath();
  ctx.moveTo(-10, -295);
  ctx.quadraticCurveTo(-40, -200, -70, -120);
  ctx.quadraticCurveTo(-90, -60, -110, 0);
  ctx.stroke();
  ctx.strokeStyle = '#fbbf24';
  ctx.lineWidth = 2;
  ctx.stroke();

  // Éruption : particules
  for (let i = 0; i < 14; i++) {
    const pt = (t * 0.6 + i * 0.37) % 1;
    const px = Math.sin(i * 12.9) * 30 * pt;
    const py = -300 - pt * 180;
    const alpha = 1 - pt;
    ctx.globalAlpha = alpha;
    ctx.fillStyle = i % 3 === 0 ? '#fbbf24' : (i % 3 === 1 ? '#f97316' : '#c4b5fd');
    ctx.beginPath();
    ctx.arc(px, py, 4 * (1 - pt * 0.5), 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.globalAlpha = 1;

  // Fumée
  for (let i = 0; i < 5; i++) {
    const pt = (t * 0.25 + i * 0.2) % 1;
    ctx.globalAlpha = (1 - pt) * 0.25;
    ctx.fillStyle = '#4c1d95';
    ctx.beginPath();
    ctx.arc(Math.sin(i * 7 + t) * 40 * pt, -320 - pt * 200, 30 + pt * 50, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.globalAlpha = 1;
  ctx.restore();
}

function drawMountains() {
  // Couche lointaine
  drawMountainLayer(0.18, GROUND_Y - 60, '#2e1065', 260, 340);
  // Couche proche
  drawMountainLayer(0.32, GROUND_Y - 20, '#1e1b4b', 200, 260);
}

function drawMountainLayer(parallax, baseY, color, minH, maxH) {
  const offset = (scrollX * parallax) % 400;
  ctx.fillStyle = color;
  ctx.beginPath();
  ctx.moveTo(-50, baseY);
  for (let x = -50; x <= GAME_W + 50; x += 80) {
    const seed = Math.sin((x + offset) * 0.008) * 0.5 + Math.sin((x + offset) * 0.021) * 0.5;
    const h = minH + (seed * 0.5 + 0.5) * (maxH - minH);
    ctx.lineTo(x, baseY - h * 0.4);
    ctx.lineTo(x + 40, baseY - h);
  }
  ctx.lineTo(GAME_W + 50, baseY);
  ctx.closePath();
  ctx.fill();
}

function drawTrees() {
  const parallax = 0.5;
  const totalWidth = 14 * 170;
  trees.forEach((t) => {
    let x = t.x - ((scrollX * parallax) % totalWidth);
    if (x < -150) x += totalWidth;
    if (x > GAME_W + 150) x -= totalWidth;
    drawTree(x, GROUND_Y - 10, t.s, t.type);
  });
}

function drawTree(x, baseY, s, type) {
  ctx.save();
  ctx.translate(x, baseY);
  ctx.scale(s, s);
  ctx.fillStyle = '#0f0a1e';
  if (type === 'pine') {
    ctx.fillRect(-6, -60, 12, 60);
    for (let i = 0; i < 3; i++) {
      const y = -60 - i * 40;
      const w = 50 - i * 12;
      ctx.beginPath();
      ctx.moveTo(-w, y);
      ctx.lineTo(0, y - 55);
      ctx.lineTo(w, y);
      ctx.closePath();
      ctx.fill();
    }
  } else {
    ctx.fillRect(-8, -70, 16, 70);
    ctx.beginPath();
    ctx.arc(0, -90, 45, 0, Math.PI * 2);
    ctx.arc(-30, -70, 32, 0, Math.PI * 2);
    ctx.arc(30, -70, 32, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.restore();
}

function drawGround() {
  //sol
  const grad = ctx.createLinearGradient(0, GROUND_Y, 0, GAME_H);
  grad.addColorStop(0, '#1a0a2a');
  grad.addColorStop(1, '#0a0514');
  ctx.fillStyle = grad;
  ctx.fillRect(-20, GROUND_Y, GAME_W + 40, GAME_H - GROUND_Y + 20);

  // Herbe au bord
  ctx.strokeStyle = '#3b0764';
  ctx.lineWidth = 3;
  const offset = scrollX % 24;
  ctx.beginPath();
  for (let x = -24; x < GAME_W + 24; x += 24) {
    const h = 8 + Math.sin((x + offset) * 0.3) * 4;
    ctx.moveTo(x - offset, GROUND_Y);
    ctx.lineTo(x - offset + 4, GROUND_Y - h);
  }
  ctx.stroke();

  // Lignes d'herbe dorées (lumière de la lune)
  ctx.strokeStyle = 'rgba(251,191,36,0.25)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  for (let x = -24; x < GAME_W + 24; x += 24) {
    const h = 14 + Math.sin((x + offset) * 0.2) * 6;
    ctx.moveTo(x - offset + 12, GROUND_Y);
    ctx.lineTo(x - offset + 16, GROUND_Y - h);
  }
  ctx.stroke();
}

function drawRocks() {
  const parallax = 1;
  const totalWidth = 20 * 130;
  rocks.forEach((r) => {
    let x = r.x - ((scrollX * parallax) % totalWidth);
    if (x < -80) x += totalWidth;
    if (x > GAME_W + 80) x -= totalWidth;
    if (r.bush) {
      drawBush(x, GROUND_Y, r.s);
    } else {
      drawRock(x, GROUND_Y, r.s);
    }
  });
}

function drawRock(x, baseY, s) {
  ctx.save();
  ctx.translate(x, baseY);
  ctx.scale(s, s);
  ctx.fillStyle = '#2a1a3e';
  ctx.beginPath();
  ctx.moveTo(-20, 0);
  ctx.lineTo(-14, -16);
  ctx.lineTo(0, -22);
  ctx.lineTo(14, -14);
  ctx.lineTo(20, 0);
  ctx.closePath();
  ctx.fill();
  ctx.fillStyle = 'rgba(168,85,247,0.25)';
  ctx.beginPath();
  ctx.moveTo(-14, -16);
  ctx.lineTo(0, -22);
  ctx.lineTo(4, -12);
  ctx.closePath();
  ctx.fill();
  ctx.restore();
}

function drawBush(x, baseY, s) {
  ctx.save();
  ctx.translate(x, baseY);
  ctx.scale(s, s);
  ctx.fillStyle = '#14202e';
  ctx.beginPath();
  ctx.arc(-10, -8, 12, 0, Math.PI * 2);
  ctx.arc(6, -12, 14, 0, Math.PI * 2);
  ctx.arc(16, -6, 10, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
}

// ---------- Diamants ----------
function drawDiamonds() {
  diamonds.forEach((d) => {
    if (d.hit) return;
    const appear = d.spawnT;
    const scale = appear < 1 ? appear * (1.2 - 0.2 * appear) : 1;
    const bob = Math.sin(game.time * 4 + d.x * 0.01) * 6;

    ctx.save();
    ctx.translate(d.x, d.y + bob);
    ctx.scale(scale, scale);

    // Glow magique
    ctx.shadowColor = '#a855f7';
    ctx.shadowBlur = 25;

    // Diamant
    const grad = ctx.createLinearGradient(0, -d.size, 0, d.size);
    grad.addColorStop(0, '#e9d5ff');
    grad.addColorStop(0.5, '#a855f7');
    grad.addColorStop(1, '#6b21a8');
    ctx.fillStyle = grad;
    ctx.beginPath();
    ctx.moveTo(0, -d.size);
    ctx.lineTo(d.size * 0.75, -d.size * 0.3);
    ctx.lineTo(d.size * 0.75, d.size * 0.3);
    ctx.lineTo(0, d.size);
    ctx.lineTo(-d.size * 0.75, d.size * 0.3);
    ctx.lineTo(-d.size * 0.75, -d.size * 0.3);
    ctx.closePath();
    ctx.fill();
    ctx.shadowBlur = 0;

    // Facettes
    ctx.strokeStyle = 'rgba(255,255,255,0.5)';
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.moveTo(0, -d.size);
    ctx.lineTo(0, d.size);
    ctx.moveTo(-d.size * 0.75, -d.size * 0.3);
    ctx.lineTo(d.size * 0.75, -d.size * 0.3);
    ctx.moveTo(-d.size * 0.75, d.size * 0.3);
    ctx.lineTo(d.size * 0.75, d.size * 0.3);
    ctx.stroke();

    // Reflet
    ctx.fillStyle = 'rgba(255,255,255,0.4)';
    ctx.beginPath();
    ctx.moveTo(-d.size * 0.4, -d.size * 0.55);
    ctx.lineTo(-d.size * 0.1, -d.size * 0.75);
    ctx.lineTo(-d.size * 0.05, -d.size * 0.35);
    ctx.closePath();
    ctx.fill();

    // Texte de la réponse
    ctx.fillStyle = '#fff';
    ctx.font = 'bold 26px Georgia, serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.shadowColor = '#000';
    ctx.shadowBlur = 6;
    ctx.fillText(String(d.answer), 0, 4);
    ctx.restore();
  });
}

// ---------- Chevalier ----------
function drawPlayer() {
  const blink = player.invincible > 0 && Math.floor(player.invincible * 10) % 2 === 0;
  if (blink) return;

  const x = player.x;
  const y = player.y;
  const running = player.onGround;
  const cycle = player.runCycle;

  ctx.save();
  ctx.translate(x, y);

  // Ombre au sol
  ctx.fillStyle = 'rgba(0,0,0,0.35)';
  ctx.beginPath();
  ctx.ellipse(0, 4, 30, 8, 0, 0, Math.PI * 2);
  ctx.fill();

  const bob = running ? Math.abs(Math.sin(cycle)) * 4 : 0;
  ctx.translate(0, -bob);

  const legSwing = running ? Math.sin(cycle) * 0.9 : (player.onGround ? 0 : 0.5);
  const legSwing2 = running ? Math.sin(cycle + Math.PI) * 0.9 : (player.onGround ? 0 : -0.3);

  // --- Jambe arrière ---
  drawKnightLeg(legSwing2, '#1e293b', '#0f172a');
  // --- Cape ---
  drawCape(cycle, running, player.gliding);
  // --- Corps ---
  drawKnightBody();
  // --- Jambe avant ---
  drawKnightLeg(legSwing, '#334155', '#1e293b');
  // --- Tête ---
  drawKnightHead();
  // --- Bras + épée ---
  drawKnightArmAndSword(cycle, running);

  ctx.restore();
}

function drawKnightLeg(swing, color, dark) {
  ctx.save();
  ctx.rotate(0);
  ctx.translate(0, -45);
  ctx.rotate(swing * 0.5);
  ctx.fillStyle = color;
  ctx.fillRect(-7, 0, 14, 42);
  ctx.fillStyle = dark;
  ctx.fillRect(-9, 36, 18, 10); // botte
  ctx.restore();
}

function drawCape(cycle, running, gliding) {
  const wave = Math.sin(cycle * 0.8) * 6;
  const wave2 = Math.sin(cycle * 0.8 + 1) * 8;
  const lift = gliding ? -20 : (running ? -6 : -14);

  ctx.save();
  ctx.translate(-12, -78);
  const grad = ctx.createLinearGradient(0, 0, -60, 60);
  grad.addColorStop(0, '#dc2626');
  grad.addColorStop(1, '#7f1d1d');
  ctx.fillStyle = grad;
  ctx.beginPath();
  ctx.moveTo(0, 0);
  ctx.quadraticCurveTo(-40 + wave, 10 + lift, -62 + wave2, 48 + lift);
  ctx.quadraticCurveTo(-40 + wave, 40 + lift, -30, 56 + lift * 0.5);
  ctx.quadraticCurveTo(-16, 40, 0, 30);
  ctx.closePath();
  ctx.fill();
  // Liseré doré
  ctx.strokeStyle = '#fbbf24';
  ctx.lineWidth = 2;
  ctx.stroke();
  ctx.restore();
}

function drawKnightBody() {
  // Torse / armure
  const grad = ctx.createLinearGradient(-15, -80, 15, -40);
  grad.addColorStop(0, '#475569');
  grad.addColorStop(1, '#1e293b');
  ctx.fillStyle = grad;
  ctx.beginPath();
  ctx.moveTo(-14, -80);
  ctx.lineTo(14, -80);
  ctx.lineTo(12, -42);
  ctx.lineTo(-12, -42);
  ctx.closePath();
  ctx.fill();
  // Ceinture
  ctx.fillStyle = '#fbbf24';
  ctx.fillRect(-13, -52, 26, 5);
  // Écusson
  ctx.fillStyle = '#a855f7';
  ctx.beginPath();
  ctx.arc(0, -66, 7, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = '#fbbf24';
  ctx.font = 'bold 9px Georgia';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText('6', 0, -65);
}

function drawKnightHead() {
  // Tête
  ctx.fillStyle = '#fcd9b8';
  ctx.beginPath();
  ctx.arc(2, -94, 13, 0, Math.PI * 2);
  ctx.fill();
  // Cheveux
  ctx.fillStyle = '#78350f';
  ctx.beginPath();
  ctx.arc(0, -98, 13, Math.PI * 0.9, Math.PI * 2.1);
  ctx.fill();
  ctx.beginPath();
  ctx.arc(-8, -96, 6, 0, Math.PI * 2);
  ctx.fill();
  // OEil
  ctx.fillStyle = '#1e293b';
  ctx.beginPath();
  ctx.arc(8, -94, 2, 0, Math.PI * 2);
  ctx.fill();
  // Petit casque / bandeau magique
  ctx.strokeStyle = '#a855f7';
  ctx.lineWidth = 3;
  ctx.beginPath();
  ctx.arc(2, -94, 13, Math.PI * 1.1, Math.PI * 1.9);
  ctx.stroke();
}

function drawKnightArmAndSword(cycle, running) {
  const swordGlow = 0.7 + 0.3 * Math.sin(game.time * 6);

  ctx.save();
  ctx.translate(10, -70);
  const armSwing = running ? Math.sin(cycle + Math.PI) * 0.3 : -0.5;
  ctx.rotate(armSwing);

  // Bras
  ctx.fillStyle = '#475569';
  ctx.fillRect(-5, 0, 10, 26);
  // Main
  ctx.fillStyle = '#fcd9b8';
  ctx.beginPath();
  ctx.arc(0, 28, 6, 0, Math.PI * 2);
  ctx.fill();

  // Épée magique
  ctx.save();
  ctx.translate(0, 28);
  ctx.rotate(-0.9);
  ctx.shadowColor = '#22d3ee';
  ctx.shadowBlur = 20 * swordGlow;

  // Lame
  const bladeGrad = ctx.createLinearGradient(0, 0, 0, -70);
  bladeGrad.addColorStop(0, '#0891b2');
  bladeGrad.addColorStop(0.5, '#67e8f9');
  bladeGrad.addColorStop(1, '#ecfeff');
  ctx.fillStyle = bladeGrad;
  ctx.beginPath();
  ctx.moveTo(-4, 0);
  ctx.lineTo(-3, -62);
  ctx.lineTo(0, -72);
  ctx.lineTo(3, -62);
  ctx.lineTo(4, 0);
  ctx.closePath();
  ctx.fill();

  // Gardes
  ctx.fillStyle = '#fbbf24';
  ctx.fillRect(-10, -4, 20, 5);
  // Poignée
  ctx.fillStyle = '#78350f';
  ctx.fillRect(-3, 0, 6, 12);
  // Pommelle
  ctx.fillStyle = '#fbbf24';
  ctx.beginPath();
  ctx.arc(0, 14, 4, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
  ctx.restore();
}

// ---------- Particules render ----------
function drawParticles() {
  particles.forEach((p) => {
    const alpha = p.life / p.maxLife;
    ctx.globalAlpha = alpha;
    ctx.fillStyle = p.color;
    if (p.shape === 'star') {
      drawStar(p.x, p.y, p.size, p.rot);
    } else if (p.shape === 'rect') {
      ctx.save();
      ctx.translate(p.x, p.y);
      ctx.rotate(p.rot);
      ctx.fillRect(-p.size / 2, -p.size / 4, p.size, p.size / 2);
      ctx.restore();
    } else if (p.shape === 'spark') {
      ctx.shadowColor = p.color;
      ctx.shadowBlur = 8;
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
      ctx.fill();
      ctx.shadowBlur = 0;
    } else {
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
      ctx.fill();
    }
  });
  ctx.globalAlpha = 1;
}

function drawStar(x, y, r, rot) {
  ctx.save();
  ctx.translate(x, y);
  ctx.rotate(rot);
  ctx.beginPath();
  for (let i = 0; i < 10; i++) {
    const radius = i % 2 === 0 ? r : r * 0.45;
    const a = (i * Math.PI) / 5 - Math.PI / 2;
    ctx.lineTo(Math.cos(a) * radius, Math.sin(a) * radius);
  }
  ctx.closePath();
  ctx.fill();
  ctx.restore();
}

// ---------- UI ----------
function drawUI() {
  if (game.state !== 'playing' && game.state !== 'gameover' && game.state !== 'victory') return;

  ctx.save();

  // --- Badge niveau + score (haut gauche) ---
  drawScoreBadge(70, 60);

  ctx.fillStyle = '#fbbf24';
  ctx.font = 'bold 30px Georgia, serif';
  ctx.textAlign = 'left';
  ctx.textBaseline = 'middle';
  ctx.shadowColor = '#000';
  ctx.shadowBlur = 6;
  ctx.fillText('SCORE', 120, 42);
  ctx.fillStyle = '#fff';
  ctx.font = 'bold 36px Georgia, serif';
  ctx.fillText(String(score).padStart(6, '0'), 120, 82);

  // --- Score central ---
  drawCenterScore();

  // --- Vies (haut droite) ---
  drawLives(GAME_W - 70, 60);

  // --- Question en cours ---
  if (currentQuestion && waveActive) {
    drawQuestion(currentQuestion);
  }

  // --- Combo ---
  if (combo >= 2) {
    ctx.textAlign = 'center';
    ctx.fillStyle = '#fbbf24';
    ctx.font = 'bold 28px Georgia, serif';
    ctx.shadowColor = '#f97316';
    ctx.shadowBlur = 12;
    ctx.fillText(`Combo x${combo}!`, GAME_W / 2, 170);
  }

  ctx.restore();
}

function drawScoreBadge(x, y) {
  ctx.save();
  ctx.translate(x, y);
  // Cadran doré
  ctx.shadowColor = '#fbbf24';
  ctx.shadowBlur = 15;
  const grad = ctx.createRadialGradient(0, 0, 5, 0, 0, 34);
  grad.addColorStop(0, '#fde68a');
  grad.addColorStop(1, '#d97706');
  ctx.fillStyle = grad;
  ctx.beginPath();
  ctx.arc(0, 0, 32, 0, Math.PI * 2);
  ctx.fill();
  ctx.shadowBlur = 0;
  ctx.strokeStyle = '#92400e';
  ctx.lineWidth = 3;
  ctx.stroke();
  // Chiffre 6
  ctx.fillStyle = '#fff';
  ctx.font = 'bold 34px Georgia, serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.shadowColor = '#92400e';
  ctx.shadowBlur = 4;
  ctx.fillText('6', 0, 2);
  ctx.restore();
}

function drawCenterScore() {
  const cx = GAME_W / 2;
  ctx.save();
  ctx.translate(cx, 44);

  // Bannière
  ctx.fillStyle = 'rgba(30,10,60,0.7)';
  ctx.strokeStyle = '#a855f7';
  ctx.lineWidth = 2;
  roundRect(-140, -24, 280, 48, 12);
  ctx.fill();
  ctx.stroke();

  // Gemmes décoratives
  drawMiniGem(-120, 0, '#67e8f9');
  drawMiniGem(120, 0, '#f472b6');

  ctx.fillStyle = '#fbbf24';
  ctx.font = 'bold 20px Georgia, serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.shadowColor = '#000';
  ctx.shadowBlur = 4;
  ctx.fillText('SCORE', 0, -10);
  ctx.fillStyle = '#fff';
  ctx.font = 'bold 26px Georgia, serif';
  ctx.fillText(String(score), 0, 12);
  ctx.restore();
}

function drawMiniGem(x, y, color) {
  ctx.save();
  ctx.translate(x, y);
  ctx.shadowColor = color;
  ctx.shadowBlur = 10;
  ctx.fillStyle = color;
  ctx.beginPath();
  ctx.moveTo(0, -8);
  ctx.lineTo(7, 0);
  ctx.lineTo(0, 8);
  ctx.lineTo(-7, 0);
  ctx.closePath();
  ctx.fill();
  ctx.restore();
}

function drawLives(x, y) {
  ctx.save();
  ctx.translate(x, y);

  ctx.fillStyle = '#fbbf24';
  ctx.font = 'bold 30px Georgia, serif';
  ctx.textAlign = 'right';
  ctx.textBaseline = 'middle';
  ctx.shadowColor = '#000';
  ctx.shadowBlur = 6;
  ctx.fillText('VIES', 0, 0);

  for (let i = 0; i < game.level.lives; i++) {
    const hx = -100 - i * 44;
    drawHeart(hx, 0, 16, i < lives);
  }
  ctx.restore();
}

function drawHeart(x, y, s, full) {
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(s / 16, s / 16);
  ctx.beginPath();
  ctx.moveTo(0, 6);
  ctx.bezierCurveTo(-14, -6, -10, -16, 0, -8);
  ctx.bezierCurveTo(10, -16, 14, -6, 0, 6);
  ctx.closePath();
  if (full) {
    ctx.shadowColor = '#f472b6';
    ctx.shadowBlur = 12;
    const grad = ctx.createLinearGradient(0, -16, 0, 6);
    grad.addColorStop(0, '#f9a8d4');
    grad.addColorStop(1, '#db2777');
    ctx.fillStyle = grad;
  } else {
    ctx.fillStyle = 'rgba(100,100,120,0.4)';
  }
  ctx.fill();
  ctx.shadowBlur = 0;
  ctx.strokeStyle = full ? '#9d174d' : 'rgba(100,100,120,0.6)';
  ctx.lineWidth = 1.5;
  ctx.stroke();
  ctx.restore();
}

function drawQuestion(q) {
  const cx = GAME_W / 2;
  const y = 130;

  ctx.save();
  ctx.translate(cx, y);

  // Bannière de question
  const w = 340, h = 64;
  ctx.fillStyle = 'rgba(30,10,60,0.85)';
  ctx.strokeStyle = '#fbbf24';
  ctx.lineWidth = 3;
  ctx.shadowColor = '#fbbf24';
  ctx.shadowBlur = 15;
  roundRect(-w / 2, -h / 2, w, h, 14);
  ctx.fill();
  ctx.stroke();
  ctx.shadowBlur = 0;

  // Texte
  ctx.fillStyle = '#fff';
  ctx.font = 'bold 40px Georgia, serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.shadowColor = '#a855f7';
  ctx.shadowBlur = 8;
  ctx.fillText(`6 × ${q.multiplier} = ?`, 0, 2);
  ctx.restore();
}

function roundRect(x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
}

// ---------- Démarrage ----------
showScreen('menu-screen');
requestAnimationFrame(loop);
