class_name I18n
extends RefCounted
## Localization for Flappy Cat (7 languages: EN, VI, JA, ZH-TW, ZH-CN, KO, TH).

const LANG_STORAGE_KEY := "bamboo_cat_lang_v1"

const SUPPORTED_LANGS := ["en", "vi", "ja", "zh_TW", "zh_CN", "ko", "th"]

const NATIVE_NAMES := {
	"en": "English",
	"vi": "Tiếng Việt",
	"ja": "日本語",
	"zh_TW": "繁體中文",
	"zh_CN": "简体中文",
	"ko": "한국어",
	"th": "ไทย",
}

const SHORT_CODES := {
	"en": "EN",
	"vi": "VI",
	"ja": "日本語",
	"zh_TW": "繁體",
	"zh_CN": "简体",
	"ko": "한국어",
	"th": "ไทย",
}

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
		"controlsHint": "Tap / Space: Jump · P: Pause · M: Sound",
		"readyPrompt": "PRESS SPACE OR TAP TO JUMP!",
		"reviveReadyPrompt": "TAP TO KEEP YOUR STREAK!",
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
		"chooseLanguageTitle": "LANGUAGE",
		"closeBtn": "CLOSE",
		"continuePrompt": "Keep your streak? (1x per run)",
		"continueAdBtn": "▶ CONTINUE (WATCH AD)",
		"privacyPolicyBtn": "Privacy",
		"adOptionsBtn": "Ad Choices",
		"adLoading": "Ad is loading, please try again...",
		"adNotReady": "Ad not available right now.",
		"adSimulated": "Simulated Rewarded Ad...\nReviving your cat!",
		"adPrivacyMobileOnly": "Ad privacy options are only available on mobile.",
		"adPrivacyFailed": "Could not open ad privacy options.",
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
		"controlsHint": "Chạm / Space: Nhảy · P: Tạm dừng · M: Âm thanh",
		"readyPrompt": "NHẤN SPACE HOẶC CHẠM ĐỂ NHẢY!",
		"reviveReadyPrompt": "CHẠM ĐỂ TIẾP TỤC CHUỖI!",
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
		"chooseLanguageTitle": "NGÔN NGỮ",
		"closeBtn": "ĐÓNG",
		"continuePrompt": "Giữ nguyên chuỗi điểm? (1 lần/lượt)",
		"continueAdBtn": "▶ TIẾP TỤC (XEM QUẢNG CÁO)",
		"privacyPolicyBtn": "Chính sách",
		"adOptionsBtn": "Tùy chọn QC",
		"adLoading": "Đang tải quảng cáo, thử lại sau giây lát...",
		"adNotReady": "Hiện chưa có quảng cáo khả dụng.",
		"adSimulated": "Quảng cáo có thưởng (giả lập)...\nĐang hồi sinh chú mèo!",
		"adPrivacyMobileOnly": "Tùy chọn quảng cáo chỉ khả dụng trên điện thoại.",
		"adPrivacyFailed": "Không mở được tùy chọn quảng cáo lúc này.",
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
	"ja": {
		"docTitle": "Flappy Cat — 2Dドット絵アーケード",
		"gameTitle": "FLAPPY CAT",
		"groveTag": "竹林ピクセル",
		"bestLabel": "ベスト",
		"chooseCat": "ねこを選ぶ",
		"chooseCatAria": "ねこを選択",
		"goldFishHint": "金の魚 +2点",
		"startBtn": "ゲーム開始",
		"controlsHint": "タップ / Space: ジャンプ · P: 一時停止 · M: 音声",
		"readyPrompt": "タップまたはSPACEでジャンプ！",
		"reviveReadyPrompt": "タップしてスコア継続！",
		"pauseTitle": "一時停止",
		"currentScore": "現在のスコア",
		"resumeBtn": "再開する",
		"playAgainBtn": "もう一度遊ぶ",
		"mainMenuBtn": "メインメニュー",
		"gameOverTitle": "ゲームオーバー！",
		"medalLabel": "メダル",
		"scoreLabel": "スコア",
		"newBadge": "新記録!",
		"pipesCleared": "通過した竹",
		"goldFishLabel": "金の魚",
		"muteLabel": "ミュート",
		"unmuteLabel": "音声オン",
		"pauseLabel": "一時停止",
		"resumeLabel": "再開",
		"languageLabel": "言語",
		"chooseLanguageTitle": "言語を選択",
		"closeBtn": "閉じる",
		"continuePrompt": "記録をキープして続けますか？(1回まで)",
		"continueAdBtn": "▶ 広告を見てコンティニュー",
		"privacyPolicyBtn": "プライバシー",
		"adOptionsBtn": "広告設定",
		"adLoading": "広告を読み込み中です。少し待って再試行してください",
		"adNotReady": "現在広告を利用できません。",
		"adSimulated": "リワード広告（テスト）...\nねこを復活中！",
		"adPrivacyMobileOnly": "広告のプライバシー設定はモバイル端末でのみ利用可能です。",
		"adPrivacyFailed": "広告設定を開けませんでした。",
		"fishPopup": "+2 金の魚！",
		"milestonePopup": "%d 点！",
		"medals": {
			"bronze": "ブロンズ",
			"silver": "シルバー",
			"gold": "ゴールド",
			"platinum": "プラチナ",
		},
		"catSkins": {
			"ginger": "茶トラねこ",
			"calico": "三毛ねこ",
			"tuxedo": "ハチワレねこ",
		},
	},
	"zh_TW": {
		"docTitle": "Flappy Cat — 2D像素街機遊戲",
		"gameTitle": "FLAPPY CAT",
		"groveTag": "像素竹林",
		"bestLabel": "最高分",
		"chooseCat": "選擇你的貓咪",
		"chooseCatAria": "選擇貓咪夥伴",
		"goldFishHint": "金魚 +2分",
		"startBtn": "開始遊戲",
		"controlsHint": "點擊 / Space：跳躍 · P：暫停 · M：音效",
		"readyPrompt": "點擊螢幕或按 SPACE 跳躍！",
		"reviveReadyPrompt": "點擊繼續保持連勝！",
		"pauseTitle": "已暫停",
		"currentScore": "目前分數",
		"resumeBtn": "繼續遊戲",
		"playAgainBtn": "再玩一次",
		"mainMenuBtn": "主選單",
		"gameOverTitle": "遊戲結束！",
		"medalLabel": "獎牌",
		"scoreLabel": "分數",
		"newBadge": "新紀錄!",
		"pipesCleared": "通過竹管",
		"goldFishLabel": "金魚",
		"muteLabel": "靜音",
		"unmuteLabel": "開啟音效",
		"pauseLabel": "暫停",
		"resumeLabel": "繼續",
		"languageLabel": "語言",
		"chooseLanguageTitle": "選擇語言",
		"closeBtn": "關閉",
		"continuePrompt": "要保留目前分數繼續嗎？(每局限1次)",
		"continueAdBtn": "▶ 看廣告復活繼續",
		"privacyPolicyBtn": "隱私權",
		"adOptionsBtn": "廣告選項",
		"adLoading": "廣告載入中，請稍後再試...",
		"adNotReady": "目前沒有可用的廣告。",
		"adSimulated": "獎勵廣告模擬中...\n正在復活貓咪！",
		"adPrivacyMobileOnly": "廣告隱私選項僅在手機裝置上可用。",
		"adPrivacyFailed": "目前無法開啟廣告隱私選項。",
		"fishPopup": "+2 金魚！",
		"milestonePopup": "%d 分！",
		"medals": {
			"bronze": "銅牌",
			"silver": "銀牌",
			"gold": "金牌",
			"platinum": "白金",
		},
		"catSkins": {
			"ginger": "橘虎斑貓",
			"calico": "三花貓",
			"tuxedo": "賓士貓",
		},
	},
	"zh_CN": {
		"docTitle": "Flappy Cat — 2D像素街机游戏",
		"gameTitle": "FLAPPY CAT",
		"groveTag": "像素竹林",
		"bestLabel": "最高分",
		"chooseCat": "选择你的猫咪",
		"chooseCatAria": "选择猫咪伙伴",
		"goldFishHint": "金鱼 +2分",
		"startBtn": "开始游戏",
		"controlsHint": "点击 / Space：跳跃 · P：暂停 · M：音效",
		"readyPrompt": "点击屏幕或按 SPACE 跳跃！",
		"reviveReadyPrompt": "点击继续保持连胜！",
		"pauseTitle": "已暂停",
		"currentScore": "当前分数",
		"resumeBtn": "继续游戏",
		"playAgainBtn": "再玩一次",
		"mainMenuBtn": "主菜单",
		"gameOverTitle": "游戏结束！",
		"medalLabel": "奖牌",
		"scoreLabel": "分数",
		"newBadge": "新纪录!",
		"pipesCleared": "通过竹管",
		"goldFishLabel": "金鱼",
		"muteLabel": "静音",
		"unmuteLabel": "开启音效",
		"pauseLabel": "暂停",
		"resumeLabel": "继续",
		"languageLabel": "语言",
		"chooseLanguageTitle": "选择语言",
		"closeBtn": "关闭",
		"continuePrompt": "要保留当前分数继续吗？(每局限1次)",
		"continueAdBtn": "▶ 看广告复活继续",
		"privacyPolicyBtn": "隐私政策",
		"adOptionsBtn": "广告选项",
		"adLoading": "广告加载中，请稍后再试...",
		"adNotReady": "当前没有可用的广告。",
		"adSimulated": "激励广告模拟中...\n正在复活猫咪！",
		"adPrivacyMobileOnly": "广告隐私选项仅在移动设备上可用。",
		"adPrivacyFailed": "目前无法打开广告隐私选项。",
		"fishPopup": "+2 金鱼！",
		"milestonePopup": "%d 分！",
		"medals": {
			"bronze": "铜牌",
			"silver": "银牌",
			"gold": "金牌",
			"platinum": "白金",
		},
		"catSkins": {
			"ginger": "橘虎斑猫",
			"calico": "三花猫",
			"tuxedo": "奶牛猫",
		},
	},
	"ko": {
		"docTitle": "Flappy Cat — 2D 픽셀 아트 아케이드",
		"gameTitle": "FLAPPY CAT",
		"groveTag": "대나무 숲",
		"bestLabel": "최고",
		"chooseCat": "고양이 선택",
		"chooseCatAria": "고양이 선택",
		"goldFishHint": "황금 물고기 +2점",
		"startBtn": "게임 시작",
		"controlsHint": "터치 / Space: 점프 · P: 일시정지 · M: 소리",
		"readyPrompt": "터치 또는 SPACE를 눌러 점프!",
		"reviveReadyPrompt": "터치해서 기록 이어가기!",
		"pauseTitle": "일시정지",
		"currentScore": "현재 점수",
		"resumeBtn": "계속하기",
		"playAgainBtn": "다시 하기",
		"mainMenuBtn": "메인 메뉴",
		"gameOverTitle": "게임 오버!",
		"medalLabel": "메달",
		"scoreLabel": "점수",
		"newBadge": "신기록!",
		"pipesCleared": "통과한 대나무",
		"goldFishLabel": "황금 물고기",
		"muteLabel": "음소거",
		"unmuteLabel": "소리 켜기",
		"pauseLabel": "일시정지",
		"resumeLabel": "계속하기",
		"languageLabel": "언어",
		"chooseLanguageTitle": "언어 선택",
		"closeBtn": "닫기",
		"continuePrompt": "점수를 유지하고 이어할까요? (판당 1회)",
		"continueAdBtn": "▶ 광고 보고 이어하기",
		"privacyPolicyBtn": "개인정보",
		"adOptionsBtn": "광고 설정",
		"adLoading": "광고를 불러오는 중입니다. 잠시 후 다시 시도하세요.",
		"adNotReady": "지금은 광고를 이용할 수 없습니다.",
		"adSimulated": "보상형 광고 (테스트)...\n고양이 부활 중!",
		"adPrivacyMobileOnly": "광고 개인정보 설정은 모바일에서만 가능합니다.",
		"adPrivacyFailed": "광고 설정을 열 수 없습니다.",
		"fishPopup": "+2 황금 물고기!",
		"milestonePopup": "%d점!",
		"medals": {
			"bronze": "브론즈",
			"silver": "실버",
			"gold": "골드",
			"platinum": "플래티넘",
		},
		"catSkins": {
			"ginger": "치즈 태비",
			"calico": "삼색이",
			"tuxedo": "턱시도 냥",
		},
	},
	"th": {
		"docTitle": "Flappy Cat — เกมพิกเซลอาร์ต 2D",
		"gameTitle": "FLAPPY CAT",
		"groveTag": "ป่าไผ่พิกเซล",
		"bestLabel": "สถิติ",
		"chooseCat": "เลือกน้องแมวคู่ใจ",
		"chooseCatAria": "เลือกน้องแมว",
		"goldFishHint": "ปลาทอง +2 คะแนน",
		"startBtn": "เริ่มเกม",
		"controlsHint": "แตะ / Space: กระโดด · P: พัก · M: เสียง",
		"readyPrompt": "แตะหน้าจอหรือกด SPACE เพื่อกระโดด!",
		"reviveReadyPrompt": "แตะเพื่อเล่นต่อรักษาสถิติ!",
		"pauseTitle": "พักเกม",
		"currentScore": "คะแนนปัจจุบัน",
		"resumeBtn": "เล่นต่อ",
		"playAgainBtn": "เล่นอีกครั้ง",
		"mainMenuBtn": "เมนูหลัก",
		"gameOverTitle": "จบเกม!",
		"medalLabel": "เหรียญ",
		"scoreLabel": "คะแนน",
		"newBadge": "ใหม่!",
		"pipesCleared": "ผ่านปล้องไผ่",
		"goldFishLabel": "ปลาทอง",
		"muteLabel": "ปิดเสียง",
		"unmuteLabel": "เปิดเสียง",
		"pauseLabel": "พักเกม",
		"resumeLabel": "เล่นต่อ",
		"languageLabel": "ภาษา",
		"chooseLanguageTitle": "เลือกภาษา",
		"closeBtn": "ปิด",
		"continuePrompt": "เก็บคะแนนเดิมไว้เล่นต่อไหม? (1 ครั้ง/รอบ)",
		"continueAdBtn": "▶ ดูโฆษณาเพื่อเล่นต่อ",
		"privacyPolicyBtn": "ความเป็นส่วนตัว",
		"adOptionsBtn": "ตั้งค่าโฆษณา",
		"adLoading": "กำลังโหลดโฆษณา กรุณาลองใหม่อีกครั้ง...",
		"adNotReady": "ยังไม่มีโฆษณาพร้อมใช้งานในขณะนี้",
		"adSimulated": "กำลังจำลองโฆษณารับรางวัล...\nกำลังคืนชีพน้องแมว!",
		"adPrivacyMobileOnly": "ตั้งค่าโฆษณาใช้ได้บนมือถือเท่านั้น",
		"adPrivacyFailed": "ไม่สามารถเปิดหน้าตั้งค่าโฆษณาได้",
		"fishPopup": "+2 ปลาทอง!",
		"milestonePopup": "%d คะแนน!",
		"medals": {
			"bronze": "ทองแดง",
			"silver": "เงิน",
			"gold": "ทอง",
			"platinum": "แพลทินัม",
		},
		"catSkins": {
			"ginger": "แมวส้มลายสลิด",
			"calico": "แมวสามสี",
			"tuxedo": "แมวทักซิโด้",
		},
	},
}


