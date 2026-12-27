import Foundation
import FreeIDCore

/// The 11 languages matching our App Store & Google Play localizations.
enum BrandLang {
    case zh, zhTW, en, ja, ko, fr, de, it, es, nl, pt
    static var current: BrandLang {
        for id in Locale.preferredLanguages {
            let l = id.lowercased()
            if l.hasPrefix("zh") {
                return (l.contains("hant") || l.contains("-tw") || l.contains("-hk") || l.contains("-mo")) ? .zhTW : .zh
            }
            if l.hasPrefix("ja") { return .ja }
            if l.hasPrefix("ko") { return .ko }
            if l.hasPrefix("fr") { return .fr }
            if l.hasPrefix("de") { return .de }
            if l.hasPrefix("it") { return .it }
            if l.hasPrefix("es") { return .es }
            if l.hasPrefix("nl") { return .nl }
            if l.hasPrefix("pt") { return .pt }
            if l.hasPrefix("en") { return .en }
        }
        return .en
    }
}

/// Localized string across all 11 supported languages (`es`, `nl`, `pt` optional with English fallback).
struct Loc8 {
    let zh, zhTW, en, ja, ko, fr, de, it: String
    let es, nl, pt: String?

    init(
        zh: String, zhTW: String, en: String, ja: String,
        ko: String, fr: String, de: String, it: String,
        es: String? = nil, nl: String? = nil, pt: String? = nil
    ) {
        self.zh = zh; self.zhTW = zhTW; self.en = en; self.ja = ja
        self.ko = ko; self.fr = fr; self.de = de; self.it = it
        self.es = es; self.nl = nl; self.pt = pt
    }

    var t: String {
        switch BrandLang.current {
        case .zh: return zh; case .zhTW: return zhTW; case .en: return en; case .ja: return ja
        case .ko: return ko; case .fr: return fr; case .de: return de; case .it: return it
        case .es: return es ?? en; case .nl: return nl ?? en; case .pt: return pt ?? en
        }
    }
}

/// All app UI strings, in 8 languages. Views reference `S.xxx.t`.
enum S {
    // Coaching (camera screen)
    static let coachReady = Loc8(zh: "很好，随时可以拍", zhTW: "很好，隨時可以拍", en: "Looks great — tap to shoot",
        ja: "いいですね、いつでも撮影できます", ko: "좋아요 — 눌러서 촬영하세요",
        fr: "Parfait — appuyez pour photographier", de: "Sieht gut aus — zum Auslösen tippen",
        it: "Perfetto — tocca per scattare")
    static let coachFindFace = Loc8(zh: "把脸放进框里", zhTW: "把臉放進框裡", en: "Put your face in the outline",
        ja: "顔を枠の中に入れてください", ko: "얼굴을 윤곽선 안에 맞춰 주세요",
        fr: "Placez votre visage dans le cadre", de: "Gesicht in die Kontur bringen",
        it: "Metti il viso nella sagoma")
    static let coachOnePerson = Loc8(zh: "画面里只留一个人", zhTW: "畫面裡只留一個人", en: "Keep just one person in frame",
        ja: "フレーム内は一人だけにしてください", ko: "화면에 한 사람만 두세요",
        fr: "Une seule personne dans le cadre", de: "Nur eine Person im Bild",
        it: "Una sola persona nell'inquadratura")
    static let coachStraighten = Loc8(zh: "坐正一点，看向镜头", zhTW: "坐正一點，看向鏡頭", en: "Sit straight, look at the camera",
        ja: "まっすぐ座ってカメラを見てください", ko: "똑바로 앉아 카메라를 보세요",
        fr: "Tenez-vous droit, regardez l'objectif", de: "Gerade sitzen, in die Kamera schauen",
        it: "Stai dritto, guarda l'obiettivo")
    static let coachCloser = Loc8(zh: "靠近一点", zhTW: "靠近一點", en: "Move a little closer",
        ja: "少し近づいてください", ko: "조금 더 가까이", fr: "Rapprochez-vous un peu",
        de: "Etwas näher kommen", it: "Avvicinati un po'")
    static let coachBack = Loc8(zh: "往后退一点", zhTW: "往後退一點", en: "Move back a little",
        ja: "少し下がってください", ko: "조금 뒤로", fr: "Reculez un peu",
        de: "Etwas zurücktreten", it: "Allontanati un po'")

    static let includeShoulders = Loc8(
        zh: "头和肩膀一起放进框", zhTW: "頭和肩膀一起放進框",
        en: "Fit your head AND shoulders in", ja: "頭と肩を枠に収めて",
        ko: "머리와 어깨를 함께 맞추세요", fr: "Cadrez la tête et les épaules",
        de: "Kopf und Schultern einpassen", it: "Inquadra testa e spalle")
    static let backCameraHint = Loc8(zh: "后置相机 · 语音引导与对准自动拍照已开启", zhTW: "後置相機 · 語音引導與對準自動拍照已開啟",
        en: "Back camera — voice coach & auto-shutter active", ja: "背面カメラ · 音声ガイドと自動シャッター有効",
        ko: "후면 카메라 · 음성 안내 및 자동 촬영 켜짐", fr: "Caméra arrière — guidage vocal et déclenchement auto",
        de: "Rückkamera — Sprachführung & Auto-Auslöser aktiv", it: "Fotocamera posteriore — guida vocale e scatto auto")
    static let switchCamera = Loc8(zh: "切换摄像头", zhTW: "切換鏡頭", en: "Switch camera",
        ja: "カメラを切り替え", ko: "카메라 전환", fr: "Changer de caméra",
        de: "Kamera wechseln", it: "Cambia fotocamera")
    static let captureFailedTitle = Loc8(zh: "拍摄失败", zhTW: "拍攝失敗", en: "Capture failed",
        ja: "撮影に失敗しました", ko: "촬영 실패", fr: "Échec de la capture",
        de: "Aufnahme fehlgeschlagen", it: "Acquisizione non riuscita")
    static let captureError = Loc8(zh: "没拍清楚，让脸保持在框里再试一次", zhTW: "沒拍清楚，讓臉保持在框裡再試一次",
        en: "Didn't catch that — keep your face in the frame and tap again.",
        ja: "うまく撮れませんでした。顔を枠内に保ってもう一度。",
        ko: "잘 찍히지 않았어요. 얼굴을 화면 안에 두고 다시 눌러 주세요.",
        fr: "Photo manquée — gardez le visage dans le cadre et réessayez.",
        de: "Nicht erfasst — Gesicht im Rahmen halten und erneut tippen.",
        it: "Scatto non riuscito — tieni il viso nel riquadro e riprova.")
    static let ok = Loc8(zh: "好", zhTW: "好", en: "OK", ja: "OK", ko: "확인", fr: "OK", de: "OK", it: "OK")

    // Result screen & adjustments
    static let readyToUse = Loc8(zh: "已按规格生成，可直接使用", zhTW: "已按規格生成，可直接使用",
        en: "Ready to use — sized to spec", ja: "規格どおりに生成、そのまま使えます",
        ko: "규격에 맞게 생성됨 — 바로 사용 가능", fr: "Prêt à l'emploi — aux dimensions requises",
        de: "Fertig — auf Spec-Maß gebracht", it: "Pronta — alle dimensioni richieste")
    static let backgroundLabel = Loc8(zh: "背景颜色", zhTW: "背景顏色", en: "Background",
        ja: "背景色", ko: "배경색", fr: "Arrière-plan", de: "Hintergrund", it: "Sfondo")
    static let brightnessLabel = Loc8(zh: "亮度微调", zhTW: "亮度微調", en: "Brightness",
        ja: "明るさ調整", ko: "밝기 조절", fr: "Luminosité", de: "Helligkeit", it: "Luminosità")
    static let smoothingLabel = Loc8(zh: "自然肤质", zhTW: "自然膚質", en: "Natural skin",
        ja: "自然な肌補正", ko: "자연스러운 피부", fr: "Grain de peau naturel", de: "Natürliche Haut", it: "Pelle naturale")
    static let resetAdjustments = Loc8(zh: "重置微调", zhTW: "重置微調", en: "Reset",
        ja: "リセット", ko: "초기화", fr: "Réinitialiser", de: "Zurücksetzen", it: "Reimposta")
    static let switchSpec = Loc8(zh: "换规格重导出", zhTW: "換規格重匯出", en: "Change spec",
        ja: "別のサイズで出力", ko: "다른 규격으로 변경", fr: "Changer de format", de: "Format wechseln", it: "Cambia formato")
    /// %@ = localized color name.
    static let requiredBgNote = Loc8(zh: "已按该证件要求使用 %@ 背景", zhTW: "已按該證件要求使用 %@ 背景",
        en: "Set to the required %@ background", ja: "この証明書に必要な %@ の背景に設定しました",
        ko: "이 문서에 필요한 %@ 배경으로 설정됨", fr: "Arrière-plan %@ requis appliqué",
        de: "Auf den erforderlichen %@ Hintergrund gesetzt", it: "Impostato sullo sfondo %@ richiesto")
    /// %@ = localized color name.
    static let strictBgWarning = Loc8(zh: "该国要求原图，未替换背景，请用 %@ 纯色背景拍摄",
        zhTW: "該國要求原圖，未替換背景，請用 %@ 純色背景拍攝",
        en: "This country requires an unedited photo — shoot against a real %@ backdrop.",
        ja: "この国は無加工写真が必要です。実際の %@ の背景で撮影してください。",
        ko: "이 국가는 미편집 사진이 필요합니다 — 실제 %@ 배경에서 촬영하세요.",
        fr: "Ce pays exige une photo non retouchée — photographiez sur un fond %@ réel.",
        de: "Dieses Land verlangt ein unbearbeitetes Foto — vor echtem %@ Hintergrund aufnehmen.",
        it: "Questo paese richiede una foto non modificata — scatta su uno sfondo %@ reale.")
    static let retake = Loc8(zh: "重拍", zhTW: "重拍", en: "Retake", ja: "撮り直し", ko: "다시 찍기",
        fr: "Reprendre", de: "Erneut", it: "Riscatta")
    static let share = Loc8(zh: "分享", zhTW: "分享", en: "Share", ja: "共有", ko: "공유",
        fr: "Partager", de: "Teilen", it: "Condividi")
    static let saveToPhotos = Loc8(zh: "保存到相册", zhTW: "儲存到相簿", en: "Save to Photos",
        ja: "写真に保存", ko: "사진에 저장", fr: "Enregistrer dans Photos",
        de: "In Fotos sichern", it: "Salva in Foto")
    static let saving = Loc8(zh: "保存中…", zhTW: "儲存中…", en: "Saving…", ja: "保存中…", ko: "저장 중…",
        fr: "Enregistrement…", de: "Sichern…", it: "Salvataggio…")
    static let saved = Loc8(zh: "已保存", zhTW: "已儲存", en: "Saved", ja: "保存しました", ko: "저장됨",
        fr: "Enregistré", de: "Gesichert", it: "Salvata")
    static let tryAgain = Loc8(zh: "再试一次", zhTW: "再試一次", en: "Try again", ja: "もう一度", ko: "다시 시도",
        fr: "Réessayer", de: "Erneut versuchen", it: "Riprova")
    static let yourPhoto = Loc8(zh: "你的证件照", zhTW: "你的證件照", en: "Your photo", ja: "あなたの写真",
        ko: "내 사진", fr: "Votre photo", de: "Dein Foto", it: "La tua foto")
    static let done = Loc8(zh: "完成", zhTW: "完成", en: "Done", ja: "完了", ko: "완료",
        fr: "Terminé", de: "Fertig", it: "Fine")

