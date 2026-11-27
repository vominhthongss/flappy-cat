import { getCatSprite, getGoldenFishSprite, CatFrameKey } from './sprites';
import {
  BambooPipe,
  CatEntity,
  CatSkinId,
  Cloud,
  CollectibleFish,
  GameState,
  Particle,
  ScorePopup,
} from './types';

export const VIRTUAL_HEIGHT = 270;
export const GROUND_HEIGHT = 34;
export const PLAYABLE_HEIGHT = VIRTUAL_HEIGHT - GROUND_HEIGHT; // 236

interface BiomePalette {
  skyBands: [string, string, string, string, string];
  celestialType: 'sun' | 'sunset' | 'moon';
  celestialColor: string;
  celestialGlow: string;
  mountainFar: string;
  mountainNear: string;
  pagodaColor: string;
  bambooFar: string;
  bambooMid: string;
  bambooMidNode: string;
  cloudMain: string;
  cloudShade: string;
  starAlpha: number;
  ambientTint: string;
}

const BIOMES: BiomePalette[] = [
  // 0: Morning Bamboo Mist (Bình Minh Rừng Trúc)
  {
    skyBands: ['#67b7d1', '#85cce0', '#a9dfeb', '#d2f0eb', '#e9f7df'],
    celestialType: 'sun',
    celestialColor: '#fef08a',
    celestialGlow: '#fde047',
    mountainFar: '#7cb5a7',
    mountainNear: '#5d998a',
    pagodaColor: '#487a6e',
    bambooFar: '#4c8566',
    bambooMid: '#3a6e4c',
    bambooMidNode: '#2c573b',
    cloudMain: '#ffffff',
    cloudShade: '#cde8e8',
    starAlpha: 0,
    ambientTint: 'rgba(255,255,255,0)',
  },
  // 1: Golden Hour Sunset (Hoàng Hôn Vàng)
  {
    skyBands: ['#4f3b69', '#8a4f6d', '#c96b59', '#eb9c5c', '#fcd074'],
    celestialType: 'sunset',
    celestialColor: '#ffedd5',
    celestialGlow: '#fb923c',
    mountainFar: '#704c61',
    mountainNear: '#54384a',
    pagodaColor: '#3b2436',
    bambooFar: '#453e4d',
    bambooMid: '#313638',
    bambooMidNode: '#222629',
    cloudMain: '#fde68a',
    cloudShade: '#e89d6b',
    starAlpha: 0.25,
    ambientTint: 'rgba(251, 146, 60, 0.06)',
  },
  // 2: Moonlit Lantern Night (Đêm Trăng Thanh)
  {
    skyBands: ['#0c152b', '#132242', '#1b3259', '#25446b', '#325a7a'],
    celestialType: 'moon',
    celestialColor: '#fefce8',
    celestialGlow: '#bae6fd',
    mountainFar: '#1b354d',
    mountainNear: '#14293b',
    pagodaColor: '#0c1a26',
    bambooFar: '#12302c',
    bambooMid: '#0d2420',
    bambooMidNode: '#071714',
    cloudMain: '#64748b',
    cloudShade: '#475569',
    starAlpha: 0.9,
    ambientTint: 'rgba(15, 23, 42, 0.12)',
  },
];

export interface RenderContextState {
  width: number;
  height: number;
  time: number;
  scrollX: number;
  score: number;
  gameState: GameState;
  cat: CatEntity;
  catSkin: CatSkinId;
  pipes: BambooPipe[];
  fishes: CollectibleFish[];
  particles: Particle[];
  popups: ScorePopup[];
  clouds: Cloud[];
  shakeX: number;
  shakeY: number;
  flashAlpha: number;
}

function getBiomeForScore(score: number): BiomePalette {
  const cycle = Math.floor(score / 12) % 3;
  return BIOMES[cycle];
}

