import { soundFX } from './audio';
import { Language, loadSavedLanguage, TRANSLATIONS } from './i18n';
import { PLAYABLE_HEIGHT, renderPixelWorld, VIRTUAL_HEIGHT } from './renderer';
import {
  BambooLeafDeco,
  BambooPipe,
  CatEntity,
  CatSkinId,
  Cloud,
  CollectibleFish,
  GameSnapshot,
  GameState,
  Particle,
  ParticleKind,
  ScorePopup,
} from './types';

const HIGH_SCORE_KEY = 'bamboo_cat_high_score_v1';
const SKIN_STORAGE_KEY = 'bamboo_cat_skin_v1';

const GRAVITY = 690;
const JUMP_VELOCITY = -210;
const MAX_FALL_SPEED = 320;
const PIPE_WIDTH = 26;
const CAT_HITBOX_HALF_W = 6.5;
const CAT_HITBOX_HALF_H = 5.5;
const PARTICLE_POOL_SIZE = 120;

export class BambooCatEngine {
  private canvas: HTMLCanvasElement;
  private ctx: CanvasRenderingContext2D;
  private onSnapshot: (snap: GameSnapshot) => void;

  private virtualWidth = 480;
  private virtualHeight = VIRTUAL_HEIGHT;

  private rafId: number | null = null;
  private lastTimestamp = 0;
  private time = 0;
  private scrollX = 0;

  private gameState: GameState = 'TITLE_MENU';
  private catSkin: CatSkinId = 'ginger';
  private language: Language = loadSavedLanguage();

  private score = 0;
  private highScore = 0;
  private fishCollected = 0;
  private pipesCleared = 0;
  private isNewBest = false;

  private cat: CatEntity = this.createInitialCat();
  private pipes: BambooPipe[] = [];
  private fishes: CollectibleFish[] = [];
  private clouds: Cloud[] = [];
  private particles: Particle[] = [];
  private popups: ScorePopup[] = [];

  private nextPipeId = 1;
  private nextFishId = 1;
  private distanceSinceLastPipe = 0;

  // Game feel & timers
  private hitstopTimer = 0;
  private shakeIntensity = 0;
  private shakeX = 0;
  private shakeY = 0;
  private flashAlpha = 0;
  private jumpBufferTimer = 0;
  private gameOverLockTimer = 0;
  private crashFallTimer = 0;
  private fireflySpawnTimer = 0;

  constructor(canvas: HTMLCanvasElement, onSnapshot: (snap: GameSnapshot) => void) {
    this.canvas = canvas;
    const context = canvas.getContext('2d', { alpha: false });
    if (!context) {
      throw new Error('Could not initialize 2D canvas context');
    }
    this.ctx = context;
    this.onSnapshot = onSnapshot;

    this.loadPersisted();
    this.initParticlePool();
    this.initClouds();
    this.resize(canvas.clientWidth || window.innerWidth, canvas.clientHeight || window.innerHeight);
    this.resetCatToIdle();
    this.emitSnapshot();
  }

  private loadPersisted(): void {
    try {
      const hs = localStorage.getItem(HIGH_SCORE_KEY);
      if (hs) {
        const parsed = parseInt(hs, 10);
        if (!Number.isNaN(parsed) && parsed >= 0) {
          this.highScore = parsed;
        }
      }
      const savedSkin = localStorage.getItem(SKIN_STORAGE_KEY) as CatSkinId | null;
      if (savedSkin === 'ginger' || savedSkin === 'calico' || savedSkin === 'tuxedo') {
        this.catSkin = savedSkin;
      }
    } catch {
      // Ignore storage failures
    }
  }

  private saveHighScore(val: number): void {
    try {
      localStorage.setItem(HIGH_SCORE_KEY, String(val));
    } catch {
      // Ignore
    }
  }

  public getCatSkin(): CatSkinId {
    return this.catSkin;
  }