    // History originals
    static let historyTitle = Loc8(zh: "历史原片", zhTW: "歷史原片", en: "Recent photos",
        ja: "撮影履歴", ko: "최근 원본", fr: "Photos récentes", de: "Letzte Aufnahmen", it: "Foto recenti")
    static let historyNote = Loc8(
        zh: "原片仅保存在本机，点选即可按当前规格一键导出证件照。",
        zhTW: "原片僅保存在本機，點選即可按目前規格一鍵匯出證件照。",
        en: "Originals stay on this device — tap one to export it in the selected spec.",
        ja: "元画像は端末内のみに保存されます。タップすると選択中の規格で書き出します。",
        ko: "원본은 기기에만 저장됩니다 — 탭하면 현재 규격으로 바로 생성됩니다.",
        fr: "Les originaux restent sur l'appareil — touchez-en un pour l'exporter au format choisi.",
        de: "Originale bleiben auf dem Gerät — antippen, um im gewählten Format zu exportieren.",
        it: "Gli originali restano sul dispositivo — toccane uno per esportarlo nel formato scelto.")
    static let historyEmpty = Loc8(zh: "还没有历史原片，拍一张或从相册导入后会自动留存",
        zhTW: "還沒有歷史原片，拍一張或從相簿匯入後會自動留存",
        en: "No recent originals yet — shoot or import a photo and it'll appear here",
        ja: "まだ履歴がありません。撮影または読み込むとここに残ります",
        ko: "아직 최근 사진이 없어요 — 촬영하거나 불러오면 여기에 보관됩니다",
        fr: "Aucune photo récente — prenez ou importez une photo pour la retrouver ici",
        de: "Noch keine Aufnahmen — nach dem Fotografieren oder Importieren erscheinen sie hier",
        it: "Nessuna foto recente — scatta o importa una foto per ritrovarla qui")
    static let clearHistory = Loc8(zh: "清空全部", zhTW: "清空全部", en: "Clear all",
        ja: "すべて削除", ko: "모두 삭제", fr: "Tout effacer", de: "Alle löschen", it: "Cancella tutto")
    static let deleteItem = Loc8(zh: "删除", zhTW: "刪除", en: "Delete",
        ja: "削除", ko: "삭제", fr: "Supprimer", de: "Löschen", it: "Elimina")

    // Spec picker
    static let chooseDoc = Loc8(zh: "选择证件", zhTW: "選擇證件", en: "Choose document",
        ja: "証明書を選択", ko: "문서 선택", fr: "Choisir le document",
        de: "Dokument wählen", it: "Scegli documento")
    static let cancel = Loc8(zh: "取消", zhTW: "取消", en: "Cancel", ja: "キャンセル", ko: "취소",
        fr: "Annuler", de: "Abbrechen", it: "Annulla")
    static let searchSpecs = Loc8(zh: "搜索国家、证件或尺寸 (如 35x45)", zhTW: "搜尋國家、證件或尺寸 (如 35x45)",
        en: "Search country, document, or size (e.g. 35x45)", ja: "国名・証明書・サイズで検索",
        ko: "국가, 문서 또는 크기 검색 (예: 35x45)", fr: "Rechercher pays, document ou taille",
        de: "Land, Dokument oder Größe suchen", it: "Cerca paese, documento o formato")
    static let customSize = Loc8(zh: "自定义尺寸 (毫米 / 文件大小限制)", zhTW: "自訂尺寸 (公釐 / 檔案大小限制)",
        en: "Custom size (mm & file size limit)", ja: "カスタムサイズ (mm・ファイル容量上限)",
        ko: "사용자 지정 크기 (mm 및 파일 크기 제한)", fr: "Taille personnalisée (mm et poids max)",
        de: "Benutzerdefinierte Größe (mm & Dateigröße)", it: "Formato personalizzato (mm e peso max)")
    static let widthMM = Loc8(zh: "宽 (mm)", zhTW: "寬 (mm)", en: "Width (mm)", ja: "幅 (mm)",
        ko: "가로 (mm)", fr: "Largeur (mm)", de: "Breite (mm)", it: "Larghezza (mm)")
    static let heightMM = Loc8(zh: "高 (mm)", zhTW: "高 (mm)", en: "Height (mm)", ja: "高さ (mm)",
        ko: "세로 (mm)", fr: "Hauteur (mm)", de: "Höhe (mm)", it: "Altezza (mm)")
    static let maxKBLabel = Loc8(zh: "最大 KB (选填)", zhTW: "最大 KB (選填)", en: "Max KB (optional)",
        ja: "最大 KB (任意)", ko: "최대 KB (선택)", fr: "Ko max (optionnel)",
        de: "Max. KB (optional)", it: "KB max (opz.)")
    static let useCustomSize = Loc8(zh: "使用该尺寸", zhTW: "使用該尺寸", en: "Use custom size",
        ja: "このサイズを使う", ko: "이 크기 사용", fr: "Utiliser cette taille",
        de: "Größe verwenden", it: "Usa questo formato")

    // Import from the photo library
    static let choosePhoto = Loc8(zh: "从相册选择", zhTW: "從相簿選擇", en: "Choose photo",
        ja: "写真から選ぶ", ko: "앨범에서 선택", fr: "Choisir une photo",
        de: "Foto wählen", it: "Scegli foto")
    static let importing = Loc8(zh: "处理中…", zhTW: "處理中…", en: "Processing…", ja: "処理中…",
        ko: "처리 중…", fr: "Traitement…", de: "Verarbeiten…", it: "Elaborazione…")
    static let importNoFace = Loc8(zh: "这张照片里没找到人脸，换一张试试",
        zhTW: "這張照片裡沒找到人臉，換一張試試", en: "No face found in that photo — try another one",
        ja: "この写真では顔を検出できませんでした。別の写真をお試しください",
        ko: "이 사진에서 얼굴을 찾지 못했어요 — 다른 사진을 골라 주세요",
        fr: "Aucun visage détecté sur cette photo — essayez-en une autre",
        de: "Kein Gesicht in diesem Foto gefunden — probiere ein anderes",
        it: "Nessun volto in questa foto — provane un'altra")
    static let importManyFaces = Loc8(zh: "照片里不止一个人，换一张只有你的",
        zhTW: "照片裡不只一個人，換一張只有你的", en: "More than one person in that photo — pick one with just you",
        ja: "写真に複数の人物がいます。一人だけの写真を選んでください",
        ko: "사진에 여러 사람이 있어요 — 혼자 나온 사진을 골라 주세요",
        fr: "Plusieurs personnes sur cette photo — choisissez-en une avec vous seul",
        de: "Mehr als eine Person auf dem Foto — wähle eines nur mit dir",
        it: "Più di una persona nella foto — scegline una con te soltanto")
    static let importUnreadable = Loc8(zh: "这张照片读不出来，换一张试试",
        zhTW: "這張照片讀不出來，換一張試試", en: "Couldn't read that photo — try another one",
        ja: "この写真を読み込めませんでした。別の写真をお試しください",
        ko: "이 사진을 읽을 수 없어요 — 다른 사진을 골라 주세요",
        fr: "Impossible de lire cette photo — essayez-en une autre",
        de: "Foto konnte nicht gelesen werden — probiere ein anderes",
        it: "Impossibile leggere la foto — provane un'altra")