export function renderPixelWorld(ctx: CanvasRenderingContext2D, state: RenderContextState): void {
  const { width, height, time, scrollX, score } = state;
  const biome = getBiomeForScore(score);

  ctx.imageSmoothingEnabled = false;
  ctx.save();

  // Apply decaying camera shake snapped to whole pixels
  const sx = Math.round(state.shakeX);
  const sy = Math.round(state.shakeY);
  ctx.translate(sx, sy);

  // 1. Banded pixel sky + subtle dithered transitions
  drawPixelSky(ctx, width, biome, time);

  // 2. Celestial body (sun / sunset / crescent moon)
  drawCelestial(ctx, width, biome, time);

  // 3. Distant Misty Mountains & Traditional Pagoda (0.08x)
  drawDistantMountainsAndPagoda(ctx, width, scrollX * 0.08, biome);

  // 4. Drifting Pixel Clouds (0.18x)
  drawClouds(ctx, state.clouds, biome);

  // 5. Far Bamboo Silhouettes (0.24x)
  drawParallaxBambooLayer(ctx, width, scrollX * 0.24, 54, 7, biome.bambooFar, null);

  // 6. Midground Bamboo Grove (0.45x)
  drawParallaxBambooLayer(ctx, width, scrollX * 0.45, 76, 11, biome.bambooMid, biome.bambooMidNode);

  // 7. Ambient background fireflies / petals (behind pipes)
  drawParticles(ctx, state.particles, 'firefly');

  // 8. Foreground Bamboo Pipes (Obstacles)
  for (let i = 0; i < state.pipes.length; i++) {
    drawBambooPipe(ctx, state.pipes[i], time);
  }

  // 9. Golden Fish Collectibles
  for (let i = 0; i < state.fishes.length; i++) {
    const fish = state.fishes[i];
    if (!fish.collected) {
      drawCollectibleFish(ctx, fish, time);
    }
  }

  // 10. Foreground Particles (dust, leaves, sparkles, crash stars)
  drawParticles(ctx, state.particles, 'non-firefly');

  // 11. Scrolling Mossy Earth & Grass Floor
  drawGround(ctx, width, scrollX);

  // 12. The Cat Hero
  drawCatHero(ctx, state.cat, state.catSkin, state.gameState, time);

  // 13. Floating Score Popups (+2 Cá Vàng, etc.)
  drawScorePopups(ctx, state.popups);

  // 14. Brief white hit-flash on impact
  if (state.flashAlpha > 0.01) {
    ctx.fillStyle = `rgba(255, 251, 235, ${state.flashAlpha.toFixed(3)})`;
    ctx.fillRect(-10, -10, width + 20, height + 20);
  }

  ctx.restore();
}

function drawPixelSky(
  ctx: CanvasRenderingContext2D,
  width: number,
  biome: BiomePalette,
  time: number
): void {
  const bands = biome.skyBands;
  const bandHeight = Math.ceil(PLAYABLE_HEIGHT / bands.length);

  for (let i = 0; i < bands.length; i++) {
    const y = i * bandHeight;
    ctx.fillStyle = bands[i];
    ctx.fillRect(-8, y, width + 16, bandHeight + 1);

    // Checkerboard pixel dithering seam between bands
    if (i < bands.length - 1) {
      const seamY = y + bandHeight - 2;
      ctx.fillStyle = bands[i + 1];
      for (let x = 0; x < width; x += 4) {
        ctx.fillRect(x, seamY, 2, 1);
        ctx.fillRect(x + 2, seamY + 1, 2, 1);
      }
    }
  }

  // Twinkling pixel stars for sunset/night biomes
  if (biome.starAlpha > 0) {
    for (let i = 0; i < 36; i++) {
      const px = ((i * 97 + 19) % Math.max(240, width)) | 0;
      const py = ((i * 53 + 11) % 118) | 0;
      const twinkle = Math.sin(time * 2.6 + i * 1.7);
      const alpha = biome.starAlpha * (0.45 + 0.55 * (twinkle * 0.5 + 0.5));
      ctx.fillStyle = i % 5 === 0 ? `rgba(254, 240, 138, ${alpha.toFixed(2)})` : `rgba(248, 250, 252, ${alpha.toFixed(2)})`;
      const size = i % 7 === 0 && twinkle > 0.4 ? 2 : 1;
      ctx.fillRect(px, py, size, size);
    }
  }
}