  public setCatSkin(skin: CatSkinId): void {
    this.catSkin = skin;
    try {
      localStorage.setItem(SKIN_STORAGE_KEY, skin);
    } catch {
      // Ignore
    }
  }

  public setLanguage(lang: Language): void {
    this.language = lang;
  }

  public getGameState(): GameState {
    return this.gameState;
  }

  private createInitialCat(): CatEntity {
    return {
      x: 112,
      y: PLAYABLE_HEIGHT * 0.45,
      vy: 0,
      rotation: 0,
      scaleX: 1,
      scaleY: 1,
      wingPhase: 0,
      flapTimer: 0,
      blinkTimer: 0,
      isDead: false,
    };
  }

  private initParticlePool(): void {
    this.particles = [];
    for (let i = 0; i < PARTICLE_POOL_SIZE; i++) {
      this.particles.push({
        active: false,
        kind: 'dust',
        x: 0,
        y: 0,
        vx: 0,
        vy: 0,
        life: 0,
        maxLife: 1,
        size: 2,
        color: '#ffffff',
        gravity: 0,
        phase: 0,
      });
    }
  }

  private initClouds(): void {
    this.clouds = [];
    for (let i = 0; i < 6; i++) {
      this.clouds.push({
        x: i * 95 + Math.random() * 40,
        y: 22 + (i % 3) * 24 + Math.random() * 10,
        width: 28 + (i % 3) * 12,
        speed: 8 + (i % 3) * 3,
        variant: (i % 3) as 0 | 1 | 2,
      });
    }
  }

  public resize(clientWidth: number, clientHeight: number): void {
    if (clientWidth <= 0 || clientHeight <= 0) return;
    const aspect = clientWidth / clientHeight;
    this.virtualHeight = VIRTUAL_HEIGHT;
    this.virtualWidth = Math.max(210, Math.min(660, Math.round(VIRTUAL_HEIGHT * aspect)));

    this.canvas.width = this.virtualWidth;
    this.canvas.height = this.virtualHeight;

    // Position cat harmoniously on left-third during play, or slightly right-of-center on title if wide
    this.cat.x = this.getCatAnchorX();
  }

  private getCatAnchorX(): number {
    if (this.gameState === 'TITLE_MENU') {
      return Math.round(this.virtualWidth * 0.24);
    }
    return Math.max(64, Math.min(130, Math.round(this.virtualWidth * 0.27)));
  }

  private resetCatToIdle(): void {
    this.cat = this.createInitialCat();
    this.cat.x = this.getCatAnchorX();
    this.cat.y = PLAYABLE_HEIGHT * 0.46;
  }

  public startLoop(): void {
    if (this.rafId !== null) return;
    this.lastTimestamp = performance.now();
    const tick = (now: number) => {
      const rawDt = (now - this.lastTimestamp) / 1000;
      this.lastTimestamp = now;
      const dt = Math.min(Math.max(rawDt, 0), 0.05);
      this.update(dt);
      this.render();
      this.rafId = requestAnimationFrame(tick);
    };
    this.rafId = requestAnimationFrame(tick);
  }

  public destroy(): void {
    if (this.rafId !== null) {
      cancelAnimationFrame(this.rafId);
      this.rafId = null;
    }
  }

  public startNewGame(): void {
    soundFX.playClick();
    this.score = 0;
    this.fishCollected = 0;
    this.pipesCleared = 0;
    this.isNewBest = false;
    this.pipes = [];
    this.fishes = [];
    this.popups = [];
    this.distanceSinceLastPipe = 999;
    this.hitstopTimer = 0;
    this.shakeIntensity = 0;
    this.flashAlpha = 0;
    this.jumpBufferTimer = 0;
    this.crashFallTimer = 0;

    this.gameState = 'READY';
    this.resetCatToIdle();
    this.emitSnapshot();
  }

  public returnToTitle(): void {
    soundFX.playClick();
    this.score = 0;
    this.fishCollected = 0;
    this.pipesCleared = 0;
    this.isNewBest = false;
    this.pipes = [];
    this.fishes = [];
    this.popups = [];
    this.hitstopTimer = 0;
    this.shakeIntensity = 0;
    this.flashAlpha = 0;
    this.gameState = 'TITLE_MENU';
    this.resetCatToIdle();
    this.emitSnapshot();
  }

