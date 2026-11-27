import { CatSkinId } from './types';

export type Language = 'en' | 'vi';

export const LANG_STORAGE_KEY = 'bamboo_cat_lang_v1';

export function loadSavedLanguage(): Language {
  try {
    const saved = localStorage.getItem(LANG_STORAGE_KEY);
    if (saved === 'vi' || saved === 'en') {
      return saved;
    }
  } catch {
    // Ignore storage errors
  }
  return 'en';
}

export function saveLanguage(lang: Language): void {
  try {
    localStorage.setItem(LANG_STORAGE_KEY, lang);
  } catch {
    // Ignore storage errors
  }
}

export interface Translations {
  docTitle: string;
  gameTitle: string;
  groveTag: string;
  bestLabel: string;
  chooseCat: string;
  chooseCatAria: string;
  goldFishHint: string;
  startBtn: string;
  controlsHint: string;
  readyPrompt: string;
  pauseTitle: string;
  currentScore: string;
  resumeBtn: string;
  playAgainBtn: string;
  mainMenuBtn: string;
  gameOverTitle: string;
  medalLabel: string;
  scoreLabel: string;
  newBadge: string;
  pipesCleared: string;
  goldFishLabel: string;
  muteLabel: string;
  unmuteLabel: string;
  pauseLabel: string;
  resumeLabel: string;
  languageLabel: string;
  fishPopup: string;
  milestonePopup: (score: number) => string;
  medals: {
    bronze: string;
    silver: string;
    gold: string;
    platinum: string;
  };
  catSkins: Record<CatSkinId, string>;
}

export const TRANSLATIONS: Record<Language, Translations> = {
  en: {
    docTitle: 'Bamboo Hop Cat — 2D Pixel Art Arcade',
    gameTitle: 'BAMBOO HOP CAT',
    groveTag: 'Bamboo Grove',
    bestLabel: 'Best',
    chooseCat: 'Choose your cat',
    chooseCatAria: 'Choose cat companion',
    goldFishHint: 'Gold Fish +2 pts',
    startBtn: 'START GAME',
    controlsHint: 'Space / Click: Jump · P / Esc: Pause · M: Sound',
    readyPrompt: 'PRESS SPACE OR TAP TO JUMP!',
    pauseTitle: 'PAUSED',
    currentScore: 'Current score',
    resumeBtn: 'RESUME',
    playAgainBtn: 'PLAY AGAIN',
    mainMenuBtn: 'MAIN MENU',
    gameOverTitle: 'GAME OVER!',
    medalLabel: 'Medal',
    scoreLabel: 'Score',
    newBadge: 'NEW!',
    pipesCleared: 'Pipes cleared',
    goldFishLabel: 'Gold fish',
    muteLabel: 'Mute sound',
    unmuteLabel: 'Unmute sound',
    pauseLabel: 'Pause',
    resumeLabel: 'Resume',
    languageLabel: 'Language',
    fishPopup: '+2 GOLD FISH!',
    milestonePopup: (score: number) => `${score} PTS!`,
    medals: {
      bronze: 'Bronze',
      silver: 'Silver',
      gold: 'Gold',
      platinum: 'Platinum',
    },
    catSkins: {
      ginger: 'Ginger Tabby',
      calico: 'Calico Cat',
      tuxedo: 'Tuxedo Cat',
    },
  },
  vi: {
    docTitle: 'Mèo Nhảy Ống Tre — Game Pixel Art 2D',
    gameTitle: 'MÈO NHẢY ỐNG TRE',
    groveTag: 'Rừng Trúc Pixel',
    bestLabel: 'Kỷ lục',
    chooseCat: 'Chọn chú mèo đồng hành',
    chooseCatAria: 'Chọn giống mèo',
    goldFishHint: 'Cá Vàng +2 điểm',
    startBtn: 'BẮT ĐẦU CHƠI',
    controlsHint: 'Space / Click: Nhảy · P / Esc: Tạm dừng · M: Âm thanh',
    readyPrompt: 'NHẤN SPACE HOẶC CHẠM ĐỂ NHẢY!',
    pauseTitle: 'TẠM DỪNG',
    currentScore: 'Điểm hiện tại',
    resumeBtn: 'TIẾP TỤC',
    playAgainBtn: 'CHƠI LẠI',
    mainMenuBtn: 'MÀN HÌNH CHÍNH',
    gameOverTitle: 'THUA RỒI!',
    medalLabel: 'Huy chương',
    scoreLabel: 'Điểm',
    newBadge: 'MỚI!',
    pipesCleared: 'Ống tre vượt qua',
    goldFishLabel: 'Cá vàng',
    muteLabel: 'Tắt âm thanh',
    unmuteLabel: 'Bật âm thanh',
    pauseLabel: 'Tạm dừng',
    resumeLabel: 'Tiếp tục',
    languageLabel: 'Ngôn ngữ',
    fishPopup: '+2 CÁ VÀNG!',
    milestonePopup: (score: number) => `${score} ĐIỂM!`,
    medals: {
      bronze: 'Đồng',
      silver: 'Bạc',
      gold: 'Vàng',
      platinum: 'Bạch Kim',
    },
    catSkins: {
      ginger: 'Mèo Mướp Vàng',
      calico: 'Mèo Tam Thể',
      tuxedo: 'Mèo Mực',
    },
  },
};