function drawCelestial(
  ctx: CanvasRenderingContext2D,
  width: number,
  biome: BiomePalette,
  time: number
): void {
  const cx = Math.round(width * 0.76);
  const cy = biome.celestialType === 'sunset' ? 112 : 44;

  if (biome.celestialType === 'moon') {
    // Soft pixel halo
    ctx.fillStyle = 'rgba(186, 230, 253, 0.14)';
    ctx.fillRect(cx - 14, cy - 12, 28, 24);
    ctx.fillRect(cx - 12, cy - 14, 24, 28);

    // Full glowing pixel moon
    ctx.fillStyle = biome.celestialColor;
    drawPixelCircle(ctx, cx, cy, 10);
    // Crescent cutout using night sky band color
    ctx.fillStyle = biome.skyBands[1];
    drawPixelCircle(ctx, cx + 4, cy - 2, 8);
  } else {
    const pulse = Math.sin(time * 1.5) > 0 ? 1 : 0;
    ctx.fillStyle =
      biome.celestialType === 'sunset'
        ? 'rgba(251, 146, 60, 0.24)'
        : 'rgba(253, 224, 71, 0.24)';
    drawPixelCircle(ctx, cx, cy, 15 + pulse);
    ctx.fillStyle = biome.celestialGlow;
    drawPixelCircle(ctx, cx, cy, 12);
    ctx.fillStyle = biome.celestialColor;
    drawPixelCircle(ctx, cx, cy, 9);
  }
}

function drawPixelCircle(
  ctx: CanvasRenderingContext2D,
  cx: number,
  cy: number,
  r: number
): void {
  for (let dy = -r; dy <= r; dy++) {
    const span = Math.floor(Math.sqrt(r * r - dy * dy));
    ctx.fillRect(cx - span, cy + dy, span * 2 + 1, 1);
  }
}

function drawDistantMountainsAndPagoda(
  ctx: CanvasRenderingContext2D,
  width: number,
  offset: number,
  biome: BiomePalette
): void {
  const baseLine = PLAYABLE_HEIGHT;

  // Far mountain ridge
  ctx.fillStyle = biome.mountainFar;
  const span1 = 160;
  const shift1 = ((offset % span1) + span1) % span1;
  for (let startX = -shift1 - span1; startX < width + span1; startX += span1) {
    const x0 = Math.round(startX);
    // Stepped pixel mountain silhouette
    for (let dx = 0; dx < span1; dx += 2) {
      const t = dx / span1;
      const h = Math.round(
        34 + Math.sin(t * Math.PI * 2) * 18 + Math.cos(t * Math.PI * 4) * 7
      );
      ctx.fillRect(x0 + dx, baseLine - h, 2, h);
    }
  }

  // Near mountain ridge with an occasional pixel pagoda silhouette
  const span2 = 240;
  const shift2 = (((offset * 1.35) % span2) + span2) % span2;
  for (let startX = -shift2 - span2; startX < width + span2; startX += span2) {
    const x0 = Math.round(startX);
    ctx.fillStyle = biome.mountainNear;
    for (let dx = 0; dx < span2; dx += 2) {
      const t = dx / span2;
      const h = Math.round(24 + Math.sin(t * Math.PI * 2 + 1.1) * 14);
      ctx.fillRect(x0 + dx, baseLine - h, 2, h);
    }

    // Traditional pixel pagoda perched on hill crest
    const px = x0 + 68;
    const py = baseLine - 36;
    ctx.fillStyle = biome.pagodaColor;
    // Base & 3 tiers
    ctx.fillRect(px - 6, py + 12, 12, 16);
    // Tier 1 roof
    ctx.fillRect(px - 10, py + 10, 20, 2);
    ctx.fillRect(px - 11, py + 9, 2, 1);
    ctx.fillRect(px + 9, py + 9, 2, 1);
    // Tier 2 body & roof
    ctx.fillRect(px - 5, py + 5, 10, 5);
    ctx.fillRect(px - 8, py + 4, 16, 2);
    ctx.fillRect(px - 9, py + 3, 2, 1);
    ctx.fillRect(px + 7, py + 3, 2, 1);
    // Tier 3 roof & spire
    ctx.fillRect(px - 3, py, 6, 4);
    ctx.fillRect(px - 6, py - 1, 12, 2);
    ctx.fillRect(px - 1, py - 6, 2, 5);
  }
}

