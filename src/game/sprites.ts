import { CatSkinId } from './types';

export type CatFrameKey = 'flap' | 'glide' | 'fall' | 'bonk' | 'blink';

// 22x17 crisp pixel art cat frames!
// Legend:
// . = transparent
// O = outline (dark)
// B = primary body fur
// S = stripe / secondary patch
// D = shadow fur
// W = cream/white belly, muzzle & paws
// P = pink inner ear / nose / blush
// E = eye pupil/iris
// G = eye glint (white)
// C = collar / scarf
// L = gold bell

const CAT_FRAME_FLAP: string[] = [
  '.........OO......OO...',
  '........OBBO....OBBO..',
  '........OBPOOOOOOBPO..',
  '.......OBBBBBBBBBBBBO.',
  '.......OBBSBBBSBBBBBO.',
  '.......OBBGEBBBGEBBBO.',
  '..OO...OBBBBBPBBBBBBO.',
  '.OBBO..OWWWWWWWWWWWWO.',
  '.OBSO.OCCCCCCCCCCCCO..',
  '..OBBOOBBBBBBBBLBBO...',
  '..OBBBBBBSBBBSBBBBO...',
  '...OBBBBBBBBBBBBBO....',
  '...OWWOBBBBBBBOWWO....',
  '....OO.OBBBBBO.OO.....',
  '.......OWWOOWWO.......',
  '........OO..OO........',
];

const CAT_FRAME_GLIDE: string[] = [
  '.........OO......OO...',
  '........OBBO....OBBO..',
  '........OBPOOOOOOBPO..',
  '.......OBBBBBBBBBBBBO.',
  '.......OBBSBBBSBBBBBO.',
  '.......OBBGEBBBGEBBBO.',
  '.......OBBBBBPBBBBBBO.',
  '.OOO...OWWWWWWWWWWWWO.',
  'OBBSOOOCCCCCLLLLCCCCO.',
  'OOBBBBBBBBBBBBBBBBO...',
  '..OBBBBSBBBSBBBBBBO...',
  '...OBBBBBBBBBBBBBO....',
  '...OBBBOWWOBBBOWWO....',
  '....OO..OO..OO..OO....',
  '......................',
  '......................',
];

const CAT_FRAME_FALL: string[] = [
  '.........OO......OO...',
  '........OBBO....OBBO..',
  '........OBPOOOOOOBPO..',
  '.......OBBBBBBBBBBBBO.',
  '.......OBBSBBBSBBBBBO.',
  '.......OBBGEBBBGEBBBO.',
  '.......OBBBBBPBBBBBBO.',
  '....OO.OWWWWWWWWWWWWO.',
  '...OBBOCCCCCCCCCCCCO..',
  '..OBSOOBBBBBBBBLBBO...',
  '..OBBOOBBSBBBSBBBBO...',
  '...OO..OBBBBBBBBBO....',
  '.......OWWOBBBOWWO....',
  '........OOOBBBOOO.....',
  '..........OWWO........',
  '...........OO.........',
];

const CAT_FRAME_BLINK: string[] = [
  '.........OO......OO...',
  '........OBBO....OBBO..',
  '........OBPOOOOOOBPO..',
  '.......OBBBBBBBBBBBBO.',
  '.......OBBSBBBSBBBBBO.',
  '.......OBBOOOBBOOOBBO.',
  '.......OBBBBBPBBBBBBO.',
  '.OOO...OWWWWWWWWWWWWO.',
  'OBBSOOOCCCCCLLLLCCCCO.',
  'OOBBBBBBBBBBBBBBBBO...',
  '..OBBBBSBBBSBBBBBBO...',
  '...OBBBBBBBBBBBBBO....',
  '...OBBBOWWOBBBOWWO....',
  '....OO..OO..OO..OO....',
  '......................',
  '......................',
];