  public togglePause(): void {
    if (this.gameState === 'PLAYING') {
      soundFX.playClick();
      this.gameState = 'PAUSED';
      this.emitSnapshot();
    } else if (this.gameState === 'PAUSED') {
      soundFX.playClick();
      this.gameState = 'PLAYING';
      this.emitSnapshot();
    }
  }

  public pauseIfPlaying(): void {
    if (this.gameState === 'PLAYING') {
      this.gameState = 'PAUSED';
      this.emitSnapshot();
    }
  }

  // Triggered on Space / ArrowUp / W / Canvas PointerDown
  public triggerJumpInput(): void {
    if (this.gameState === 'READY') {
      this.gameState = 'PLAYING';
      this.distanceSinceLastPipe = 48; // First pipe arrives cleanly right after start
      this.performCatJump();
      this.emitSnapshot();
      return;
    }

    if (this.gameState === 'PLAYING') {
      if (this.cat.isDead) return;
      this.jumpBufferTimer = 0.1; // 100ms input buffer
    }
  }

  public canRestartFromGameOver(): boolean {
    return this.gameState === 'GAME_OVER' && this.gameOverLockTimer <= 0;
  }

  private performCatJump(): void {
    this.cat.vy = JUMP_VELOCITY;
    this.cat.flapTimer = 0.16;
    this.cat.scaleX = 1.18;
    this.cat.scaleY = 0.84;
    this.jumpBufferTimer = 0;

    soundFX.playJump();

    // Puff of dust + 2 fluttering bamboo leaves
    for (let i = 0; i < 4; i++) {
      this.spawnParticle('dust', this.cat.x - 6, this.cat.y + 5, {
        vx: -25 - Math.random() * 28,
        vy: 15 + Math.random() * 25,
        life: 0.28 + Math.random() * 0.15,
        size: 2,
        color: '#fefce8',
        gravity: 30,
      });
    }
    for (let i = 0; i < 2; i++) {
      this.spawnParticle('leaf', this.cat.x - 4, this.cat.y + 3, {
        vx: -30 - Math.random() * 20,
        vy: -10 + Math.random() * 30,
        life: 0.5 + Math.random() * 0.25,
        size: 2,
        color: i === 0 ? '#a3e635' : '#65a30d',
        gravity: 45,
      });
    }
  }

  private getCurrentScrollSpeed(): number {
    // Smooth ramp from 92 px/s up to 148 px/s
    const ramp = Math.min(1, this.score / 38);
    return 92 + ramp * 56;
  }

  private getCurrentGapHeight(): number {
    // Generous 76px gap at start, gradually tightening to 58px
    const ramp = Math.min(1, this.score / 35);
    return Math.round(76 - ramp * 18);
  }

  private getPipeSpacing(): number {
    const ramp = Math.min(1, this.score / 35);
    return Math.round(142 - ramp * 18);
  }

