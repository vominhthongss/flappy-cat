import { Pause, Play, Volume2, VolumeX } from 'lucide-react';
import { Language, TRANSLATIONS } from '../game/i18n';
import { GameState } from '../game/types';

interface HudOverlayProps {
  language: Language;
  gameState: GameState;
  score: number;
  highScore: number;
  muted: boolean;
  onToggleMute: () => void;
  onTogglePause: () => void;
}

export function HudOverlay({
  language,
  gameState,
  score,
  highScore,
  muted,
  onToggleMute,
  onTogglePause,
}: HudOverlayProps) {
  const t = TRANSLATIONS[language];
  const showScore = gameState === 'PLAYING' || gameState === 'READY' || gameState === 'PAUSED';
  const showPauseBtn = gameState === 'PLAYING' || gameState === 'PAUSED';

  return (
    <div className="pointer-events-none absolute inset-0 z-20 flex flex-col justify-between p-4 sm:p-6">
      {/* Top Perimeter HUD */}
      <div className="flex items-start justify-between">
        {/* Top-left: quiet high score readout during play */}
        <div className="min-w-[96px]">
          {gameState !== 'TITLE_MENU' && (
            <div className="inline-flex items-center gap-2 bg-[#142607]/85 px-3 py-1.5 text-xs sm:text-sm font-semibold text-[#fef6e0] border-2 border-[#365314]">
              <span className="text-[#bef264]">{t.bestLabel}</span>
              <span className="font-score tabular-nums font-bold">{highScore}</span>
            </div>
          )}
        </div>

        {/* Top-center: crisp tabular-nums score */}
        {showScore && (
          <div className="flex flex-col items-center">
            <div
              className="font-score pixel-text-shadow tabular-nums text-5xl sm:text-6xl font-extrabold leading-none text-[#fffbeb]"
              aria-live="polite"
            >
              {score}
            </div>
          </div>
        )}

        {/* Top-right: mute & pause buttons (>=44px touch targets) */}
        <div className="pointer-events-auto flex min-w-[44px] sm:min-w-[96px] items-center justify-end gap-2">
          <button
            type="button"
            onClick={onToggleMute}
            aria-label={muted ? t.unmuteLabel : t.muteLabel}
            title={`${muted ? t.unmuteLabel : t.muteLabel} (M)`}
            className="pixel-btn-ghost flex h-11 w-11 cursor-pointer items-center justify-center focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#e86a17]"
          >
            {muted ? <VolumeX className="h-5 w-5" /> : <Volume2 className="h-5 w-5" />}
          </button>

          {showPauseBtn && (
            <button
              type="button"
              onClick={onTogglePause}
              aria-label={gameState === 'PAUSED' ? t.resumeLabel : t.pauseLabel}
              title={`${gameState === 'PAUSED' ? t.resumeLabel : t.pauseLabel} (P)`}
              className="pixel-btn-ghost flex h-11 w-11 cursor-pointer items-center justify-center focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#e86a17]"
            >
              {gameState === 'PAUSED' ? (
                <Play className="h-5 w-5 fill-current" />
              ) : (
                <Pause className="h-5 w-5 fill-current" />
              )}
            </button>
          )}
        </div>
      </div>

      {/* Ready prompt floating cleanly without blocking playfield */}
      {gameState === 'READY' && (
        <div className="mb-16 flex flex-col items-center gap-2 text-center">
          <div className="bg-[#142607]/85 px-5 py-2.5 border-2 border-[#84cc16] shadow-[0_4px_0_rgba(20,38,7,0.5)]">
            <p className="font-pixel text-base sm:text-xl font-bold text-[#fef08a] tracking-wide">
              {t.readyPrompt}
            </p>
          </div>
        </div>
      )}

      <div />
    </div>
  );
}
