/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import { useCallback, useEffect, useRef, useState } from 'react';
import { GameModal } from './components/GameModal';
import { HudOverlay } from './components/HudOverlay';
import { TitleOverlay } from './components/TitleOverlay';
import { soundFX } from './game/audio';
import { BambooCatEngine } from './game/engine';
import { Language, loadSavedLanguage, saveLanguage, TRANSLATIONS } from './game/i18n';
import { CatSkinId, GameSnapshot } from './game/types';

export default function App() {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const engineRef = useRef<BambooCatEngine | null>(null);

  const [snapshot, setSnapshot] = useState<GameSnapshot>({
    gameState: 'TITLE_MENU',
    score: 0,
    highScore: 0,
    fishCollected: 0,
    pipesCleared: 0,
    isNewBest: false,
  });

  const [language, setLanguage] = useState<Language>(() => loadSavedLanguage());
  const [catSkin, setCatSkin] = useState<CatSkinId>('ginger');
  const [muted, setMuted] = useState<boolean>(() => soundFX.isMuted());

  useEffect(() => {
    document.documentElement.lang = language;
    document.title = TRANSLATIONS[language].docTitle;
    engineRef.current?.setLanguage(language);
  }, [language]);

  useEffect(() => {
    const canvas = canvasRef.current;
    const container = containerRef.current;
    if (!canvas || !container) return;

    const engine = new BambooCatEngine(canvas, (nextSnap) => {
      setSnapshot(nextSnap);
    });
    engineRef.current = engine;
    engine.setLanguage(loadSavedLanguage());
    setCatSkin(engine.getCatSkin());
    engine.startLoop();

    const resizeObserver = new ResizeObserver((entries) => {
      for (const entry of entries) {
        const { width, height } = entry.contentRect;
        engine.resize(width, height);
      }
    });
    resizeObserver.observe(container);

    const handleVisibility = () => {
      if (document.hidden) {
        engine.pauseIfPlaying();
      }
    };

    const handleWindowBlur = () => {
      engine.pauseIfPlaying();
    };

    document.addEventListener('visibilitychange', handleVisibility);
    window.addEventListener('blur', handleWindowBlur);

    return () => {
      document.removeEventListener('visibilitychange', handleVisibility);
      window.removeEventListener('blur', handleWindowBlur);
      resizeObserver.disconnect();
      engine.destroy();
      engineRef.current = null;
    };
  }, []);

  const handleChangeLanguage = useCallback((nextLang: Language) => {
    soundFX.playClick();
    setLanguage(nextLang);
    saveLanguage(nextLang);
    engineRef.current?.setLanguage(nextLang);
  }, []);

  const handleToggleMute = useCallback(() => {
    const nextMuted = soundFX.toggleMute();
    setMuted(nextMuted);
  }, []);

  const handleSelectSkin = useCallback((skin: CatSkinId) => {
    soundFX.playClick();
    setCatSkin(skin);
    engineRef.current?.setCatSkin(skin);
  }, []);

  const handleStart = useCallback(() => {
    engineRef.current?.startNewGame();
  }, []);

  const handleTogglePause = useCallback(() => {
    engineRef.current?.togglePause();
  }, []);

  const handleReturnTitle = useCallback(() => {
    engineRef.current?.returnToTitle();
  }, []);

  // Keyboard controls (edge-triggered, no repeat-spam)
  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      const engine = engineRef.current;
      if (!engine) return;

      if (e.code === 'KeyM') {
        e.preventDefault();
        handleToggleMute();
        return;
      }

      if (e.code === 'Escape' || e.code === 'KeyP') {
        if (e.repeat) return;
        const st = engine.getGameState();
        if (st === 'PLAYING' || st === 'PAUSED') {
          e.preventDefault();
          engine.togglePause();
        }
        return;
      }

      const isJumpKey =
        e.code === 'Space' || e.code === 'ArrowUp' || e.code === 'KeyW';
      const isConfirmKey = e.code === 'Enter';

      if (!isJumpKey && !isConfirmKey) return;

      // Let focused buttons handle Enter/Space natively if inside a button
      const activeTag = document.activeElement?.tagName;
      if (activeTag === 'BUTTON' && isConfirmKey) {
        return;
      }

      if (isJumpKey) {
        e.preventDefault();
      }

      if (e.repeat) return;

      const st = engine.getGameState();
      if (st === 'TITLE_MENU') {
        if (e.code === 'Space' || e.code === 'Enter') {
          e.preventDefault();
          engine.startNewGame();
        }
      } else if (st === 'READY' || st === 'PLAYING') {
        if (isJumpKey) {
          engine.triggerJumpInput();
        }
      } else if (st === 'GAME_OVER') {
        if ((e.code === 'Space' || e.code === 'Enter') && engine.canRestartFromGameOver()) {
          e.preventDefault();
          engine.startNewGame();
        }
      }
    };

    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [handleToggleMute]);

  const handleCanvasPointerDown = useCallback(
    (e: React.PointerEvent<HTMLCanvasElement>) => {
      if (e.button !== 0 && e.pointerType === 'mouse') return;
      const engine = engineRef.current;
      if (!engine) return;
      const st = engine.getGameState();
      if (st === 'READY' || st === 'PLAYING') {
        engine.triggerJumpInput();
      }
    },
    []
  );

  return (
    <main
      ref={containerRef}
      className="relative h-screen w-screen overflow-hidden bg-[#122117]"
    >
      {/* Isolated full-viewport pixel art canvas */}
      <canvas
        ref={canvasRef}
        onPointerDown={handleCanvasPointerDown}
        className="pixel-canvas block h-full w-full cursor-pointer touch-none"
      />

      {/* Perimeter HUD */}
      <HudOverlay
        language={language}
        gameState={snapshot.gameState}
        score={snapshot.score}
        highScore={snapshot.highScore}
        muted={muted}
        onToggleMute={handleToggleMute}
        onTogglePause={handleTogglePause}
      />

      {/* Title Screen */}
      {snapshot.gameState === 'TITLE_MENU' && (
        <TitleOverlay
          language={language}
          selectedSkin={catSkin}
          highScore={snapshot.highScore}
          onChangeLanguage={handleChangeLanguage}
          onSelectSkin={handleSelectSkin}
          onStart={handleStart}
        />
      )}

      {/* Pause & Game Over Modals */}
      <GameModal
        language={language}
        gameState={snapshot.gameState}
        score={snapshot.score}
        highScore={snapshot.highScore}
        pipesCleared={snapshot.pipesCleared}
        fishCollected={snapshot.fishCollected}
        isNewBest={snapshot.isNewBest}
        catSkin={catSkin}
        onResume={handleTogglePause}
        onRestart={handleStart}
        onReturnTitle={handleReturnTitle}
      />
    </main>
  );
}