  private update(dt: number): void {
    this.time += dt;

    // Decay flash & camera shake even during hitstop
    if (this.flashAlpha > 0) {
      this.flashAlpha = Math.max(0, this.flashAlpha - dt * 3.2);
    }
    if (this.shakeIntensity > 0.05) {
      this.shakeX = (Math.random() * 2 - 1) * this.shakeIntensity;
      this.shakeY = (Math.random() * 2 - 1) * this.shakeIntensity;
      this.shakeIntensity *= Math.pow(0.015, dt);
    } else {
      this.shakeIntensity = 0;
      this.shakeX = 0;
      this.shakeY = 0;
    }

    if (this.gameState === 'PAUSED') {
      return;
    }

    if (this.gameOverLockTimer > 0) {
      this.gameOverLockTimer = Math.max(0, this.gameOverLockTimer - dt);
    }

    // Brief 55ms impact freeze frame
    if (this.hitstopTimer > 0) {
      this.hitstopTimer = Math.max(0, this.hitstopTimer - dt);
      return;
    }

    // Random cute blinking
    if (this.cat.blinkTimer > 0) {
      this.cat.blinkTimer = Math.max(0, this.cat.blinkTimer - dt);
    } else if (Math.random() < dt * 0.4) {
      this.cat.blinkTimer = 0.13;
    }

    // Ambient fireflies / sunlit motes
    this.fireflySpawnTimer -= dt;
    if (this.fireflySpawnTimer <= 0) {
      this.fireflySpawnTimer = 0.38;
      this.spawnParticle('firefly', this.virtualWidth + 6, 28 + Math.random() * (PLAYABLE_HEIGHT - 48), {
        vx: -14 - Math.random() * 14,
        vy: (Math.random() - 0.5) * 10,
        life: 6 + Math.random() * 4,
        size: Math.random() > 0.5 ? 2 : 1,
        color: this.score >= 24 ? '#fef08a' : '#ecfccb',
        gravity: 0,
      });
    }

    // Update clouds
    for (let i = 0; i < this.clouds.length; i++) {
      const c = this.clouds[i];
      c.x -= c.speed * dt;
      if (c.x + c.width < -10) {
        c.x = this.virtualWidth + 12 + Math.random() * 35;
        c.y = 18 + Math.random() * 72;
      }
    }

    // Update particles & popups
    this.updateParticles(dt);
    this.updatePopups(dt);

    // State-specific simulation
    if (this.gameState === 'TITLE_MENU' || this.gameState === 'READY') {
      const idleSpeed = this.gameState === 'TITLE_MENU' ? 38 : 68;
      this.scrollX += idleSpeed * dt;
      this.cat.x = this.getCatAnchorX();
      this.cat.y = PLAYABLE_HEIGHT * 0.45 + Math.sin(this.time * 4.2) * 5.5;
      this.cat.rotation = Math.sin(this.time * 4.2) * 0.08;
      this.cat.scaleX += (1 - this.cat.scaleX) * Math.min(1, dt * 12);
      this.cat.scaleY += (1 - this.cat.scaleY) * Math.min(1, dt * 12);
      return;
    }

    if (this.gameState === 'PLAYING') {
      if (this.cat.isDead) {
        // Cat tumbles down after impact before Game Over card appears
        this.crashFallTimer += dt;
        this.cat.vy = Math.min(MAX_FALL_SPEED, this.cat.vy + GRAVITY * dt);
        this.cat.y += this.cat.vy * dt;
        this.cat.rotation = Math.min(1.4, this.cat.rotation + dt * 5.5);

        if (this.cat.y >= PLAYABLE_HEIGHT - 7) {
          this.cat.y = PLAYABLE_HEIGHT - 7;
          this.finishGameOver();
        } else if (this.crashFallTimer > 0.75) {
          this.finishGameOver();
        }
        return;
      }

      // Consume buffered jump
      if (this.jumpBufferTimer > 0) {
        this.jumpBufferTimer = Math.max(0, this.jumpBufferTimer - dt);
        this.performCatJump();
      }

      const speed = this.getCurrentScrollSpeed();
      this.scrollX += speed * dt;

      // Cat physics
      this.cat.vy = Math.min(MAX_FALL_SPEED, this.cat.vy + GRAVITY * dt);
      this.cat.y += this.cat.vy * dt;

      if (this.cat.flapTimer > 0) {
        this.cat.flapTimer = Math.max(0, this.cat.flapTimer - dt);
      }

      // Recover squash-and-stretch smoothly
      this.cat.scaleX += (1 - this.cat.scaleX) * Math.min(1, dt * 14);
      this.cat.scaleY += (1 - this.cat.scaleY) * Math.min(1, dt * 14);

      // Pitch tilt synced to vertical velocity
      const targetRot =
        this.cat.vy < 0
          ? -0.38
          : Math.min(0.95, ((this.cat.vy - 30) / MAX_FALL_SPEED) * 1.15);
      this.cat.rotation += (targetRot - this.cat.rotation) * Math.min(1, dt * 11);

      // Ceiling gentle clamp (prevent flying over pipes offscreen)
      if (this.cat.y < 8) {
        this.cat.y = 8;
        if (this.cat.vy < 0) this.cat.vy = 0;
      }

      // Ground collision
      if (this.cat.y + CAT_HITBOX_HALF_H >= PLAYABLE_HEIGHT) {
        this.cat.y = PLAYABLE_HEIGHT - CAT_HITBOX_HALF_H;
        this.triggerCollision(true);
        return;
      }

      // Spawn bamboo pipes
      this.distanceSinceLastPipe += speed * dt;
      const spacing = this.getPipeSpacing();
      if (this.distanceSinceLastPipe >= spacing) {
        this.distanceSinceLastPipe = 0;
        this.spawnBambooPipe();
      }

      // Move pipes & check scoring / collisions
      for (let i = this.pipes.length - 1; i >= 0; i--) {
        const pipe = this.pipes[i];
        pipe.x -= speed * dt;

        if (pipe.isMoving) {
          pipe.movePhase += pipe.moveSpeed * dt;
          pipe.gapY = pipe.baseGapY + Math.sin(pipe.movePhase) * pipe.moveAmp;
        }

        // Check point cleared
        if (!pipe.passed && pipe.x + pipe.width / 2 < this.cat.x) {
          pipe.passed = true;
          this.pipesCleared += 1;
          this.awardPoints(1, this.cat.x, this.cat.y - 14, '#fef08a');
        }

        // Check pipe collision (forgiving AABB hitbox)
        if (this.checkPipeCollision(pipe)) {
          this.triggerCollision(false);
          return;
        }

        if (pipe.x + pipe.width < -24) {
          this.pipes.splice(i, 1);
        }
      }

      // Move & collect Golden Fish
      for (let i = this.fishes.length - 1; i >= 0; i--) {
        const fish = this.fishes[i];
        fish.x -= speed * dt;
        fish.phase += dt * 4.5;
        fish.y = fish.baseY + Math.sin(fish.phase) * 4;

        if (!fish.collected) {
          const dx = this.cat.x - fish.x;
          const dy = this.cat.y - fish.y;
          if (dx * dx + dy * dy < 15 * 15) {
            fish.collected = true;
            this.fishCollected += 1;
            soundFX.playFishBonus();
            this.awardPoints(2, fish.x, fish.y - 8, '#fde047', TRANSLATIONS[this.language].fishPopup);
            for (let k = 0; k < 10; k++) {
              const angle = (k / 10) * Math.PI * 2;
              this.spawnParticle('star', fish.x, fish.y, {
                vx: Math.cos(angle) * (35 + Math.random() * 25),
                vy: Math.sin(angle) * (35 + Math.random() * 25),
                life: 0.45 + Math.random() * 0.2,
                size: 2,
                color: k % 2 === 0 ? '#fef08a' : '#fb923c',
                gravity: 25,
              });
            }
          }
        }

        if (fish.x < -20 || fish.collected) {
          if (fish.x < -20) this.fishes.splice(i, 1);
        }
      }
    }
  }