function drawClouds(ctx: CanvasRenderingContext2D, clouds: Cloud[], biome: BiomePalette): void {
  for (let i = 0; i < clouds.length; i++) {
    const c = clouds[i];
    const x = Math.round(c.x);
    const y = Math.round(c.y);
    const w = c.width;

    // Shade underbelly
    ctx.fillStyle = biome.cloudShade;
    ctx.fillRect(x + 2, y + 6, w - 4, 4);

    // Main puffy pixel cloud blocks
    ctx.fillStyle = biome.cloudMain;
    ctx.fillRect(x, y + 4, w, 4);
    ctx.fillRect(x + 4, y + 1, w - 8, 5);
    ctx.fillRect(x + Math.round(w * 0.25), y - 2, Math.round(w * 0.45), 4);
  }
}

function drawParallaxBambooLayer(
  ctx: CanvasRenderingContext2D,
  width: number,
  offset: number,
  spacing: number,
  stalkWidth: number,
  stalkColor: string,
  nodeColor: string | null
): void {
  const shift = ((offset % spacing) + spacing) % spacing;
  let idx = Math.floor(offset / spacing);

  for (let x = -shift - spacing; x < width + spacing; x += spacing) {
    const px = Math.round(x + ((idx * 17) % 14) - 7);
    const w = stalkWidth + (idx % 2);
    ctx.fillStyle = stalkColor;
    ctx.fillRect(px, 0, w, PLAYABLE_HEIGHT);

    if (nodeColor) {
      ctx.fillStyle = nodeColor;
      for (let ny = 18 + ((idx * 11) % 16); ny < PLAYABLE_HEIGHT; ny += 28) {
        ctx.fillRect(px - 1, ny, w + 2, 2);
      }
      // Subtle silhouette leaves
      ctx.fillStyle = stalkColor;
      const leafY = 48 + ((idx * 29) % 80);
      const dir = idx % 2 === 0 ? 1 : -1;
      const lx = dir > 0 ? px + w : px - 6;
      ctx.fillRect(lx, leafY, 6, 2);
      ctx.fillRect(lx + (dir > 0 ? 2 : -2), leafY + 2, 5, 1);
    }
    idx++;
  }
}

function drawBambooPipe(ctx: CanvasRenderingContext2D, pipe: BambooPipe, time: number): void {
  const x = Math.round(pipe.x);
  const w = pipe.width;
  const topEnd = Math.round(pipe.gapY - pipe.gapHeight / 2);
  const bottomStart = Math.round(pipe.gapY + pipe.gapHeight / 2);

  // Draw top bamboo column hanging down
  if (topEnd > 0) {
    drawSegmentedBambooColumn(ctx, x, 0, w, topEnd, true, pipe.isMoving, time, pipe.topLeaves);
  }

  // Draw bottom bamboo column rising from ground
  if (bottomStart < PLAYABLE_HEIGHT) {
    drawSegmentedBambooColumn(
      ctx,
      x,
      bottomStart,
      w,
      PLAYABLE_HEIGHT - bottomStart,
      false,
      pipe.isMoving,
      time,
      pipe.bottomLeaves
    );
  }
}

