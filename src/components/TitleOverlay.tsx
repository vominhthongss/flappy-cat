import { Language, TRANSLATIONS } from '../game/i18n';
import { CAT_SKINS, CatSkinId } from '../game/types';
import { PixelCatPreview } from './PixelCatPreview';

interface TitleOverlayProps {
  language: Language;
  selectedSkin: CatSkinId;
  highScore: number;
  onChangeLanguage: (lang: Language) => void;
  onSelectSkin: (skin: CatSkinId) => void;
  onStart: () => void;
}

export function TitleOverlay({
  language,
  selectedSkin,
  highScore,
  onChangeLanguage,
  onSelectSkin,
  onStart,
}: TitleOverlayProps) {
  const t = TRANSLATIONS[language];

  return (
    <div className="pointer-events-none absolute inset-0 z-10 flex flex-col justify-between p-4 sm:p-8">
      {/* Top quiet metadata & language toggle (pr-14 leaves room for top-right Mute button) */}
      <div className="flex items-center justify-between gap-3 pr-14">
        <div className="flex items-center gap-2 bg-[#fef6e0]/95 px-3 py-1.5 text-xs sm:text-sm font-semibold text-[#1a2e05] border-2 border-[#2b1d12]">
          <span>{t.groveTag}</span>
          {highScore > 0 && (
            <>
              <span aria-hidden="true">·</span>
              <span className="font-score tabular-nums">
                {t.bestLabel}: {highScore}
              </span>
            </>
          )}
        </div>

        {/* Interactive Language Switcher (EN / VI) */}
        <div
          className="pointer-events-auto inline-flex items-center bg-[#142607]/90 p-1 border-2 border-[#2b1d12]"
          role="group"
          aria-label={t.languageLabel}
        >
          <button
            type="button"
            onClick={() => onChangeLanguage('en')}
            aria-pressed={language === 'en'}
            className={`min-h-[32px] cursor-pointer px-2.5 py-1 text-xs font-bold transition-colors whitespace-nowrap focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-[#fef08a] ${
              language === 'en'
                ? 'bg-[#fef6e0] text-[#1a2e05]'
                : 'text-[#d9f99d] hover:text-white'
            }`}
          >
            EN
          </button>
          <button
            type="button"
            onClick={() => onChangeLanguage('vi')}
            aria-pressed={language === 'vi'}
            className={`min-h-[32px] cursor-pointer px-2.5 py-1 text-xs font-bold transition-colors whitespace-nowrap focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-[#fef08a] ${
              language === 'vi'
                ? 'bg-[#fef6e0] text-[#1a2e05]'
                : 'text-[#d9f99d] hover:text-white'
            }`}
          >
            VI
          </button>
        </div>
      </div>

      {/* Center-Right / Balanced Title Lockup leaving left side open for the bobbing pixel cat */}
      <div className="pointer-events-auto mx-auto flex w-full max-w-lg flex-col items-center text-center md:ml-auto md:mr-12 lg:mr-24">
        {/* Bespoke inline SVG bamboo scroll + arcade title lockup */}
        <div className="mb-5 flex flex-col items-center">
          <svg
            viewBox="0 0 360 88"
            className="h-auto w-[300px] sm:w-[360px] drop-shadow-[0_6px_0_rgba(20,38,7,0.55)]"
            role="img"
            aria-label={t.gameTitle}
          >
            {/* Bamboo border backing */}
            <rect x="6" y="6" width="348" height="76" fill="#142607" />
            <rect x="10" y="10" width="340" height="68" fill="#4d7c0f" />
            <rect x="14" y="14" width="332" height="60" fill="#fef6e0" />
            {/* Corner bamboo node accents */}
            <rect x="4" y="4" width="12" height="12" fill="#84cc16" stroke="#142607" strokeWidth="3" />
            <rect x="344" y="4" width="12" height="12" fill="#84cc16" stroke="#142607" strokeWidth="3" />
            <rect x="4" y="72" width="12" height="12" fill="#84cc16" stroke="#142607" strokeWidth="3" />
            <rect x="344" y="72" width="12" height="12" fill="#84cc16" stroke="#142607" strokeWidth="3" />
            {/* Tiny pixel bamboo leaf cluster on top-right */}
            <rect x="326" y="16" width="10" height="4" fill="#65a30d" />
            <rect x="332" y="21" width="8" height="4" fill="#84cc16" />
            <text
              x="180"
              y="54"
              textAnchor="middle"
              fill="#2b1d12"
              style={{
                fontFamily: "'Chakra Petch', system-ui, sans-serif",
                fontWeight: 700,
                fontSize: language === 'vi' ? '27px' : '29px',
                letterSpacing: '0.02em',
              }}
            >
              {t.gameTitle}
            </text>
          </svg>
        </div>

        {/* Cat Skin Selector */}
        <div className="pixel-panel mb-6 w-full max-w-md p-4">
          <div className="mb-3 flex items-center justify-between text-xs font-bold text-[#5c3c24]">
            <span>{t.chooseCat}</span>
            <span className="text-[#4d7c0f]">{t.goldFishHint}</span>
          </div>

          <div className="grid grid-cols-3 gap-2.5" role="radiogroup" aria-label={t.chooseCatAria}>
            {CAT_SKINS.map((skin) => {
              const active = selectedSkin === skin.id;
              return (
                <button
                  key={skin.id}
                  type="button"
                  role="radio"
                  aria-checked={active}
                  onClick={() => onSelectSkin(skin.id)}
                  className={`flex min-h-[76px] cursor-pointer flex-col items-center justify-center gap-1.5 border-[3px] px-2 py-2 transition-transform focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#e86a17] ${
                    active
                      ? 'border-[#2b1d12] bg-[#fde68a] shadow-[inset_0_-3px_0_0_#f59e0b]'
                      : 'border-[#c4ad7b] bg-[#fffbeb] hover:border-[#7c5335]'
                  }`}
                >
                  <PixelCatPreview skin={skin.id} scale={2} />
                  <span className="font-pixel text-xs font-bold leading-tight text-[#2b1d12] whitespace-nowrap">
                    {t.catSkins[skin.id]}
                  </span>
                </button>
              );
            })}
          </div>
        </div>

        {/* Primary CTA */}
        <button
          type="button"
          onClick={onStart}
          className="pixel-btn-primary font-pixel min-h-[52px] min-w-[210px] cursor-pointer px-8 py-3 text-xl font-bold tracking-wide focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-white whitespace-nowrap"
        >
          {t.startBtn}
        </button>
      </div>

      {/* Single flat control-hint line */}
      <div className="flex justify-center">
        <p className="bg-[#142607]/85 px-4 py-1.5 text-center text-xs sm:text-sm font-medium text-[#fef6e0] border-2 border-[#365314]">
          {t.controlsHint}
        </p>
      </div>
    </div>
  );
}