const CAT_FRAME_BONK: string[] = [
  '.........OO......OO...',
  '........OBBO....OBBO..',
  '........OBPOOOOOOBPO..',
  '.......OBBBBBBBBBBBBO.',
  '.......OBBSBBBSBBBBBO.',
  '.......OBOOBBBBOOBBBO.',
  '.......OBOBBPBBOBBBBO.',
  '.OOO...OWWWWWWWWWWWWO.',
  'OBBSOOOCCCCCLLLLCCCCO.',
  'OOBBBBBBBBBBBBBBBBO...',
  '..OBBBBSBBBSBBBBBBO...',
  '...OBBBBBBBBBBBBBO....',
  '...OWWOBBBBBBBOWWO....',
  '....OO.OBBBBBO.OO.....',
  '........OO..OO........',
  '......................',
];

const SKIN_PALETTES: Record<CatSkinId, Record<string, string>> = {
  ginger: {
    O: '#261710',
    B: '#f59e0b',
    S: '#c2410c',
    D: '#d97706',
    W: '#fef3c7',
    P: '#fb7185',
    E: '#15803d',
    G: '#ffffff',
    C: '#dc2626',
    L: '#fde047',
  },
  calico: {
    O: '#241b17',
    B: '#fffbeb',
    S: '#ea580c',
    D: '#44403c',
    W: '#ffffff',
    P: '#f472b6',
    E: '#b45309',
    G: '#ffffff',
    C: '#0d9488',
    L: '#fde047',
  },
  tuxedo: {
    O: '#0f172a',
    B: '#27272a',
    S: '#3f3f46',
    D: '#18181b',
    W: '#f8fafc',
    P: '#fda4af',
    E: '#eab308',
    G: '#ffffff',
    C: '#e11d48',
    L: '#fde047',
  },
};

// Golden Fish collectible 12x8 pixel matrix
const GOLDEN_FISH_MATRIX: string[] = [
  '....OOOO....',
  '..OOYYYYOO..',
  'OOGYYYYYEYO.',
  'OYOYYYYYYYO.',
  'OYOYYYYYYDO.',
  'OOGYYYYYDDO.',
  '..OODDDDOO..',
  '....OOOO....',
];

const FISH_PALETTE: Record<string, string> = {
  O: '#451a03',
  Y: '#facc15',
  G: '#fef9c3',
  D: '#ea580c',
  E: '#1e293b',
};

const spriteCache = new Map<string, HTMLCanvasElement>();

function bakeMatrix(
  key: string,
  matrix: string[],
  palette: Record<string, string>,
  overrideChar?: Record<string, string>
): HTMLCanvasElement {
  const cached = spriteCache.get(key);
  if (cached) return cached;

  const height = matrix.length;
  const width = matrix[0].length;
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d')!;

  for (let y = 0; y < height; y++) {
    const row = matrix[y];
    for (let x = 0; x < width; x++) {
      const ch = row[x];
      if (ch === '.') continue;
      const color = (overrideChar && overrideChar[ch]) || palette[ch];
      if (!color) continue;
      ctx.fillStyle = color;
      ctx.fillRect(x, y, 1, 1);
    }
  }

  spriteCache.set(key, canvas);
  return canvas;
}

export function getCatSprite(skin: CatSkinId, frame: CatFrameKey): HTMLCanvasElement {
  const matrixMap: Record<CatFrameKey, string[]> = {
    flap: CAT_FRAME_FLAP,
    glide: CAT_FRAME_GLIDE,
    fall: CAT_FRAME_FALL,
    blink: CAT_FRAME_BLINK,
    bonk: CAT_FRAME_BONK,
  };

  // For calico, give one ear/stripe charcoal and one orange for true 3-color look
  const palette = SKIN_PALETTES[skin];
  const key = `cat_${skin}_${frame}`;
  if (spriteCache.has(key)) return spriteCache.get(key)!;

  const canvas = bakeMatrix(key, matrixMap[frame], palette);
  if (skin === 'calico') {
    const ctx = canvas.getContext('2d')!;
    // Add dark charcoal calico patch on ear/back
    ctx.fillStyle = '#332924';
    ctx.fillRect(9, 1, 2, 2);
    ctx.fillRect(10, 4, 3, 2);
    ctx.fillRect(2, 8, 2, 2);
    ctx.fillRect(10, 10, 4, 2);
  }
  return canvas;
}

export function getGoldenFishSprite(): HTMLCanvasElement {
  return bakeMatrix('golden_fish', GOLDEN_FISH_MATRIX, FISH_PALETTE);
}