  private spawnBambooPipe(): void {
    const gapHeight = this.getCurrentGapHeight();
    const minMargin = 34 + gapHeight / 2;
    const maxMargin = PLAYABLE_HEIGHT - 34 - gapHeight / 2;
    const gapY = minMargin + Math.random() * Math.max(10, maxMargin - minMargin);

    // Moving pipes unlock at score >= 6
    const movingChance = this.score >= 6 ? Math.min(0.5, 0.2 + (this.score - 6) * 0.018) : 0;
    const isMoving = Math.random() < movingChance;
    const moveAmp = isMoving ? 12 + Math.min(12, Math.floor(this.score / 5)) : 0;
    const clampedBaseGapY = isMoving
      ? Math.max(minMargin + moveAmp, Math.min(maxMargin - moveAmp, gapY))
      : gapY;

    const topLeaves: BambooLeafDeco[] = [];
    const bottomLeaves: BambooLeafDeco[] = [];

    if (Math.random() < 0.75) {
      topLeaves.push({
        offsetY: 20 + Math.floor(Math.random() * 28),
        side: Math.random() < 0.5 ? -1 : 1,
        variant: Math.random() < 0.5 ? 0 : 1,
      });
    }
    if (Math.random() < 0.75) {
      bottomLeaves.push({
        offsetY: 18 + Math.floor(Math.random() * 32),
        side: Math.random() < 0.5 ? -1 : 1,
        variant: Math.random() < 0.5 ? 0 : 1,
      });
    }

    const pipeX = this.virtualWidth + 16;
    const pipe: BambooPipe = {
      id: this.nextPipeId++,
      x: pipeX,
      width: PIPE_WIDTH,
      gapY: clampedBaseGapY,
      baseGapY: clampedBaseGapY,
      gapHeight,
      passed: false,
      isMoving,
      moveAmp,
      moveSpeed: 1.5 + Math.random() * 0.7,
      movePhase: Math.random() * Math.PI * 2,
      topLeaves,
      bottomLeaves,
    };

    this.pipes.push(pipe);

    // Spawn a Golden Fish bonus inside gap (~35% chance once score >= 2)
    if (this.score >= 2 && Math.random() < 0.35) {
      const offsetY = (Math.random() - 0.5) * (gapHeight * 0.38);
      this.fishes.push({
        id: this.nextFishId++,
        x: pipeX + PIPE_WIDTH / 2,
        y: clampedBaseGapY + offsetY,
        baseY: clampedBaseGapY + offsetY,
        phase: Math.random() * Math.PI * 2,
        collected: false,
      });
    }
  }

