import { useEffect, useRef } from 'react';
import { getCatSprite } from '../game/sprites';
import { CatSkinId } from '../game/types';

interface PixelCatPreviewProps {
  skin: CatSkinId;
  scale?: number;
  className?: string;
}

export function PixelCatPreview({ skin, scale = 2, className = '' }: PixelCatPreviewProps) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const sprite = getCatSprite(skin, 'glide');
    canvas.width = sprite.width;
    canvas.height = sprite.height;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    ctx.imageSmoothingEnabled = false;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    ctx.drawImage(sprite, 0, 0);
  }, [skin]);

  return (
    <canvas
      ref={canvasRef}
      style={{
        width: `${22 * scale}px`,
        height: `${16 * scale}px`,
      }}
      className={`pixel-canvas block shrink-0 ${className}`}
      aria-hidden="true"
    />
  );
}