static func detect_system_language() -> String:
	var loc := OS.get_locale().replace("-", "_")
	if loc.begins_with("vi"):
		return "vi"
	if loc.begins_with("ja"):
		return "ja"
	if loc.begins_with("ko"):
		return "ko"
	if loc.begins_with("th"):
		return "th"
	if loc.begins_with("zh"):
		if loc.find("TW") != -1 or loc.find("HK") != -1 or loc.find("MO") != -1 or loc.find("Hant") != -1:
			return "zh_TW"
		return "zh_CN"
	return "en"


static func load_saved_language() -> String:
	var saved: Variant = Storage.get_value(LANG_STORAGE_KEY, "")
	if typeof(saved) == TYPE_STRING and SUPPORTED_LANGS.has(saved):
		return saved
	return detect_system_language()


static func save_language(lang: String) -> void:
	if SUPPORTED_LANGS.has(lang):
		Storage.set_value(LANG_STORAGE_KEY, lang)


static func t(lang: String, key: String) -> String:
	var dict: Dictionary = TRANSLATIONS.get(lang, TRANSLATIONS["en"])
	return String(dict.get(key, TRANSLATIONS["en"].get(key, key)))


static func milestone_popup(lang: String, score: int) -> String:
	return t(lang, "milestonePopup") % score


static func medal(lang: String, id: String) -> String:
	var dict: Dictionary = TRANSLATIONS.get(lang, TRANSLATIONS["en"])
	var medals: Dictionary = dict.get("medals", TRANSLATIONS["en"]["medals"])
	return String(medals.get(id, id))


static func cat_skin(lang: String, id: String) -> String:
	var dict: Dictionary = TRANSLATIONS.get(lang, TRANSLATIONS["en"])
	var skins: Dictionary = dict.get("catSkins", TRANSLATIONS["en"]["catSkins"])
	return String(skins.get(id, id))


static func native_name(lang: String) -> String:
	return String(NATIVE_NAMES.get(lang, lang))


static func short_code(lang: String) -> String:
	return String(SHORT_CODES.get(lang, lang.to_upper()))