  private checkPipeCollision(pipe: BambooPipe): boolean {
    const catLeft = this.cat.x - CAT_HITBOX_HALF_W;
    const catRight = this.cat.x + CAT_HITBOX_HALF_W;
    const catTop = this.cat.y - CAT_HITBOX_HALF_H;
    const catBottom = this.cat.y + CAT_HITBOX_HALF_H;

    const pipeLeft = pipe.x + 1;
    const pipeRight = pipe.x + pipe.width - 1;

    if (catRight <= pipeLeft || catLeft >= pipeRight) {
      return false;
    }

    const gapTop = pipe.gapY - pipe.gapHeight / 2;
    const gapBottom = pipe.gapY + pipe.gapHeight / 2;

    return catTop < gapTop || catBottom > gapBottom;
  }

  private awardPoints(
    delta: number,
    popupX: number,
    popupY: number,
    color: string,
    customLabel?: string
  ): void {
    const prevTen = Math.floor(this.score / 10);
    this.score += delta;
    const nextTen = Math.floor(this.score / 10);

    if (this.score > this.highScore) {
      this.highScore = this.score;
      this.isNewBest = true;
      this.saveHighScore(this.highScore);
    }

    if (nextTen > prevTen) {
      soundFX.playMilestone();
      this.popups.push({
        x: popupX,
        y: popupY - 6,
        vy: -24,
        text: TRANSLATIONS[this.language].milestonePopup(this.score),
        color: '#a3e635',
        life: 0.9,
        maxLife: 0.9,
      });
    } else if (!customLabel) {
      soundFX.playScore(this.score);
    }

    if (customLabel) {
      this.popups.push({
        x: popupX,
        y: popupY,
        vy: -22,
        text: customLabel,
        color,
        life: 0.85,
        maxLife: 0.85,
      });
    }

    // Sparkle celebration around cat
    for (let i = 0; i < 4; i++) {
      this.spawnParticle('sparkle', this.cat.x + 4, this.cat.y - 4, {
        vx: (Math.random() - 0.5) * 45,
        vy: -20 - Math.random() * 30,
        life: 0.35 + Math.random() * 0.2,
        size: 2,
        color: i % 2 === 0 ? '#fef08a' : '#bef264',
        gravity: 50,
      });
    }

    this.emitSnapshot();
  }

