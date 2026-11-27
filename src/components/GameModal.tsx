import { Language, TRANSLATIONS } from '../game/i18n';
import { CatSkinId, GameState } from '../game/types';
import { PixelCatPreview } from './PixelCatPreview';

interface GameModalProps {
  language: Language;
  gameState: GameState;
  score: number;
  highScore: number;
  pipesCleared: number;
  fishCollected: number;
  isNewBest: boolean;
  catSkin: CatSkinId;
  onResume: () => void;
  onRestart: () => void;
  onReturnTitle: () => void;
}

interface MedalInfo {
  label: string;
  rim: string;
  face: string;
  highlight: string;
  ribbon: string;
}

function getMedalForScore(score: number, language: Language): MedalInfo | null {
  const medals = TRANSLATIONS[language].medals;
  if (score >= 50) {
    return {
      label: medals.platinum,
      rim: '#0e7490',
      face: '#67e8f9',
      highlight: '#ecfeff',
      ribbon: '#0284c7',
    };
  }
  if (score >= 30) {
    return {
      label: medals.gold,
      rim: '#b45309',
      face: '#facc15',
      highlight: '#fef9c3',
      ribbon: '#dc2626',
    };
  }
  if (score >= 15) {
    return {
      label: medals.silver,
      rim: '#475569',
      face: '#cbd5e1',
      highlight: '#f8fafc',
      ribbon: '#2563eb',
    };
  }
  if (score >= 5) {
    return {
      label: medals.bronze,
      rim: '#7c2d12',
      face: '#d97706',
      highlight: '#fed7aa',
      ribbon: '#15803d',
    };
  }
  return null;
}

function PixelMedalSvg({
  medal,
  medalLabel,
}: {
  medal: MedalInfo | null;
  medalLabel: string;
}) {
  if (!medal) {
    return (
      <div className="flex h-16 w-16 items-center justify-center border-[3px] border-[#c4ad7b] bg-[#f3e5be]">
        <svg viewBox="0 0 16 16" className="h-10 w-10" aria-hidden="true">
          <rect x="7" y="4" width="2" height="9" fill="#65a30d" />
          <rect x="4" y="5" width="3" height="2" fill="#84cc16" />
          <rect x="9" y="6" width="3" height="2" fill="#84cc16" />
          <rect x="5" y="13" width="6" height="2" fill="#5c3c24" />
        </svg>
      </div>
    );
  }

  return (
    <div className="flex flex-col items-center gap-1">
      <svg viewBox="0 0 20 22" className="h-16 w-16" aria-label={`${medalLabel} ${medal.label}`}>
        {/* Ribbon */}
        <rect x="6" y="0" width="3" height="5" fill={medal.ribbon} />
        <rect x="11" y="0" width="3" height="5" fill={medal.ribbon} />
        {/* Outer rim */}
        <rect x="4" y="5" width="12" height="14" fill="#2b1d12" />
        <rect x="3" y="7" width="14" height="10" fill="#2b1d12" />
        <rect x="5" y="6" width="10" height="12" fill={medal.rim} />
        <rect x="4" y="8" width="12" height="8" fill={medal.rim} />
        {/* Inner face */}
        <rect x="6" y="7" width="8" height="10" fill={medal.face} />
        <rect x="5" y="9" width="10" height="6" fill={medal.face} />
        {/* Highlight & pixel emblem */}
        <rect x="6" y="8" width="3" height="2" fill={medal.highlight} />
        <rect x="9" y="10" width="2" height="4" fill={medal.highlight} />
        <rect x="8" y="11" width="4" height="2" fill={medal.highlight} />
      </svg>
      <span className="font-pixel text-xs font-bold text-[#5c3c24]">{medal.label}</span>
    </div>
  );
}