    // Honest verdict on an imported photo (things the export can't fix for you)
    static let checkBeforeYouSubmit = Loc8(zh: "提交前请注意", zhTW: "提交前請注意",
        en: "Check before you submit", ja: "提出前にご確認ください", ko: "제출 전 확인하세요",
        fr: "À vérifier avant l'envoi", de: "Vor dem Einreichen prüfen",
        it: "Controlla prima di inviare")
    static let issuePose = Loc8(zh: "头有点歪或侧着，要正对镜头", zhTW: "頭有點歪或側著，要正對鏡頭",
        en: "Head is turned or tilted — it should face straight ahead",
        ja: "顔が傾いています。正面を向いてください", ko: "얼굴이 기울었어요 — 정면을 봐야 해요",
        fr: "Tête tournée ou inclinée — elle doit être de face",
        de: "Kopf gedreht oder geneigt — er sollte gerade nach vorn zeigen",
        it: "Testa girata o inclinata — deve guardare dritto")
    static let issueEyes = Loc8(zh: "眼睛要睁开并看向镜头", zhTW: "眼睛要睜開並看向鏡頭",
        en: "Eyes must be open and looking at the camera",
        ja: "目を開けてカメラを見てください", ko: "눈을 뜨고 카메라를 봐야 해요",
        fr: "Les yeux doivent être ouverts et regarder l'objectif",
        de: "Augen müssen offen sein und in die Kamera blicken",
        it: "Occhi aperti e rivolti all'obiettivo")
    static let issueExpression = Loc8(zh: "表情要自然，嘴巴闭上不露齿笑", zhTW: "表情要自然，嘴巴閉上不露齒笑",
        en: "Keep a neutral expression — mouth closed, no big smile",
        ja: "口を閉じ、歯を見せず自然な表情にしてください", ko: "입을 다물고 웃지 않는 자연스러운 표정이어야 해요",
        fr: "Expression neutre, bouche fermée sans grand sourire",
        de: "Neutraler Ausdruck, Mund geschlossen ohne breites Lächeln",
        it: "Espressione neutra, bocca chiusa senza sorriso")
    static let issueGlasses = Loc8(zh: "眼镜不符合要求（有镜片反光或该摘下眼镜）",
        zhTW: "眼鏡不符合要求（有鏡片反光或該摘下眼鏡）", en: "Glasses are a problem here — lens glare, or not allowed",
        ja: "眼鏡に問題があります（レンズの反射、または着用不可）",
        ko: "안경이 문제예요 — 빛 반사가 있거나 착용이 불가해요",
        fr: "Problème de lunettes — reflets sur les verres, ou interdites",
        de: "Brille ist ein Problem — Spiegelung auf Gläsern oder verboten",
        it: "Problema con gli occhiali — riflessi sulle lenti o vietati")
    static let issueLighting = Loc8(zh: "整体光线太暗或太亮", zhTW: "整體光線太暗或太亮",
        en: "Overall lighting is too dark or too bright", ja: "全体が明るすぎるか暗すぎます",
        ko: "전체 조명이 너무 어둡거나 밝아요", fr: "Éclairage global trop sombre ou trop clair",
        de: "Gesamtbeleuchtung zu dunkel oder zu hell", it: "Illuminazione complessiva troppo scura o chiara")
    static let issueFaceLighting = Loc8(zh: "面部左右光线不均（避免侧光阴影）", zhTW: "臉部左右光線不均（避免側光陰影）",
        en: "Uneven shadow across face — face the light evenly",
        ja: "顔の左右で明るさに差があります。正面から光を受けてください",
        ko: "얼굴 좌우 밝기가 달라요 — 조명을 정면으로 마주 보세요",
        fr: "Ombre latérale sur le visage — placez-vous face à la lumière",
        de: "Ungleichmäßiger Schatten im Gesicht — frontal zum Licht stellen",
        it: "Ombra laterale sul viso — mettiti di fronte alla luce")
    static let issueBackground = Loc8(zh: "背景不符合要求，需要干净均匀的底色",
        zhTW: "背景不符合要求，需要乾淨均勻的底色",
        en: "Background doesn't meet the rule — it needs to be plain and even",
        ja: "背景が要件を満たしていません。無地で均一な背景が必要です",
        ko: "배경이 규정에 맞지 않아요 — 단색의 균일한 배경이 필요해요",
        fr: "Le fond ne respecte pas la règle — il doit être uni et régulier",
        de: "Hintergrund erfüllt die Regel nicht — er muss schlicht und gleichmäßig sein",
        it: "Lo sfondo non rispetta la regola — dev'essere uniforme")
    static let issueFraming = Loc8(zh: "这张照片裁不出合规构图：脸离边太近，或在画面里过大/过小",
        zhTW: "這張照片裁不出合規構圖：臉離邊太近，或在畫面裡過大/過小",
        en: "This photo can't be framed to spec — the face is too near an edge, or too large/small in frame",
        ja: "この写真は規格の構図に収まりません。顔が端に近すぎるか、大きすぎ/小さすぎます",
        ko: "이 사진은 규격 구도로 자를 수 없어요 — 얼굴이 가장자리에 너무 가깝거나 너무 크거나 작아요",
        fr: "Impossible de cadrer cette photo — le visage est trop près d'un bord, ou trop grand/petit",
        de: "Dieses Foto lässt sich nicht normgerecht zuschneiden — Gesicht zu nah am Rand oder zu groß/klein",
        it: "Questa foto non si può inquadrare a norma — volto troppo vicino al bordo o troppo grande/piccolo")

    // Print sheet
    static let printSheet = Loc8(zh: "打印排版", zhTW: "列印排版", en: "Print sheet",
        ja: "プリント用シート", ko: "인화용 시트", fr: "Planche à imprimer",
        de: "Druckbogen", it: "Foglio di stampa")
    static let printSheetNote = Loc8(
        zh: "把多张照片拼到一张相纸上，拿去冲印店或自己打印。",
        zhTW: "把多張照片拼到一張相紙上，拿去沖印店或自己列印。",
        en: "Tiles copies onto one sheet of photo paper for a print shop or your own printer.",
        ja: "1 枚の印画紙に複数枚を並べます。写真店や自宅のプリンターで印刷できます。",
        ko: "한 장의 인화지에 여러 장을 배치합니다. 사진관이나 집 프린터에서 인쇄하세요.",
        fr: "Assemble plusieurs copies sur une feuille, pour un labo photo ou votre imprimante.",
        de: "Legt mehrere Kopien auf einen Bogen — fürs Fotolabor oder den eigenen Drucker.",
        it: "Dispone più copie su un foglio, per il laboratorio o la tua stampante.")
    static let copiesFormat = Loc8(zh: "%d 张", zhTW: "%d 張", en: "%d copies", ja: "%d 枚",
        ko: "%d장", fr: "%d copies", de: "%d Kopien", it: "%d copie")
    static let sheetFailed = Loc8(zh: "排版失败，请重试", zhTW: "排版失敗，請重試",
        en: "Couldn't build the sheet — try again", ja: "シートを作成できませんでした",
        ko: "시트를 만들지 못했어요 — 다시 시도하세요",
        fr: "Impossible de créer la planche — réessayez",
        de: "Bogen konnte nicht erstellt werden — erneut versuchen",
        it: "Impossibile creare il foglio — riprova")
    static let printAirPrint = Loc8(zh: "AirPrint 直接打印", zhTW: "AirPrint 直接列印", en: "Print with AirPrint",
        ja: "AirPrint で印刷", ko: "AirPrint로 바로 인쇄", fr: "Imprimer via AirPrint",
        de: "Über AirPrint drucken", it: "Stampa con AirPrint")
    static let exportPDF = Loc8(zh: "分享 1:1 尺寸 PDF", zhTW: "分享 1:1 尺寸 PDF", en: "Share true-size PDF",
        ja: "原寸 PDF を共有", ko: "실제 크기 PDF 공유", fr: "Partager en PDF (taille réelle)",
        de: "Originalgröße als PDF teilen", it: "Condividi PDF 1:1")
    static let paperLSize = Loc8(zh: "L判", zhTW: "L判", en: "L-size", ja: "L判", ko: "L판",
        fr: "L (89×127)", de: "L-Format", it: "L (89×127)")

    // Shutter modes (manual / timer / auto-capture)
    static let shutterManual = Loc8(zh: "手动", zhTW: "手動", en: "Manual", ja: "手動", ko: "수동",
        fr: "Manuel", de: "Manuell", it: "Manuale")
    static let shutterTimer3 = Loc8(zh: "3秒", zhTW: "3秒", en: "3s", ja: "3秒", ko: "3초",
        fr: "3 s", de: "3 s", it: "3 s")
    static let shutterTimer5 = Loc8(zh: "5秒", zhTW: "5秒", en: "5s", ja: "5秒", ko: "5초",
        fr: "5 s", de: "5 s", it: "5 s")
    static let shutterAuto = Loc8(zh: "自动", zhTW: "自動", en: "Auto", ja: "自動", ko: "자동",
        fr: "Auto", de: "Auto", it: "Auto")
    static let autoCaptureHint = Loc8(zh: "自动抓拍已开启 · 对准绿框保持 1 秒自动拍",
        zhTW: "自動抓拍已開啟 · 對準綠框保持 1 秒自動拍",
        en: "Auto-capture on — hold steady in green outline",
        ja: "自動撮影オン · 緑枠に合わせて 1 秒キープ",
        ko: "자동 촬영 켜짐 · 초록 테두리에 맞추고 1초 유지",
        fr: "Capture auto — restez immobile dans le cadre vert",
        de: "Auto-Auslöser aktiv — im grünen Rahmen stillhalten",
        it: "Scatto automatico — resta fermo nella sagoma verde")