  private triggerCollision(hitGroundImmediately: boolean): void {
    this.cat.isDead = true;
    this.hitstopTimer = 0.055; // 55ms crisp impact freeze
    this.shakeIntensity = 5.5;
    this.flashAlpha = 0.55;
    this.crashFallTimer = 0;
    this.cat.vy = hitGroundImmediately ? 0 : -110; // Small bounce before tumbling down

    soundFX.playCrash();

    // Crash burst particles (stars & bamboo chips)
    for (let i = 0; i < 14; i++) {
      const angle = (i / 14) * Math.PI * 2;
      const spd = 40 + Math.random() * 55;
      this.spawnParticle(i % 2 === 0 ? 'star' : 'leaf', this.cat.x, this.cat.y, {
        vx: Math.cos(angle) * spd,
        vy: Math.sin(angle) * spd - 20,
        life: 0.55 + Math.random() * 0.25,
        size: 2,
        color: i % 3 === 0 ? '#fef08a' : i % 3 === 1 ? '#fb7185' : '#a3e635',
        gravity: 160,
      });
    }

    if (hitGroundImmediately) {
      this.finishGameOver();
    }
  }

  private finishGameOver(): void {
    if (this.gameState === 'GAME_OVER') return;
    this.gameState = 'GAME_OVER';
    this.gameOverLockTimer = 0.35; // Prevent accidental instant restart
    this.emitSnapshot();
  }

  private spawnParticle(
    kind: ParticleKind,
    x: number,
    y: number,
    opts: {
      vx: number;
      vy: number;
      life: number;
      size: number;
      color: string;
      gravity: number;
    }
  ): void {
    for (let i = 0; i < this.particles.length; i++) {
      const p = this.particles[i];
      if (!p.active) {
        p.active = true;
        p.kind = kind;
        p.x = x;
        p.y = y;
        p.vx = opts.vx;
        p.vy = opts.vy;
        p.life = opts.life;
        p.maxLife = opts.life;
        p.size = opts.size;
        p.color = opts.color;
        p.gravity = opts.gravity;
        p.phase = Math.random() * Math.PI * 2;
        return;
      }
    }
  }

  private updateParticles(dt: number): void {
    for (let i = 0; i < this.particles.length; i++) {
      const p = this.particles[i];
      if (!p.active) continue;

      p.life -= dt;
      if (p.life <= 0 || p.x < -20) {
        p.active = false;
        continue;
      }

      p.vy += p.gravity * dt;
      if (p.kind === 'firefly') {
        p.phase += dt * 4;
        p.y += Math.sin(p.phase) * 8 * dt;
      }
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
  }

  private updatePopups(dt: number): void {
    for (let i = this.popups.length - 1; i >= 0; i--) {
      const pop = this.popups[i];
      pop.life -= dt;
      pop.y += pop.vy * dt;
      if (pop.life <= 0) {
        this.popups.splice(i, 1);
      }
    }
  }

  private render(): void {
    renderPixelWorld(this.ctx, {
      width: this.virtualWidth,
      height: this.virtualHeight,
      time: this.time,
      scrollX: this.scrollX,
      score: this.score,
      gameState: this.gameState,
      cat: this.cat,
      catSkin: this.catSkin,
      pipes: this.pipes,
      fishes: this.fishes,
      particles: this.particles,
      popups: this.popups,
      clouds: this.clouds,
      shakeX: this.shakeX,
      shakeY: this.shakeY,
      flashAlpha: this.flashAlpha,
    });
  }

  private emitSnapshot(): void {
    this.onSnapshot({
      gameState: this.gameState,
      score: this.score,
      highScore: this.highScore,
      fishCollected: this.fishCollected,
      pipesCleared: this.pipesCleared,
      isNewBest: this.isNewBest,
    });
  }
}