export function GameModal({
  language,
  gameState,
  score,
  highScore,
  pipesCleared,
  fishCollected,
  isNewBest,
  catSkin,
  onResume,
  onRestart,
  onReturnTitle,
}: GameModalProps) {
  if (gameState !== 'PAUSED' && gameState !== 'GAME_OVER') {
    return null;
  }

  const t = TRANSLATIONS[language];
  const medal = getMedalForScore(score, language);

  return (
    <div
      className="fixed inset-0 z-30 flex items-center justify-center bg-black/50 p-4"
      role="dialog"
      aria-modal="true"
      aria-labelledby="game-modal-title"
    >
      <div className="pixel-panel w-full max-w-sm p-6 text-[#2b1d12]">
        {gameState === 'PAUSED' ? (
          <div className="flex flex-col items-center text-center">
            <div className="mb-3">
              <PixelCatPreview skin={catSkin} scale={3} />
            </div>
            <h2 id="game-modal-title" className="font-pixel mb-1 text-3xl font-bold">
              {t.pauseTitle}
            </h2>
            <p className="mb-6 text-sm font-medium text-[#5c3c24]">
              {t.currentScore}: <span className="font-score tabular-nums font-bold">{score}</span>
            </p>

            <div className="flex w-full flex-col gap-3">
              <button
                type="button"
                onClick={onResume}
                className="pixel-btn-primary font-pixel min-h-[46px] w-full cursor-pointer px-5 py-2.5 text-lg font-bold whitespace-nowrap focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#e86a17]"
              >
                {t.resumeBtn}
              </button>
              <button
                type="button"
                onClick={onRestart}
                className="pixel-btn-secondary font-pixel min-h-[44px] w-full cursor-pointer px-5 py-2 text-base font-bold whitespace-nowrap focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#4d7c0f]"
              >
                {t.playAgainBtn}
              </button>
              <button
                type="button"
                onClick={onReturnTitle}
                className="pixel-btn-ghost font-pixel min-h-[44px] w-full cursor-pointer px-5 py-2 text-base font-bold whitespace-nowrap focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#2b1d12]"
              >
                {t.mainMenuBtn}
              </button>
            </div>
          </div>
        ) : (
          <div className="flex flex-col items-center">
            <h2
              id="game-modal-title"
              className="font-pixel mb-4 text-center text-3xl font-bold text-[#b84a08]"
            >
              {t.gameOverTitle}
            </h2>

            {/* Scoreboard Panel */}
            <div className="mb-5 flex w-full items-center justify-between gap-4 border-[3px] border-[#c4ad7b] bg-[#fffbeb] p-4">
              <div className="flex flex-col items-center">
                <span className="mb-1 text-xs font-bold text-[#7c5335]">{t.medalLabel}</span>
                <PixelMedalSvg medal={medal} medalLabel={t.medalLabel} />
              </div>

              <div className="flex flex-1 flex-col items-end gap-2 text-right">
                <div>
                  <div className="text-xs font-bold text-[#7c5335]">{t.scoreLabel}</div>
                  <div className="font-score tabular-nums text-3xl font-bold leading-none text-[#2b1d12]">
                    {score}
                  </div>
                </div>

                <div>
                  <div className="flex items-center justify-end gap-1.5 text-xs font-bold text-[#7c5335]">
                    {isNewBest && (
                      <span className="bg-[#dc2626] px-1.5 py-0.5 text-[10px] font-bold text-white">
                        {t.newBadge}
                      </span>
                    )}
                    <span>{t.bestLabel}</span>
                  </div>
                  <div className="font-score tabular-nums text-2xl font-bold leading-none text-[#4d7c0f]">
                    {highScore}
                  </div>
                </div>
              </div>
            </div>

            {/* Clean unboxed breakdown metadata */}
            <div className="mb-5 flex items-center justify-center gap-3 text-xs font-semibold text-[#5c3c24]">
              <span className="tabular-nums">
                {t.pipesCleared}: {pipesCleared}
              </span>
              <span aria-hidden="true">·</span>
              <span className="tabular-nums">
                {t.goldFishLabel}: {fishCollected}
              </span>
            </div>

            <div className="flex w-full flex-col gap-3">
              <button
                type="button"
                onClick={onRestart}
                className="pixel-btn-primary font-pixel min-h-[48px] w-full cursor-pointer px-5 py-2.5 text-lg font-bold whitespace-nowrap focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#e86a17]"
              >
                {t.playAgainBtn}
              </button>
              <button
                type="button"
                onClick={onReturnTitle}
                className="pixel-btn-ghost font-pixel min-h-[44px] w-full cursor-pointer px-5 py-2 text-base font-bold whitespace-nowrap focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#2b1d12]"
              >
                {t.mainMenuBtn}
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