    // Spec picker enhancements (recent + px unit)
    static let recentSpecs = Loc8(zh: "最近使用", zhTW: "最近使用", en: "Recent", ja: "最近使った規格",
        ko: "최근 사용", fr: "Récents", de: "Zuletzt verwendet", it: "Recenti")
    static let unitMM = Loc8(zh: "毫米 (mm)", zhTW: "公釐 (mm)", en: "mm", ja: "mm", ko: "mm",
        fr: "mm", de: "mm", it: "mm")
    static let unitPX = Loc8(zh: "像素 (px)", zhTW: "像素 (px)", en: "px", ja: "px", ko: "px",
        fr: "px", de: "px", it: "px")
    static let widthPX = Loc8(zh: "宽 (px)", zhTW: "寬 (px)", en: "Width (px)", ja: "幅 (px)",
        ko: "가로 (px)", fr: "Largeur (px)", de: "Breite (px)", it: "Larghezza (px)")
    static let heightPX = Loc8(zh: "高 (px)", zhTW: "高 (px)", en: "Height (px)", ja: "高さ (px)",
        ko: "세로 (px)", fr: "Hauteur (px)", de: "Höhe (px)", it: "Altezza (px)")

    // Result screen: framing adjustment & compliance checklist
    static let adjustFraming = Loc8(zh: "微调构图", zhTW: "微調構圖", en: "Fine-tune framing",
        ja: "構図を微調整", ko: "구도 미세 조정", fr: "Ajuster le cadrage",
        de: "Ausschnitt feinjustieren", it: "Regola inquadratura")
    static let zoomLabel = Loc8(zh: "缩放", zhTW: "縮放", en: "Zoom", ja: "ズーム", ko: "확대/축소",
        fr: "Zoom", de: "Zoom", it: "Zoom")
    static let verticalLabel = Loc8(zh: "上下", zhTW: "上下", en: "Vertical", ja: "上下", ko: "상하",
        fr: "Vertical", de: "Vertikal", it: "Verticale")
    static let horizontalLabel = Loc8(zh: "左右", zhTW: "左右", en: "Horizontal", ja: "左右", ko: "좌우",
        fr: "Horizontal", de: "Horizontal", it: "Orizzontale")
    static let framingInSpec = Loc8(zh: "构图仍在规格范围内", zhTW: "構圖仍在規格範圍內",
        en: "Framing is within spec", ja: "規格内の構図です", ko: "규격 범위 내 구도입니다",
        fr: "Cadrage conforme à la norme", de: "Ausschnitt innerhalb der Norm", it: "Inquadratura a norma")
    static let framingOutOfSpec = Loc8(zh: "提示：当前微调略超出官方头高/居中范围",
        zhTW: "提示：目前微調略超出官方頭高/居中範圍",
        en: "Note: current framing is slightly outside official head/center bounds",
        ja: "注意：公式の頭サイズ・中央基準をやや超えています",
        ko: "안내: 공식 머리 크기/중앙 범위를 약간 벗어났습니다",
        fr: "Attention : cadrage légèrement hors limites officielles",
        de: "Hinweis: Ausschnitt leicht außerhalb der offiziellen Vorgaben",
        it: "Nota: inquadratura leggermente fuori dai limiti ufficiali")
    static let resetFraming = Loc8(zh: "恢复自动构图", zhTW: "恢復自動構圖", en: "Reset framing",
        ja: "自動構図に戻す", ko: "자동 구도로 복원", fr: "Rétablir le cadrage",
        de: "Ausschnitt zurücksetzen", it: "Ripristina inquadratura")
    static let complianceChecklistTitle = Loc8(zh: "合规自检清单", zhTW: "合規自檢清單",
        en: "Compliance checklist", ja: "規格チェック項目", ko: "규격 자가 점검",
        fr: "Liste de contrôle", de: "Prüfbericht", it: "Controllo conformità")
    static let compliancePassCount = Loc8(zh: "%d/%d 项通过", zhTW: "%d/%d 項通過",
        en: "%d/%d passed", ja: "%d/%d 項目クリア", ko: "%d/%d 항목 통과",
        fr: "%d/%d conformes", de: "%d/%d bestanden", it: "%d/%d superati")