function drawSegmentedBambooColumn(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  isTop: boolean,
  isMoving: boolean,
  time: number,
  leaves: BambooPipe['topLeaves']
): void {
  const capHeight = 8;
  const capY = isTop ? y + h - capHeight : y;
  const shaftY = isTop ? y : y + capHeight;
  const shaftH = Math.max(0, h - capHeight);

  // 1. Bamboo shaft with cylindrical 6-band pixel shading
  if (shaftH > 0) {
    // Dark outline
    ctx.fillStyle = '#142607';
    ctx.fillRect(x, shaftY, w, shaftH);

    // Cylindrical green gradients
    ctx.fillStyle = '#365314'; // shadow left
    ctx.fillRect(x + 1, shaftY, 3, shaftH);

    ctx.fillStyle = '#4d7c0f'; // mid-dark
    ctx.fillRect(x + 4, shaftY, 3, shaftH);

    ctx.fillStyle = '#65a30d'; // main vibrant bamboo
    ctx.fillRect(x + 7, shaftY, w - 14, shaftH);

    ctx.fillStyle = '#a3e635'; // bright highlight strip
    ctx.fillRect(x + 8, shaftY, 3, shaftH);

    ctx.fillStyle = '#d9f99d'; // crisp specular highlight
    ctx.fillRect(x + 9, shaftY, 1, shaftH);

    ctx.fillStyle = '#3f6212'; // right shadow
    ctx.fillRect(x + w - 7, shaftY, 4, shaftH);

    ctx.fillStyle = '#263d0b'; // far right shadow
    ctx.fillRect(x + w - 3, shaftY, 2, shaftH);

    // Horizontal bamboo nodes (đốt tre) spaced every 26px from the cap
    const nodeStep = 26;
    if (isTop) {
      for (let ny = capY - nodeStep; ny > y + 3; ny -= nodeStep) {
        drawBambooNodeRing(ctx, x, ny, w);
      }
    } else {
      for (let ny = capY + capHeight + nodeStep; ny < y + h - 4; ny += nodeStep) {
        drawBambooNodeRing(ctx, x, ny, w);
      }
    }

    // Sprouting pixel bamboo leaves on select nodes
    for (let i = 0; i < leaves.length; i++) {
      const leaf = leaves[i];
      const ly = isTop ? capY - leaf.offsetY : capY + capHeight + leaf.offsetY;
      if (ly > shaftY + 4 && ly < shaftY + shaftH - 6) {
        drawSproutingLeaf(ctx, x, ly, w, leaf.side, leaf.variant, time);
      }
    }
  }

  // 2. Beveled cut-bamboo rim cap at the gap opening
  const capX = x - 2;
  const capW = w + 4;

  // Outline
  ctx.fillStyle = '#142607';
  ctx.fillRect(capX, capY, capW, capHeight);

  // Inner cylindrical cap shading
  ctx.fillStyle = '#365314';
  ctx.fillRect(capX + 1, capY + 1, 4, capHeight - 2);

  ctx.fillStyle = '#65a30d';
  ctx.fillRect(capX + 5, capY + 1, capW - 11, capHeight - 2);

  ctx.fillStyle = '#bef264';
  ctx.fillRect(capX + 9, capY + 1, 4, capHeight - 2);

  ctx.fillStyle = '#ecfccb';
  ctx.fillRect(capX + 10, capY + 1, 1, capHeight - 2);

  ctx.fillStyle = '#3f6212';
  ctx.fillRect(capX + capW - 6, capY + 1, 5, capHeight - 2);

  // Rim highlight & inner shadow line
  ctx.fillStyle = '#d9f99d';
  ctx.fillRect(capX + 2, isTop ? capY + capHeight - 2 : capY + 1, capW - 4, 1);

  ctx.fillStyle = '#1a2e05';
  ctx.fillRect(x + 1, isTop ? capY - 1 : capY + capHeight, w - 2, 1);

  // Moving pipe telegraph: glowing jade band + pixel arrow indicator
  if (isMoving) {
    const pulse = Math.sin(time * 6) > 0;
    ctx.fillStyle = pulse ? '#fef08a' : '#38bdf8';
    const markerY = isTop ? capY + 3 : capY + 3;
    ctx.fillRect(capX + 4, markerY, capW - 8, 2);

    // Tiny up/down pixel chevron on center of rim
    const midX = Math.round(capX + capW / 2);
    ctx.fillStyle = '#142607';
    ctx.fillRect(midX - 2, markerY - 1, 4, 4);
    ctx.fillStyle = '#fef08a';
    ctx.fillRect(midX - 1, markerY, 2, 2);
  }
}

