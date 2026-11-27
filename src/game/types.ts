export type GameState = 'TITLE_MENU' | 'READY' | 'PLAYING' | 'PAUSED' | 'GAME_OVER';

export type CatSkinId = 'ginger' | 'calico' | 'tuxedo';

export interface CatSkinMeta {
  id: CatSkinId;
  name: string;
  subtitle: string;
}

export const CAT_SKINS: CatSkinMeta[] = [
  {
    id: 'ginger',
    name: 'Mèo Mướp Vàng',
    subtitle: 'Nhanh nhẹn',
  },
  {
    id: 'calico',
    name: 'Mèo Tam Thể',
    subtitle: 'May mắn',
  },
  {
    id: 'tuxedo',
    name: 'Mèo Mực',
    subtitle: 'Linh hoạt',
  },
];

export interface CatEntity {
  x: number;
  y: number;
  vy: number;
  rotation: number;
  scaleX: number;
  scaleY: number;
  wingPhase: number;
  flapTimer: number;
  blinkTimer: number;
  isDead: boolean;
}

export interface BambooLeafDeco {
  offsetY: number;
  side: -1 | 1;
  variant: 0 | 1;
}

export interface BambooPipe {
  id: number;
  x: number;
  width: number;
  gapY: number;
  baseGapY: number;
  gapHeight: number;
  passed: boolean;
  isMoving: boolean;
  moveAmp: number;
  moveSpeed: number;
  movePhase: number;
  topLeaves: BambooLeafDeco[];
  bottomLeaves: BambooLeafDeco[];
}

export interface CollectibleFish {
  id: number;
  x: number;
  y: number;
  baseY: number;
  phase: number;
  collected: boolean;
}

export type ParticleKind = 'dust' | 'leaf' | 'sparkle' | 'star' | 'firefly';

export interface Particle {
  active: boolean;
  kind: ParticleKind;
  x: number;
  y: number;
  vx: number;
  vy: number;
  life: number;
  maxLife: number;
  size: number;
  color: string;
  gravity: number;
  phase: number;
}

export interface Cloud {
  x: number;
  y: number;
  width: number;
  speed: number;
  variant: 0 | 1 | 2;
}

export interface ScorePopup {
  x: number;
  y: number;
  vy: number;
  text: string;
  color: string;
  life: number;
  maxLife: number;
}

export interface GameSnapshot {
  gameState: GameState;
  score: number;
  highScore: number;
  fishCollected: number;
  pipesCleared: number;
  isNewBest: boolean;
}