    // Voluntary sponsorship / Supporter badge (matching SoloMD's tip jar system)
    static let supportTitle = Loc8(
        zh: "自愿赞助", zhTW: "自願贊助", en: "Voluntary Support",
        ja: "任意のサポート", ko: "자발적 후원",
        fr: "Soutien volontaire", de: "Freiwillige Unterstützung", it: "Supporto volontario")
    static let supportEntrySubtitle = Loc8(
        zh: "完全看你喜好 · 不赞助也不影响任何功能", zhTW: "完全看你喜好 · 不贊助也不影響任何功能",
        en: "100% optional — zero impact on features",
        ja: "完全に任意です · 機能への影響は一切ありません",
        ko: "100% 선택 사항 · 기능에 전혀 영향 없음",
        fr: "100 % facultatif — aucun impact sur les fonctions",
        de: "100 % freiwillig — kein Einfluss auf Funktionen",
        it: "100% facoltativo — nessun impatto sulle funzioni")
    static let supportBadgeName = Loc8(
        zh: "支持者", zhTW: "支持者", en: "Supporter",
        ja: "サポーター", ko: "서포터",
        fr: "Supporter", de: "Unterstützer", it: "Supporter")
    static let supportBadgePending = Loc8(
        zh: "支持者徽章（待点亮）", zhTW: "支持者徽章（待點亮）", en: "Supporter Badge",
        ja: "サポーターバッジ", ko: "서포터 배지",
        fr: "Badge Supporter", de: "Unterstützer-Abzeichen", it: "Badge Supporter")
    static let supportVoluntaryBody = Loc8(
        zh: "FreeID Photo 的所有功能均完整可用，无广告、无水印、无付费墙。是否赞助完全取决于你的个人喜好，不赞助也完全不影响任何功能。任意一档都只是表达喜欢的一次性支持，并点亮相同的「✨ 支持者」徽章。",
        zhTW: "FreeID Photo 的所有功能均完整可用，無廣告、無浮水印、無付費牆。是否贊助完全取決於你的個人喜好，不贊助也完全不影響任何功能。任意一檔都只是表達喜歡的一次性支持，並點亮相同的「✨ 支持者」徽章。",
        en: "Every feature in FreeID Photo is fully available — no ads, no watermarks, no paywall. Sponsoring is completely optional and purely up to your preference; skipping it changes nothing. Any tier is a one-time thank-you tip that unlocks the exact same “✨ Supporter” badge.",
        ja: "FreeID Photo のすべての機能は広告なし・透かしなし・課金壁なしでそのまま使えます。サポートは完全に任意で、お好みに合わせてお選びいただけます。サポートしなくても機能への影響はありません。どのプランも同じ「✨ サポーター」バッジが解放される買い切りの応援です。",
        ko: "FreeID Photo의 모든 기능은 광고·워터마크·결제 장벽 없이 그대로 사용할 수 있습니다. 후원은 완전히 자발적이며 전적으로 취향에 따라 결정하시면 됩니다. 후원하지 않아도 기능에는 전혀 영향이 없으며, 어떤 단계를 선택하든 동일한 “✨ 서포터” 배지가 열립니다.",
        fr: "Toutes les fonctions de FreeID Photo sont accessibles sans pub, sans filigrane et sans paywall. Le soutien est entièrement facultatif et selon votre préférence : ne rien donner ne change rien. Chaque palier est un don unique qui débloque exactement le même badge « ✨ Supporter ».",
        de: "Alle Funktionen von FreeID Photo sind ohne Werbung, Wasserzeichen oder Paywall nutzbar. Eine Unterstützung ist komplett freiwillig — ganz nach deinem Belieben. Ohne Unterstützung ändert sich nichts. Jede Stufe ist ein einmaliges Trinkgeld für dasselbe „✨ Unterstützer“-Abzeichen.",
        it: "Tutte le funzioni di FreeID Photo sono disponibili senza pubblicità, filigrane o paywall. Il supporto è completamente facoltativo e a tua discrezione: non supportare non cambia nulla. Ogni livello è una mancia una tantum che sblocca esattamente lo stesso badge «✨ Supporter».")
    static let supportBadgeActiveBody = Loc8(
        zh: "你已点亮专属「✨ 支持者」徽章，徽章会展示在「关于」与首页左上角。感谢你的自愿支持！",
        zhTW: "你已點亮專屬「✨ 支持者」徽章，徽章會展示在「關於」與首頁左上角。感謝你的自願支持！",
        en: "Your “✨ Supporter” badge is active and shown in About and the top bar. Thank you for your optional support!",
        ja: "「✨ サポーター」バッジが有効になり、アプリ情報と上部バーに表示されます。ご支援ありがとうございます！",
        ko: "“✨ 서포터” 배지가 활성화되어 소개 화면과 상단 바에 표시됩니다. 따뜻한 후원 감사합니다!",
        fr: "Votre badge « ✨ Supporter » est actif et affiché dans À propos et la barre supérieure. Merci pour votre soutien !",
        de: "Dein „✨ Unterstützer“-Abzeichen ist aktiv und wird unter Info und in der oberen Leiste angezeigt. Vielen Dank!",
        it: "Il tuo badge «✨ Supporter» è attivo e visibile in Info e nella barra superiore. Grazie per il supporto!")
    static let tipCoffeeTitle = Loc8(
        zh: "请喝杯咖啡", zhTW: "請喝杯咖啡", en: "Buy a Coffee",
        ja: "コーヒーを1杯", ko: "커피 한 잔",
        fr: "Offrir un café", de: "Einen Kaffee spendieren", it: "Offri un caffè")
    static let tipCoffeeDesc = Loc8(
        zh: "完全随心，请开发者喝杯热咖啡，点亮「支持者」徽章。",
        zhTW: "完全隨心，請開發者喝杯熱咖啡，點亮「支持者」徽章。",
        en: "Purely optional — buy a coffee and light up the Supporter badge.",
        ja: "お気持ちでどうぞ。サポーターバッジが点灯します。",
        ko: "가벼운 마음으로 커피 한 잔을 선물하고 서포터 배지를 켜보세요.",
        fr: "Complètement libre — offrez un café et activez le badge Supporter.",
        de: "Ganz freiwillig — spendiere einen Kaffee für das Unterstützer-Abzeichen.",
        it: "Completamente libero — offri un caffè e attiva il badge Supporter.")
    static let tipMealTitle = Loc8(
        zh: "请吃顿工作餐", zhTW: "請吃頓工作餐", en: "Buy a Lunch",
        ja: "ランチを1食", ko: "점심 한 끼",
        fr: "Offrir un déjeuner", de: "Ein Mittagessen spendieren", it: "Offri un pranzo")
    static let tipMealDesc = Loc8(
        zh: "支持持续打磨证件照规格与体验，点亮同一款「支持者」徽章。",
        zhTW: "支持持續打磨證件照規格與體驗，點亮同一款「支持者」徽章。",
        en: "Helps keep polishing specs and UX. Unlocks the same Supporter badge.",
        ja: "規格と使い勝手の改善を応援。同じサポーターバッジが点灯します。",
        ko: "규격과 사용성 개선을 응원해 주세요. 동일한 서포터 배지가 열립니다.",
        fr: "Soutient l'amélioration continue. Même badge Supporter.",
        de: "Hilft bei der Weiterentwicklung. Dasselbe Unterstützer-Abzeichen.",
        it: "Aiuta a migliorare formati ed esperienza. Stesso badge Supporter.")
    static let tipFeastTitle = Loc8(
        zh: "强力支持", zhTW: "強力支持", en: "Generous Support",
        ja: "しっかり応援", ko: "든든한 후원",
        fr: "Soutien généreux", de: "Großzügige Unterstützung", it: "Supporto generoso")
    static let tipFeastDesc = Loc8(
        zh: "如果你特别喜欢这个小工具，欢迎随心支持，同样点亮「支持者」徽章。",
        zhTW: "如果你特別喜歡這個小工具，歡迎隨心支持，同樣點亮「支持者」徽章。",
        en: "If you really love this app — same Supporter badge, extra encouragement.",
        ja: "気に入っていただけた方向けの応援。同じサポーターバッジが点灯します。",
        ko: "이 앱이 특히 마음에 드셨다면 응원을 보내주세요. 동일한 서포터 배지가 열립니다.",
        fr: "Si vous adorez l'app — même badge Supporter, un grand merci.",
        de: "Wenn dir die App besonders gefällt — dasselbe Unterstützer-Abzeichen.",
        it: "Se ami particolarmente l'app — stesso badge Supporter, grazie mille.")
    static let supportTierBadgeTag = Loc8(
        zh: "支持者徽章", zhTW: "支持者徽章", en: "Supporter Badge",
        ja: "サポーターバッジ", ko: "서포터 배지",
        fr: "Badge Supporter", de: "Unterstützer", it: "Badge Supporter")
    static let supportTierOwned = Loc8(
        zh: "已支持", zhTW: "已支持", en: "Supported",
        ja: "支援済み", ko: "후원함",
        fr: "Soutenu", de: "Unterstützt", it: "Supportato")
    static let supportFootnote = Loc8(
        zh: "一次性自愿赞助（非自动续费订阅）· 三档徽章相同 · 不赞助不影响任何功能",
        zhTW: "一次性自願贊助（非自動續費訂閱）· 三檔徽章相同 · 不贊助不影響任何功能",
        en: "One-time optional tip (no subscription) · Same badge for all tiers · Nothing is locked",
        ja: "買い切りの任意サポート（自動更新なし）· 全プラン同じバッジ · 機能制限なし",
        ko: "1회성 자발적 후원(구독 아님) · 모든 단계 배지 동일 · 기능 제한 없음",
        fr: "Don unique facultatif (sans abonnement) · Même badge · Aucune fonction bloquée",
        de: "Einmalige freiwillige Gabe (kein Abo) · Gleiches Abzeichen · Nichts gesperrt",
        it: "Contributo unico facoltativo (nessun abbonamento) · Stesso badge · Nessun blocco")
    static let supportRestore = Loc8(
        zh: "恢复徽章", zhTW: "恢復徽章", en: "Restore",
        ja: "復元", ko: "복원",
        fr: "Restaurer", de: "Wiederherstellen", it: "Ripristina")
    static let supportRestoring = Loc8(
        zh: "恢复中…", zhTW: "恢復中…", en: "Restoring…",
        ja: "復元中…", ko: "복원 중…",
        fr: "Restauration…", de: "Wiederherstellen…", it: "Ripristino…")
    static let supportThanks = Loc8(
        zh: "🎉 感谢你的心意！已为你点亮「✨ 支持者」徽章。",
        zhTW: "🎉 感謝你的心意！已為你點亮「✨ 支持者」徽章。",
        en: "🎉 Thank you! Your “✨ Supporter” badge is now active.",
        ja: "🎉 ありがとうございます！「✨ サポーター」バッジが点灯しました。",
        ko: "🎉 감사합니다! “✨ 서포터” 배지가 활성화되었습니다.",
        fr: "🎉 Merci ! Votre badge « ✨ Supporter » est maintenant actif.",
        de: "🎉 Danke! Dein „✨ Unterstützer“-Abzeichen ist jetzt aktiv.",
        it: "🎉 Grazie! Il tuo badge «✨ Supporter» è ora attivo.")
    static let supportRestored = Loc8(
        zh: "✨ 已恢复「支持者」徽章！", zhTW: "✨ 已恢復「支持者」徽章！",
        en: "✨ Restored your “Supporter” badge!",
        ja: "✨ 「サポーター」バッジを復元しました！",
        ko: "✨ “서포터” 배지를 복원했습니다!",
        fr: "✨ Votre badge « Supporter » a été restauré !",
        de: "✨ Dein „Unterstützer“-Abzeichen wurde wiederhergestellt!",
        it: "✨ Badge «Supporter» ripristinato!")
    static let supportNoHistory = Loc8(
        zh: "未查询到历史赞助记录。", zhTW: "未查詢到歷史贊助記錄。",
        en: "No previous supporter purchases found.",
        ja: "過去のサポート履歴が見つかりませんでした。",
        ko: "이전 후원 기록을 찾지 못했습니다.",
        fr: "Aucun soutien précédent trouvé.",
        de: "Keine früheren Unterstützungen gefunden.",
        it: "Nessun supporto precedente trovato.")
    static let supportPending = Loc8(
        zh: "支付正在处理中，完成后会自动点亮徽章。",
        zhTW: "支付正在處理中，完成後會自動點亮徽章。",
        en: "Payment is pending — your badge will activate once approved.",
        ja: "決済を処理中です。承認後に自動でバッジが点灯します。",
        ko: "결제가 처리 중입니다. 승인되면 배지가 자동으로 활성화됩니다.",
        fr: "Paiement en attente — le badge s'activera dès validation.",
        de: "Zahlung ausstehend — das Abzeichen wird nach Freigabe aktiviert.",
        it: "Pagamento in sospeso — il badge si attiverà dopo l'approvazione.")
    static let supportUnavailable = Loc8(
        zh: "暂未获取到 App Store 内购商品，请稍后再试。",
        zhTW: "暫未獲取到 App Store 內購商品，請稍後再試。",
        en: "App Store tip options aren't available right now. Please try again later.",
        ja: "現在 App Store の商品情報を取得できません。しばらくしてからお試しください。",
        ko: "지금은 App Store 항목을 불러올 수 없습니다. 잠시 후 다시 시도해 주세요.",
        fr: "Les options App Store ne sont pas disponibles pour le moment. Réessayez plus tard.",
        de: "App-Store-Optionen sind derzeit nicht verfügbar. Bitte später erneut versuchen.",
        it: "Le opzioni App Store non sono disponibili al momento. Riprova più tardi.")
    static let supportFailedPrefix = Loc8(
        zh: "暂时无法完成内购：", zhTW: "暫時無法完成內購：",
        en: "Could not complete purchase: ",
        ja: "購入を完了できませんでした：",
        ko: "결제를 완료할 수 없습니다: ",
        fr: "Impossible de finaliser l'achat : ",
        de: "Kauf konnte nicht abgeschlossen werden: ",
        it: "Impossibile completare l'acquisto: ")
    static let supportRestoreFailedPrefix = Loc8(
        zh: "恢复失败：", zhTW: "恢復失敗：",
        en: "Restore failed: ",
        ja: "復元に失敗しました：",
        ko: "복원 실패: ",
        fr: "Échec de la restauration : ",
        de: "Wiederherstellung fehlgeschlagen: ",
        it: "Ripristino non riuscito: ")
    static let resultSupportLink = Loc8(
        zh: "自愿赞助（随心）", zhTW: "自願贊助（隨心）", en: "Optional tip",
        ja: "任意サポート", ko: "자발적 후원",
        fr: "Soutien facultatif", de: "Freiwilliger Tipp", it: "Supporto opzionale")