function drawBambooNodeRing(
  ctx: CanvasRenderingContext2D,
  x: number,
  ny: number,
  w: number
): void {
  // Protruding nubs + dark groove + bright ridge
  ctx.fillStyle = '#142607';
  ctx.fillRect(x - 1, ny, w + 2, 3);
  ctx.fillStyle = '#29420b';
  ctx.fillRect(x, ny, w, 1);
  ctx.fillStyle = '#a3e635';
  ctx.fillRect(x + 1, ny + 1, w - 3, 1);
  ctx.fillStyle = '#ecfccb';
  ctx.fillRect(x + 8, ny + 1, 3, 1);
}

function drawSproutingLeaf(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  side: -1 | 1,
  variant: 0 | 1,
  time: number
): void {
  const sway = Math.round(Math.sin(time * 3.2 + y * 0.1) * 0.7);
  const lx = side === -1 ? x - 7 : x + w;

  ctx.fillStyle = '#142607';
  if (side === -1) {
    ctx.fillRect(lx + 3, y - 1, 4, 3);
    ctx.fillRect(lx, y - 2 + sway, 5, 3);
    ctx.fillStyle = '#65a30d';
    ctx.fillRect(lx + 1, y - 1 + sway, 4, 1);
    ctx.fillStyle = '#a3e635';
    ctx.fillRect(lx + 2, y - 1 + sway, 2, 1);
    if (variant === 1) {
      ctx.fillStyle = '#4d7c0f';
      ctx.fillRect(lx + 2, y + 2, 4, 2);
    }
  } else {
    ctx.fillRect(lx, y - 1, 4, 3);
    ctx.fillRect(lx + 2, y - 2 + sway, 5, 3);
    ctx.fillStyle = '#65a30d';
    ctx.fillRect(lx + 2, y - 1 + sway, 4, 1);
    ctx.fillStyle = '#a3e635';
    ctx.fillRect(lx + 3, y - 1 + sway, 2, 1);
    if (variant === 1) {
      ctx.fillStyle = '#4d7c0f';
      ctx.fillRect(lx + 1, y + 2, 4, 2);
    }
  }
}

function drawCollectibleFish(
  ctx: CanvasRenderingContext2D,
  fish: CollectibleFish,
  time: number
): void {
  const sprite = getGoldenFishSprite();
  const drawX = Math.round(fish.x - sprite.width / 2);
  const drawY = Math.round(fish.y - sprite.height / 2);

  // Subtle golden pixel shimmer ring
  const pulse = Math.sin(time * 6 + fish.phase);
  if (pulse > 0) {
    ctx.fillStyle = 'rgba(254, 240, 138, 0.5)';
    ctx.fillRect(drawX - 2, drawY + 3, 1, 2);
    ctx.fillRect(drawX + sprite.width + 1, drawY + 3, 1, 2);
    ctx.fillRect(drawX + 5, drawY - 2, 2, 1);
    ctx.fillRect(drawX + 5, drawY + sprite.height + 1, 2, 1);
  }

  ctx.drawImage(sprite, drawX, drawY);
}

function drawGround(ctx: CanvasRenderingContext2D, width: number, scrollX: number): void {
  const gy = PLAYABLE_HEIGHT;

  // Top dark border line
  ctx.fillStyle = '#142607';
  ctx.fillRect(-8, gy, width + 16, 2);

  // Lush pixel grass rim (6px tall)
  ctx.fillStyle = '#4d7c0f';
  ctx.fillRect(-8, gy + 2, width + 16, 6);

  // Scrolling diagonal grass highlight stripes
  const tileW = 16;
  const shift = ((Math.round(scrollX) % tileW) + tileW) % tileW;
  for (let x = -shift - tileW; x < width + tileW; x += tileW) {
    ctx.fillStyle = '#84cc16';
    ctx.fillRect(x, gy + 2, 8, 3);
    ctx.fillStyle = '#bef264';
    ctx.fillRect(x + 1, gy + 2, 5, 1);

    // Grass blade teeth hanging over soil
    ctx.fillStyle = '#365314';
    ctx.fillRect(x + 4, gy + 7, 3, 2);
    ctx.fillRect(x + 11, gy + 7, 4, 3);
  }

  // Rich earthen soil beneath
  ctx.fillStyle = '#5c3c24';
  ctx.fillRect(-8, gy + 8, width + 16, GROUND_HEIGHT - 8);

  ctx.fillStyle = '#462c19';
  ctx.fillRect(-8, gy + 16, width + 16, GROUND_HEIGHT - 16);

  // Scrolling pebbles & bamboo roots in soil
  const soilTile = 32;
  const soilShift = ((Math.round(scrollX) % soilTile) + soilTile) % soilTile;
  for (let x = -soilShift - soilTile; x < width + soilTile; x += soilTile) {
    ctx.fillStyle = '#7c5335';
    ctx.fillRect(x + 4, gy + 12, 4, 2);
    ctx.fillRect(x + 19, gy + 20, 5, 2);
    ctx.fillStyle = '#362112';
    ctx.fillRect(x + 13, gy + 14, 3, 2);
    ctx.fillRect(x + 26, gy + 24, 4, 2);
  }
}

