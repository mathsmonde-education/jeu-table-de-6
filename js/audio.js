// Gestion audio : musique MP3 + bruitages générés (Web Audio API)
const AudioManager = {
  ctx: null,
  music: null,
  musicEnabled: true,
  sfxEnabled: true,

  init() {
    if (!this.ctx) {
      this.ctx = new (window.AudioContext || window.webkitAudioContext)();
    }
    if (this.ctx.state === 'suspended') {
      this.ctx.resume();
    }
  },

  playMusic() {
    this.init();
    if (!this.music) {
      this.music = new Audio('assets/music.mp3');
      this.music.loop = true;
      this.music.volume = 0.35;
    }
    if (this.musicEnabled) {
      this.music.play().catch(() => {});
    }
  },

  stopMusic() {
    if (this.music) this.music.pause();
  },

  toggleMusic() {
    this.musicEnabled = !this.musicEnabled;
    if (this.music) this.music.muted = !this.musicEnabled;
  },

  // --- Génération des bruitages ---
  tone(freq, duration, type = 'sine', volume = 0.3, slideTo = null, delay = 0) {
    if (!this.sfxEnabled) return;
    this.init();
    const t0 = this.ctx.currentTime + delay;
    const osc = this.ctx.createOscillator();
    const gain = this.ctx.createGain();
    osc.connect(gain);
    gain.connect(this.ctx.destination);
    osc.type = type;
    osc.frequency.setValueAtTime(freq, t0);
    if (slideTo) {
      osc.frequency.exponentialRampToValueAtTime(slideTo, t0 + duration);
    }
    gain.gain.setValueAtTime(volume, t0);
    gain.gain.exponentialRampToValueAtTime(0.001, t0 + duration);
    osc.start(t0);
    osc.stop(t0 + duration + 0.05);
  },

  noise(duration, volume = 0.2, delay = 0, filterFreq = 1000) {
    if (!this.sfxEnabled) return;
    this.init();
    const t0 = this.ctx.currentTime + delay;
    const bufferSize = this.ctx.sampleRate * duration;
    const buffer = this.ctx.createBuffer(1, bufferSize, this.ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) {
      data[i] = (Math.random() * 2 - 1) * (1 - i / bufferSize);
    }
    const src = this.ctx.createBufferSource();
    src.buffer = buffer;
    const filter = this.ctx.createBiquadFilter();
    filter.type = 'lowpass';
    filter.frequency.value = filterFreq;
    const gain = this.ctx.createGain();
    gain.gain.setValueAtTime(volume, t0);
    gain.gain.exponentialRampToValueAtTime(0.001, t0 + duration);
    src.connect(filter);
    filter.connect(gain);
    gain.connect(this.ctx.destination);
    src.start(t0);
  },

  sfxJump() {
    this.tone(300, 0.25, 'square', 0.15, 700);
  },

  sfxDoubleJump() {
    this.tone(500, 0.2, 'square', 0.12, 900);
  },

  sfxCorrect() {
    // Arpège magique ascendant
    this.tone(523, 0.12, 'triangle', 0.25);
    this.tone(659, 0.12, 'triangle', 0.25, null, 0.1);
    this.tone(784, 0.12, 'triangle', 0.25, null, 0.2);
    this.tone(1047, 0.25, 'triangle', 0.3, null, 0.3);
  },

  sfxWrong() {
    this.tone(200, 0.3, 'sawtooth', 0.2, 80);
    this.noise(0.2, 0.15, 0, 400);
  },

  sfxHit() {
    this.noise(0.15, 0.3, 0, 300);
    this.tone(100, 0.2, 'square', 0.2, 50);
  },

  sfxGameOver() {
    this.tone(400, 0.4, 'sawtooth', 0.25, 200);
    this.tone(300, 0.4, 'sawtooth', 0.25, 150, 0.35);
    this.tone(200, 0.6, 'sawtooth', 0.25, 80, 0.7);
  },

  sfxVictory() {
    const notes = [523, 659, 784, 1047, 784, 1047, 1319];
    notes.forEach((n, i) => this.tone(n, 0.2, 'triangle', 0.25, null, i * 0.15));
  },

  sfxDiamond() {
    this.tone(880, 0.1, 'sine', 0.15, 1320);
  },

  sfxClick() {
    this.tone(600, 0.06, 'square', 0.1);
  },

  sfxLevelUp() {
    [523, 659, 784, 1047].forEach((n, i) =>
      this.tone(n, 0.15, 'triangle', 0.25, null, i * 0.1)
    );
  },
};