    // 1.3.0: Zero-AI-Edits trust badge & shareable compliance report
    static let strictZeroAIEditsBadge = Loc8(
        zh: "零 AI 修饰 · 合规原图", zhTW: "零 AI 修飾 · 合規原圖", en: "Zero AI Edits · Verified Original",
        ja: "AI加工なし · 規定準拠の元画像", ko: "AI 보정 없음 · 규정 준수 원본",
        fr: "Zéro retouche IA · Original conforme", de: "Ohne KI-Retusche · Originalkonform", it: "Zero ritocchi IA · Originale conforme")
    static let strictZeroAIEditsNote = Loc8(
        zh: "该规格严禁美颜、换底或 AI 修饰，已锁定为纯裁剪原图输出。",
        zhTW: "該規格嚴禁美顏、換底或 AI 修飾，已鎖定為純裁切原圖輸出。",
        en: "This spec prohibits retouching, background edits, or AI changes. Export is locked to pure crop only.",
        ja: "この規格は美肌補正・背景変更・AI加工が禁止されているため、純粋なトリミングのみで出力します。",
        ko: "이 규격은 보정·배경 변경·AI 편집이 금지되어 있어 순수 자르기 원본으로만 내보냅니다.",
        fr: "Ce format interdit retouches, changement de fond ou IA. L'export est limité au recadrage pur.",
        de: "Dieses Format verbietet Retusche, Hintergrundwechsel oder KI-Änderungen. Nur reiner Zuschnitt.",
        it: "Questo formato vieta ritocchi, cambi sfondo o modifiche IA. Esportazione limitata al solo ritaglio.")
    static let complianceReportShare = Loc8(
        zh: "分享合规报告", zhTW: "分享合規報告", en: "Share compliance summary",
        ja: "適合チェック結果を共有", ko: "규격 점검 요약 공유",
        fr: "Partager le bilan de conformité", de: "Prüfbericht teilen", it: "Condividi riepilogo conformità")

    // 1.3.0: Multi-spec batch export
    static let batchExportTitle = Loc8(
        zh: "多规格批量导出", zhTW: "多規格批次匯出", en: "Batch export",
        ja: "複数規格を一括出力", ko: "다중 규격 일괄 내보내기",
        fr: "Export par lot", de: "Stapel-Export", it: "Esportazione multipla")
    static let batchExportSubtitle = Loc8(
        zh: "一次勾选多个证件规格，用当前照片批量生成并导出。",
        zhTW: "一次勾選多個證件規格，用目前照片批次產生並匯出。",
        en: "Select multiple specs to generate and export from this photo at once.",
        ja: "複数の規格を選択し、この写真からまとめて生成・書き出します。",
        ko: "여러 규격을 선택해 현재 사진으로 한 번에 생성하고 내보냅니다.",
        fr: "Sélectionnez plusieurs formats pour générer et exporter à partir de cette photo.",
        de: "Mehrere Formate auswählen und direkt aus diesem Foto exportieren.",
        it: "Seleziona più formati per generare ed esportare da questa foto in un colpo solo.")
    static let batchExportAction = Loc8(
        zh: "批量生成并导出", zhTW: "批次產生並匯出", en: "Export selected",
        ja: "選択した規格を書き出す", ko: "선택 규격 내보내기",
        fr: "Exporter la sélection", de: "Auswahl exportieren", it: "Esporta selezionati")
    /// %d = count of exported specs.
    static let batchExportDone = Loc8(
        zh: "已导出 %d 个规格", zhTW: "已匯出 %d 個規格", en: "Exported %d specs",
        ja: "%d 件の規格を書き出しました", ko: "%d개 규격 내보내기 완료",
        fr: "%d formats exportés", de: "%d Formate exportiert", it: "%d formati esportati")
    static let batchExportSelectPrompt = Loc8(
        zh: "请至少选择一个规格", zhTW: "請至少選擇一個規格", en: "Select at least one spec",
        ja: "1 つ以上の規格を選択してください", ko: "규격을 하나 이상 선택하세요",
        fr: "Sélectionnez au moins un format", de: "Mindestens ein Format wählen", it: "Seleziona almeno un formato")

    // 1.3.0: Exact KB target presets
    static let kbTargetLabel = Loc8(
        zh: "文件大小上限", zhTW: "檔案大小上限", en: "File size cap",
        ja: "ファイル容量上限", ko: "파일 크기 상한",
        fr: "Poids maximal", de: "Dateigrößen-Limit", it: "Limite peso file")
    static let kbTargetAuto = Loc8(
        zh: "自动", zhTW: "自動", en: "Auto",
        ja: "自動", ko: "자동",
        fr: "Auto", de: "Auto", it: "Auto")
    /// %d = current estimated file size in KB.
    static let kbTargetCurrent = Loc8(
        zh: "当前约 %d KB", zhTW: "目前約 %d KB", en: "Now ~%d KB",
        ja: "現在 約 %d KB", ko: "현재 약 %d KB",
        fr: "Actuel ~%d Ko", de: "Aktuell ca. %d KB", it: "Attuale ~%d KB")

    // 1.3.0: Enhanced print sheet options
    static let printCutStyleLabel = Loc8(
        zh: "裁切线样式", zhTW: "裁切線樣式", en: "Cut guides",
        ja: "カット線", ko: "재단선 스타일",
        fr: "Repères de coupe", de: "Schnittmarken", it: "Linee di taglio")
    static let printCutSolid = Loc8(
        zh: "实线", zhTW: "實線", en: "Solid",
        ja: "実線", ko: "실선",
        fr: "Plein", de: "Durchgehend", it: "Continua")
    static let printCutDashed = Loc8(
        zh: "虚线", zhTW: "虛線", en: "Dashed",
        ja: "破線", ko: "점선",
        fr: "Pointillé", de: "Gestrichelt", it: "Tratteggiata")
    static let printCutNone = Loc8(
        zh: "无", zhTW: "無", en: "None",
        ja: "なし", ko: "없음",
        fr: "Aucun", de: "Keine", it: "Nessuna")
    static let printGapLabel = Loc8(
        zh: "照片间距", zhTW: "照片間距", en: "Spacing",
        ja: "余白間隔", ko: "사진 간격",
        fr: "Espacement", de: "Abstand", it: "Spaziatura")
    static let printMemoToggle = Loc8(
        zh: "打印规格备注", zhTW: "列印規格備註", en: "Print spec memo",
        ja: "規格メモを印字", ko: "규격 메모 인쇄",
        fr: "Imprimer la note de format", de: "Format-Hinweis drucken", it: "Stampa nota formato")

    // 1.3.0: Assist mode & live visual alerts
    static let assistModeToggle = Loc8(
        zh: "辅助拍摄模式", zhTW: "輔助拍攝模式", en: "Assist mode",
        ja: "アシスト撮影", ko: "보조 촬영 모드",
        fr: "Mode assisté", de: "Assistenzmodus", it: "Modalità assistita")
    static let assistModeHint = Loc8(
        zh: "高对比引导框 + 语音提示 + 大号状态图标，适合长辈或帮他人拍摄。",
        zhTW: "高對比引導框 + 語音提示 + 大號狀態圖示，適合長輩或幫他人拍攝。",
        en: "High-contrast guide, voice cues & larger status icons — ideal for helping others.",
        ja: "高コントラスト枠・音声案内・大きめアイコンで、ご家族の撮影にも便利です。",
        ko: "고대비 가이드·음성 안내·큰 상태 아이콘으로 부모님이나 타인 촬영에 편리합니다.",
        fr: "Guide contrasté, guidage vocal et grandes icônes — idéal pour aider un proche.",
        de: "Kontrastreicher Rahmen, Sprachhinweise & große Symbole — ideal beim Fotografieren anderer.",
        it: "Guida ad alto contrasto, voce e icone grandi — ideale per fotografare altri.")
    static let alertGlare = Loc8(
        zh: "镜片有反光", zhTW: "鏡片有反光", en: "Lens glare",
        ja: "レンズ反射あり", ko: "안경 빛 반사",
        fr: "Reflet sur lunettes", de: "Brillenreflexion", it: "Riflesso sugli occhiali")
    static let alertShadow = Loc8(
        zh: "面部有阴影", zhTW: "臉部有陰影", en: "Uneven shadow",
        ja: "顔の陰影に注意", ko: "얼굴 그림자 주의",
        fr: "Ombre sur le visage", de: "Schatten im Gesicht", it: "Ombra sul viso")
    static let alertTilt = Loc8(
        zh: "头部请回正", zhTW: "頭部請回正", en: "Head tilted",
        ja: "顔をまっすぐに", ko: "고개 기울어짐",
        fr: "Tête inclinée", de: "Kopf geneigt", it: "Testa inclinata")
    static let alertLighting = Loc8(
        zh: "光线不足或过曝", zhTW: "光線不足或過曝", en: "Check lighting",
        ja: "明るさを調整", ko: "조명 확인",
        fr: "Vérifier l'éclairage", de: "Licht prüfen", it: "Controlla luce")