function drawCatHero(
  ctx: CanvasRenderingContext2D,
  cat: CatEntity,
  skin: CatSkinId,
  gameState: GameState,
  time: number
): void {
  let frame: CatFrameKey = 'glide';

  if (cat.isDead) {
    frame = 'bonk';
  } else if (gameState === 'TITLE_MENU' || gameState === 'READY') {
    if (cat.blinkTimer > 0) {
      frame = 'blink';
    } else {
      frame = Math.sin(time * 7) > 0.45 ? 'flap' : 'glide';
    }
  } else {
    if (cat.flapTimer > 0) {
      frame = 'flap';
    } else if (cat.vy > 70) {
      frame = 'fall';
    } else if (cat.blinkTimer > 0) {
      frame = 'blink';
    } else {
      frame = 'glide';
    }
  }

  const sprite = getCatSprite(skin, frame);
  ctx.save();
  ctx.translate(Math.round(cat.x), Math.round(cat.y));
  ctx.rotate(cat.rotation);
  ctx.scale(cat.scaleX, cat.scaleY);
  ctx.drawImage(sprite, Math.round(-sprite.width / 2), Math.round(-sprite.height / 2));
  ctx.restore();
}

function drawParticles(
  ctx: CanvasRenderingContext2D,
  particles: Particle[],
  filter: 'firefly' | 'non-firefly'
): void {
  for (let i = 0; i < particles.length; i++) {
    const p = particles[i];
    if (!p.active) continue;
    if (filter === 'firefly' && p.kind !== 'firefly') continue;
    if (filter === 'non-firefly' && p.kind === 'firefly') continue;

    const lifeRatio = Math.max(0, p.life / p.maxLife);
    ctx.globalAlpha = p.kind === 'firefly' ? 0.45 + 0.45 * Math.sin(p.phase) : lifeRatio;
    ctx.fillStyle = p.color;

    const px = Math.round(p.x);
    const py = Math.round(p.y);
    const s = Math.max(1, Math.round(p.size));

    if (p.kind === 'star') {
      // Tiny pixel cross star
      ctx.fillRect(px - 1, py, 3, 1);
      ctx.fillRect(px, py - 1, 1, 3);
    } else if (p.kind === 'leaf') {
      ctx.fillRect(px, py, 3, 1);
      ctx.fillRect(px + 1, py + 1, 2, 1);
    } else {
      ctx.fillRect(px, py, s, s);
    }
  }
  ctx.globalAlpha = 1;
}

function drawScorePopups(ctx: CanvasRenderingContext2D, popups: ScorePopup[]): void {
  if (popups.length === 0) return;
  ctx.save();
  ctx.font = '700 8px "Chakra Petch", "JetBrains Mono", sans-serif';
  ctx.textAlign = 'center';
  for (let i = 0; i < popups.length; i++) {
    const pop = popups[i];
    const alpha = Math.max(0, Math.min(1, pop.life / pop.maxLife));
    ctx.globalAlpha = alpha;
    const x = Math.round(pop.x);
    const y = Math.round(pop.y);
    ctx.fillStyle = '#142607';
    ctx.fillText(pop.text, x + 1, y + 1);
    ctx.fillStyle = pop.color;
    ctx.fillText(pop.text, x, y);
  }
  ctx.restore();
}
