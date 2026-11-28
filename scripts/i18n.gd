class_name I18n
extends RefCounted
## Port of src/game/i18n.ts

const LANG_STORAGE_KEY := "bamboo_cat_lang_v1"

const TRANSLATIONS := {
	"en": {
		"docTitle": "Flappy Cat — 2D Pixel Art Arcade",
		"gameTitle": "FLAPPY CAT",
		"groveTag": "Bamboo Grove",
		"bestLabel": "Best",
		"chooseCat": "Choose your cat",
		"chooseCatAria": "Choose cat companion",
		"goldFishHint": "Gold Fish +2 pts",
		"startBtn": "START GAME",
		"controlsHint": "Space / Click: Jump · P / Esc: Pause · M: Sound",
		"readyPrompt": "PRESS SPACE OR TAP TO JUMP!",
		"pauseTitle": "PAUSED",
		"currentScore": "Current score",
		"resumeBtn": "RESUME",
		"playAgainBtn": "PLAY AGAIN",
		"mainMenuBtn": "MAIN MENU",
		"gameOverTitle": "GAME OVER!",
		"medalLabel": "Medal",
		"scoreLabel": "Score",
		"newBadge": "NEW!",
		"pipesCleared": "Pipes cleared",
		"goldFishLabel": "Gold fish",
		"muteLabel": "Mute sound",
		"unmuteLabel": "Unmute sound",
		"pauseLabel": "Pause",
		"resumeLabel": "Resume",
		"languageLabel": "Language",
		"fishPopup": "+2 GOLD FISH!",
		"milestonePopup": "%d PTS!",
		"medals": {
			"bronze": "Bronze",
			"silver": "Silver",
			"gold": "Gold",
			"platinum": "Platinum",
		},
		"catSkins": {
			"ginger": "Ginger Tabby",
			"calico": "Calico Cat",
			"tuxedo": "Tuxedo Cat",
		},
	},
	"vi": {
		"docTitle": "Flappy Cat — Game Pixel Art 2D",
		"gameTitle": "FLAPPY CAT",
		"groveTag": "Rừng Trúc Pixel",
		"bestLabel": "Kỷ lục",
		"chooseCat": "Chọn chú mèo đồng hành",
		"chooseCatAria": "Chọn giống mèo",
		"goldFishHint": "Cá Vàng +2 điểm",
		"startBtn": "BẮT ĐẦU CHƠI",
		"controlsHint": "Space / Click: Nhảy · P / Esc: Tạm dừng · M: Âm thanh",
		"readyPrompt": "NHẤN SPACE HOẶC CHẠM ĐỂ NHẢY!",
		"pauseTitle": "TẠM DỪNG",
		"currentScore": "Điểm hiện tại",
		"resumeBtn": "TIẾP TỤC",
		"playAgainBtn": "CHƠI LẠI",
		"mainMenuBtn": "MÀN HÌNH CHÍNH",
		"gameOverTitle": "THUA RỒI!",
		"medalLabel": "Huy chương",
		"scoreLabel": "Điểm",
		"newBadge": "MỚI!",
		"pipesCleared": "Ống tre vượt qua",
		"goldFishLabel": "Cá vàng",
		"muteLabel": "Tắt âm thanh",
		"unmuteLabel": "Bật âm thanh",
		"pauseLabel": "Tạm dừng",
		"resumeLabel": "Tiếp tục",
		"languageLabel": "Ngôn ngữ",
		"fishPopup": "+2 CÁ VÀNG!",
		"milestonePopup": "%d ĐIỂM!",
		"medals": {
			"bronze": "Đồng",
			"silver": "Bạc",
			"gold": "Vàng",
			"platinum": "Bạch Kim",
		},
		"catSkins": {
			"ginger": "Mèo Mướp Vàng",
			"calico": "Mèo Tam Thể",
			"tuxedo": "Mèo Mực",
		},
	},
}


static func load_saved_language() -> String:
	var saved: Variant = Storage.get_value(LANG_STORAGE_KEY, "en")
	if saved == "vi" or saved == "en":
		return saved
	return "en"


static func save_language(lang: String) -> void:
	Storage.set_value(LANG_STORAGE_KEY, lang)


static func t(lang: String, key: String) -> String:
	return TRANSLATIONS[lang][key]


static func milestone_popup(lang: String, score: int) -> String:
	return TRANSLATIONS[lang]["milestonePopup"] % score


static func medal(lang: String, id: String) -> String:
	return TRANSLATIONS[lang]["medals"][id]


static func cat_skin(lang: String, id: String) -> String:
	return TRANSLATIONS[lang]["catSkins"][id]