    // 1.3.0: Spec verification date
    /// %@ = verification date string (e.g. "2026-12").
    static let specLastVerified = Loc8(
        zh: "规格核验：%@", zhTW: "規格核驗：%@", en: "Verified %@",
        ja: "規格確認：%@", ko: "규격 확인: %@",
        fr: "Vérifié %@", de: "Geprüft %@", it: "Verificato %@")
}

/// Localized country / document-type / color names, composed for spec rows.
enum SpecText {
    static func country(_ code: String) -> Loc8 {
        switch code.uppercased() {
        case "CN": return Loc8(zh: "中国", zhTW: "中國大陸", en: "China", ja: "中国", ko: "중국", fr: "Chine", de: "China", it: "Cina")
        case "HK": return Loc8(zh: "中国香港", zhTW: "香港", en: "Hong Kong", ja: "香港", ko: "홍콩", fr: "Hong Kong", de: "Hongkong", it: "Hong Kong")
        case "TW": return Loc8(zh: "中国台湾", zhTW: "台灣", en: "Taiwan", ja: "台湾", ko: "대만", fr: "Taïwan", de: "Taiwan", it: "Taiwan")
        case "US": return Loc8(zh: "美国", zhTW: "美國", en: "United States", ja: "アメリカ", ko: "미국", fr: "États-Unis", de: "USA", it: "Stati Uniti")
        case "CA": return Loc8(zh: "加拿大", zhTW: "加拿大", en: "Canada", ja: "カナダ", ko: "캐나다", fr: "Canada", de: "Kanada", it: "Canada")
        case "AU": return Loc8(zh: "澳大利亚", zhTW: "澳洲", en: "Australia", ja: "オーストラリア", ko: "호주", fr: "Australie", de: "Australien", it: "Australia")
        case "GB", "UK": return Loc8(zh: "英国", zhTW: "英國", en: "United Kingdom", ja: "イギリス", ko: "영국", fr: "Royaume-Uni", de: "Vereinigtes Königreich", it: "Regno Unito")
        case "KR": return Loc8(zh: "韩国", zhTW: "韓國", en: "South Korea", ja: "韓国", ko: "대한민국", fr: "Corée du Sud", de: "Südkorea", it: "Corea del Sud")
        case "IN": return Loc8(zh: "印度", zhTW: "印度", en: "India", ja: "インド", ko: "인도", fr: "Inde", de: "Indien", it: "India")
        case "JP": return Loc8(zh: "日本", zhTW: "日本", en: "Japan", ja: "日本", ko: "일본", fr: "Japon", de: "Japan", it: "Giappone")
        case "SG": return Loc8(zh: "新加坡", zhTW: "新加坡", en: "Singapore", ja: "シンガポール", ko: "싱ガ포르".replacingOccurrences(of: "ガ", with: "가"), fr: "Singapour", de: "Singapur", it: "Singapore")
        case "EU": return Loc8(zh: "申根", zhTW: "申根", en: "Schengen", ja: "シェンゲン", ko: "솅겐", fr: "Schengen", de: "Schengen", it: "Schengen")
        case "DE": return Loc8(zh: "德国", zhTW: "德國", en: "Germany", ja: "ドイツ", ko: "독일", fr: "Allemagne", de: "Deutschland", it: "Germania")
        case "FR": return Loc8(zh: "法国", zhTW: "法國", en: "France", ja: "フランス", ko: "프랑스", fr: "France", de: "Frankreich", it: "Francia")
        case "IT": return Loc8(zh: "意大利", zhTW: "義大利", en: "Italy", ja: "イタリア", ko: "이탈리아", fr: "Italie", de: "Italien", it: "Italia")
        case "NZ": return Loc8(zh: "新西兰", zhTW: "紐西蘭", en: "New Zealand", ja: "ニュージーランド", ko: "뉴질랜드", fr: "Nouvelle-Zélande", de: "Neuseeland", it: "Nuova Zelanda")
        case "MY": return Loc8(zh: "马来西亚", zhTW: "馬來西亞", en: "Malaysia", ja: "マレーシア", ko: "말레이시아", fr: "Malaisie", de: "Malaysia", it: "Malesia")
        case "ES": return Loc8(zh: "西班牙", zhTW: "西班牙", en: "Spain", ja: "スペイン", ko: "스페인", fr: "Espagne", de: "Spanien", it: "Spagna")
        case "NL": return Loc8(zh: "荷兰", zhTW: "荷蘭", en: "Netherlands", ja: "オランダ", ko: "네덜란드", fr: "Pays-Bas", de: "Niederlande", it: "Paesi Bassi")
        case "TH": return Loc8(zh: "泰国", zhTW: "泰國", en: "Thailand", ja: "タイ", ko: "태국", fr: "Thaïlande", de: "Thailand", it: "Thailandia")
        case "CUSTOM": return Loc8(zh: "自定义", zhTW: "自訂", en: "Custom", ja: "カスタム", ko: "사용자 지정", fr: "Personnalisé", de: "Benutzerdefiniert", it: "Personalizzato")
        default: return Loc8(zh: code, zhTW: code, en: code, ja: code, ko: code, fr: code, de: code, it: code)
        }
    }

    static func docType(_ type: DocType) -> Loc8 {
        switch type {
        case .passport: return Loc8(zh: "护照", zhTW: "護照", en: "Passport", ja: "パスポート", ko: "여권", fr: "Passeport", de: "Reisepass", it: "Passaporto")
        case .visa: return Loc8(zh: "签证", zhTW: "簽證", en: "Visa", ja: "ビザ", ko: "비자", fr: "Visa", de: "Visum", it: "Visto")
        case .idCard: return Loc8(zh: "身份证", zhTW: "身分證", en: "ID Card", ja: "IDカード", ko: "신분증", fr: "Carte d'identité", de: "Ausweis", it: "Carta d'identità")
        case .driverLicense: return Loc8(zh: "驾驶证", zhTW: "駕照", en: "Driver License", ja: "運転免許", ko: "운전면허", fr: "Permis", de: "Führerschein", it: "Patente")
        case .residencePermit: return Loc8(zh: "通行证 / 居留", zhTW: "通行證 / 居留", en: "Travel / Residence Permit", ja: "通行証・在留許可", ko: "통행증 / 체류허가", fr: "Titre de séjour", de: "Aufenthaltstitel", it: "Permesso di soggiorno")
        case .general: return Loc8(zh: "证件照", zhTW: "證件照", en: "ID Photo", ja: "証明写真", ko: "증명사진", fr: "Photo d'identité", de: "Passfoto", it: "Foto tessera")
        }
    }

    /// Specific 8-language titles for specs where generic `country + docType` would lose the
    /// exact document distinction (e.g. Social Security vs Resident ID, CET/Teacher Exam vs 1-inch).
    private static func specificTitle(_ id: String) -> Loc8? {
        switch id {
        case "cn-1inch":
            return Loc8(zh: "中国 一寸证件照 (25×35)", zhTW: "中國 一吋證件照 (25×35)", en: "China 1-inch ID (25×35)",
                        ja: "中国 1寸証明写真 (25×35)", ko: "중국 1인치 증명사진 (25×35)",
                        fr: "Chine Photo 1 pouce (25×35)", de: "China 1-Zoll-Foto (25×35)", it: "Cina Foto 1 pollice (25×35)")
        case "cn-2inch":
            return Loc8(zh: "中国 二寸证件照 (35×49)", zhTW: "中國 二吋證件照 (35×49)", en: "China 2-inch ID (35×49)",
                        ja: "中国 2寸証明写真 (35×49)", ko: "중국 2인치 증명사진 (35×49)",
                        fr: "Chine Photo 2 pouces (35×49)", de: "China 2-Zoll-Foto (35×49)", it: "Cina Foto 2 pollici (35×49)")
        case "cn-idcard":
            return Loc8(zh: "中国 居民身份证", zhTW: "中國 居民身分證", en: "China Resident ID Card",
                        ja: "中国 居民身分証", ko: "중국 주민신분증",
                        fr: "Chine Carte d'identité", de: "China Personalausweis", it: "Cina Carta d'identità")
        case "cn-social":
            return Loc8(zh: "中国 社保卡 / 医保卡", zhTW: "中國 社保卡 / 醫保卡", en: "China Social Security Card",
                        ja: "中国 社会保障カード", ko: "중국 사회보장카드",
                        fr: "Chine Carte sécurité sociale", de: "China Sozialversicherungskarte", it: "Cina Tessera previdenziale")
        case "cn-driver":
            return Loc8(zh: "中国 机动车驾驶证", zhTW: "中國 機動車駕駛證", en: "China Driver License",
                        ja: "中国 運転免許証", ko: "중국 운전면허증",
                        fr: "Chine Permis de conduire", de: "China Führerschein", it: "Cina Patente di guida")
        case "cn-exam":
            return Loc8(zh: "中国 四六级 / 教资 / 公考报名照", zhTW: "中國 四六級 / 教資 / 公考報名照", en: "China Exam (CET / Teacher / Civil)",
                        ja: "中国 資格・試験申込写真", ko: "중국 자격증·공무원 시험 사진",
                        fr: "Chine Photo d'examen officiel", de: "China Prüfungsfoto", it: "Cina Foto per esami pubblici")
        case "cn-grad":
            return Loc8(zh: "中国 学信网 / 毕业证采集 (480×640)", zhTW: "中國 學信網 / 畢業證採集 (480×640)", en: "China CHSI Graduation (480×640)",
                        ja: "中国 学信網・卒業証書 (480×640)", ko: "중국 학신망 졸업사진 (480×640)",
                        fr: "Chine Diplôme CHSI (480×640)", de: "China Abschlussfoto CHSI (480×640)", it: "Cina Foto laurea CHSI (480×640)")
        case "cn-hkmo":
            return Loc8(zh: "中国 往来港澳台通行证", zhTW: "中國 往來港澳台通行證", en: "HK / Macau / Taiwan Travel Permit",
                        ja: "香港・マカオ・台湾往来通行証", ko: "홍콩·마카오·대만 통행증",
                        fr: "Permis voyage HK / Macao / Taïwan", de: "Reisegenehmigung HK / Macau / Taiwan", it: "Permesso viaggio HK / Macao / Taiwan")
        case "hk-passport":
            return Loc8(zh: "中国香港 特区护照 / 回乡证", zhTW: "香港 特區護照 / 回鄉證", en: "Hong Kong SAR Passport",
                        ja: "香港特別行政区パスポート", ko: "홍콩 특별행정구 여권",
                        fr: "Passeport RAS de Hong Kong", de: "Reisepass Hongkong", it: "Passaporto Hong Kong")
        case "tw-passport":
            return Loc8(zh: "中国台湾 护照 / 入台证", zhTW: "台灣 護照 / 入台證", en: "Taiwan Passport / Entry Permit",
                        ja: "台湾パスポート・入台証", ko: "대만 여권 / 입대증",
                        fr: "Passeport Taïwan", de: "Reisepass Taiwan", it: "Passaporto Taiwan")
        case "jp-resume":
            return Loc8(zh: "日本 履历书 / 在留卡 (30×40)", zhTW: "日本 履歷書 / 在留卡 (30×40)", en: "Japan Resume / Residence Card (30×40)",
                        ja: "日本 履歴書・在留カード (30×40)", ko: "일본 이력서·재류카드 (30×40)",
                        fr: "Japon CV / Carte de séjour (30×40)", de: "Japan Lebenslauf / Aufenthaltskarte", it: "Giappone CV / Carta di soggiorno")
        case "jp-passport":
            return Loc8(zh: "日本 护照 (35×45)", zhTW: "日本 護照 (35×45)", en: "Japan Passport (35×45)",
                        ja: "日本 パスポート (35×45)", ko: "일본 여권 (35×45)",
                        fr: "Japon Passeport (35×45)", de: "Japan Reisepass (35×45)", it: "Giappone Passaporto (35×45)")
        case "de-passport":
            return Loc8(zh: "德国 护照 / 身份证 (35×45)", zhTW: "德國 護照 / 身分證 (35×45)", en: "Germany Passport / ID (35×45)",
                        ja: "ドイツ パスポート・身分証 (35×45)", ko: "독일 여권 / 신분증 (35×45)",
                        fr: "Allemagne Passeport / CNI (35×45)", de: "Deutschland Reisepass / Ausweis", it: "Germania Passaporto / CI (35×45)")
        case "fr-passport":
            return Loc8(zh: "法国 护照 / 身份证 (35×45)", zhTW: "法國 護照 / 身分證 (35×45)", en: "France Passport / ID (35×45)",
                        ja: "フランス パスポート・身分証 (35×45)", ko: "프랑스 여권 / 신분증 (35×45)",
                        fr: "France Passeport / CNI (35×45)", de: "Frankreich Reisepass / Ausweis", it: "Francia Passaporto / CI (35×45)")
        case "it-passport":
            return Loc8(zh: "意大利 护照 / 身份证 (35×45)", zhTW: "義大利 護照 / 身分證 (35×45)", en: "Italy Passport / ID (35×45)",
                        ja: "イタリア パスポート・身分証 (35×45)", ko: "이탈리아 여권 / 신분증 (35×45)",
                        fr: "Italie Passeport / CNI (35×45)", de: "Italien Reisepass / Ausweis", it: "Italia Passaporto / CIE (35×45)")
        case "nz-passport":
            return Loc8(zh: "新西兰 护照 (35×45)", zhTW: "紐西蘭 護照 (35×45)", en: "New Zealand Passport (35×45)",
                        ja: "ニュージーランド パスポート", ko: "뉴질랜드 여권 (35×45)",
                        fr: "Nouvelle-Zélande Passeport", de: "Neuseeland Reisepass", it: "Nuova Zelanda Passaporto")
        case "my-passport":
            return Loc8(zh: "马来西亚 护照 (35×50)", zhTW: "馬來西亞 護照 (35×50)", en: "Malaysia Passport (35×50)",
                        ja: "マレーシア パスポート (35×50)", ko: "말레이시아 여권 (35×50)",
                        fr: "Malaisie Passeport (35×50)", de: "Malaysia Reisepass (35×50)", it: "Malesia Passaporto (35×50)")
        case "es-passport":
            return Loc8(zh: "西班牙 护照 / 身份证 (26×32)", zhTW: "西班牙 護照 / 身分證 (26×32)", en: "Spain Passport / DNI (26×32)",
                        ja: "スペイン パスポート・DNI (26×32)", ko: "스페인 여권 / DNI (26×32)",
                        fr: "Espagne Passeport / DNI (26×32)", de: "Spanien Reisepass / DNI (26×32)", it: "Spagna Passaporto / DNI (26×32)")
        case "nl-passport":
            return Loc8(zh: "荷兰 护照 / 身份证 (35×45)", zhTW: "荷蘭 護照 / 身分證 (35×45)", en: "Netherlands Passport / ID (35×45)",
                        ja: "オランダ パスポート・ID (35×45)", ko: "네덜란드 여권 / 신분증 (35×45)",
                        fr: "Pays-Bas Passeport / ID (35×45)", de: "Niederlande Reisepass / Ausweis", it: "Paesi Bassi Passaporto / ID")
        case "th-visa":
            return Loc8(zh: "泰国 签证 (35×45)", zhTW: "泰國 簽證 (35×45)", en: "Thailand Visa (35×45)",
                        ja: "タイ ビザ (35×45)", ko: "태국 비자 (35×45)",
                        fr: "Thaïlande Visa (35×45)", de: "Thailand Visum (35×45)", it: "Thailandia Visto (35×45)")
        case "kr-visa":
            return Loc8(zh: "韩国 签证 (35×45)", zhTW: "韓國 簽證 (35×45)", en: "South Korea Visa (35×45)",
                        ja: "韓国 ビザ (35×45)", ko: "대한민국 비자 (35×45)",
                        fr: "Corée du Sud Visa (35×45)", de: "Südkorea Visum (35×45)", it: "Corea del Sud Visto (35×45)")
        case "sg-visa":
            return Loc8(zh: "新加坡 签证 (35×45)", zhTW: "新加坡 簽證 (35×45)", en: "Singapore Visa (35×45)",
                        ja: "シンガポール ビザ (35×45)", ko: "싱가포르 비자 (35×45)",
                        fr: "Singapour Visa (35×45)", de: "Singapur Visum (35×45)", it: "Singapore Visto (35×45)")
        case "cn-cet":
            return Loc8(zh: "中国 大学英语四六级报名照", zhTW: "中國 大學英語四六級報名照", en: "China CET-4 / CET-6 Exam",
                        ja: "中国 大学英語四六級試験", ko: "중국 CET-4 / CET-6 시험",
                        fr: "Chine Examen CET-4 / CET-6", de: "China Prüfung CET-4 / CET-6", it: "Cina Esame CET-4 / CET-6")
        default:
            return nil
        }
    }

    /// Localized human-readable title for a spec.
    static func name(_ spec: PhotoSpec) -> String {
        if let specific = specificTitle(spec.id) {
            return specific.t
        }
        var s = country(spec.country).t + " " + docType(spec.docType).t
        if spec.docType == .general {
            s += " \(Int(spec.outputSize.widthMM))×\(Int(spec.outputSize.heightMM))"
        }
        return s
    }

    /// Localized required-background color name, from the spec's hex.
    static func colorName(_ hex: String) -> String {
        let h = hex.uppercased()
        if h == "#FFFFFF" {
            return Loc8(zh: "白色", zhTW: "白色", en: "white", ja: "白", ko: "흰색", fr: "blanc", de: "weißen", it: "bianco").t
        }
        if h == "#438EDB" || h == "#3366CC" {
            return Loc8(zh: "蓝色", zhTW: "藍色", en: "blue", ja: "青", ko: "파란색", fr: "bleu", de: "blauen", it: "blu").t
        }
        if h == "#D9001B" {
            return Loc8(zh: "红色", zhTW: "紅色", en: "red", ja: "赤", ko: "빨간색", fr: "rouge", de: "roten", it: "rosso").t
        }
        // EDEDED / ECECEC and other light grays
        return Loc8(zh: "浅灰白", zhTW: "淺灰白", en: "off-white", ja: "オフホワイト", ko: "연회색",
                    fr: "gris clair", de: "hellgrauen", it: "grigio chiaro").t
    }
}
