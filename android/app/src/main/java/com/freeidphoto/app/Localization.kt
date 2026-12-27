package com.freeidphoto.app

import java.util.Locale

enum class BrandLang {
    ZH, ZH_TW, EN, JA, KO, FR, DE, IT, ES, NL, PT;

    companion object {
        val current: BrandLang
            get() {
                val locale = Locale.getDefault()
                val lang = locale.language.lowercase()
                val country = locale.country.uppercase()
                val script = locale.script.lowercase()
                return when {
                    lang == "zh" -> if (script == "hant" || country in setOf("TW", "HK", "MO")) ZH_TW else ZH
                    lang == "ja" -> JA
                    lang == "ko" -> KO
                    lang == "fr" -> FR
                    lang == "de" -> DE
                    lang == "it" -> IT
                    lang == "es" -> ES
                    lang == "nl" -> NL
                    lang == "pt" -> PT
                    else -> EN
                }
            }
    }
}

data class Loc8(
    val zh: String,
    val zhTW: String,
    val en: String,
    val ja: String,
    val ko: String,
    val fr: String,
    val de: String,
    val it: String,
    val es: String? = null,
    val nl: String? = null,
    val pt: String? = null,
) {
    val t: String
        get() = when (BrandLang.current) {
            BrandLang.ZH -> zh
            BrandLang.ZH_TW -> zhTW
            BrandLang.EN -> en
            BrandLang.JA -> ja
            BrandLang.KO -> ko
            BrandLang.FR -> fr
            BrandLang.DE -> de
            BrandLang.IT -> it
            BrandLang.ES -> es ?: en
            BrandLang.NL -> nl ?: en
            BrandLang.PT -> pt ?: en
        }
}

object S {
    val includeShoulders = Loc8(
        "头和肩膀一起放进框", "頭和肩膀一起放進框", "Fit your head AND shoulders in",
        "頭と肩を枠に収めて", "머리와 어깨를 함께 맞추세요", "Cadrez tête et épaules",
        "Kopf und Schultern einpassen", "Inquadra testa e spalle",
    )
    val coachReady = Loc8(
        "很好，随时可以拍", "很好，隨時可以拍", "Looks great — tap to shoot",
        "いいですね、いつでも撮影できます", "좋아요 — 눌러서 촬영하세요", "Parfait — appuyez pour photographier",
        "Sieht gut aus — zum Auslösen tippen", "Perfetto — tocca per scattare",
    )
    val coachFindFace = Loc8(
        "把脸放进框里", "把臉放進框裡", "Put your face in the outline",
        "顔を枠の中に入れてください", "얼굴을 윤곽선 안에 맞춰 주세요", "Placez votre visage dans le cadre",
        "Gesicht in die Kontur bringen", "Metti il viso nella sagoma",
    )
    val coachOnePerson = Loc8(
        "画面里只留一个人", "畫面裡只留一個人", "Keep just one person in frame",
        "フレーム内は一人だけにしてください", "화면에 한 사람만 두세요", "Une seule personne dans le cadre",
        "Nur eine Person im Bild", "Una sola persona nell'inquadratura",
    )
    val coachStraighten = Loc8(
        "坐正一点，看向镜头", "坐正一點，看向鏡頭", "Sit straight, look at the camera",
        "まっすぐ座ってカメラを見てください", "똑바로 앉아 카메라를 보세요", "Tenez-vous droit, regardez l'objectif",
        "Gerade sitzen, in die Kamera schauen", "Stai dritto, guarda l'obiettivo",
    )
    val assistModeToggle = Loc8(
        "辅助模式", "輔助模式", "Assist", "アシスト", "보조 모드", "Assisté", "Assistenz", "Assistita",
    )
    val assistModeHint = Loc8(
        "大字号引导 · 适合儿童与长辈", "大字號引導 · 適合兒童與長輩", "Large high-contrast guide",
        "大きな文字で案内", "큰 글씨 안내", "Guide à grand contraste",
        "Große Kontrast-Anzeige", "Guida ad alto contrasto",
    )
    val alertTilt = Loc8(
        "头略歪斜", "頭略歪斜", "Head tilted", "頭が傾いています", "고개 기울어짐", "Tête inclinée", "Kopf schief", "Testa inclinata",
    )
    val alertLighting = Loc8(
        "光线不均", "光線不均", "Uneven light", "光が不均一", "조명 불균형", "Éclairage inégal", "Licht ungleich", "Luce irregolare",
    )
    val strictZeroAIEditsBadge = Loc8(
        "官方严格模式 · 零 AI 修饰", "官方嚴格模式 · 零 AI 修飾", "Strict mode · Zero AI edits",
        "厳格モード · AI加工なし", "엄격 모드 · AI 보정 없음", "Strict · Zéro retouche IA",
        "Streng · Ohne KI-Retusche", "Severo · Zero ritocchi IA",
    )
    val strictZeroAIEditsNote = Loc8(
        "此规格仅执行裁剪与缩放，不修改五官、肤质或背景。", "此規格僅執行裁切與縮放，不修改五官、膚質或背景。",
        "Crop & resize only — no retouching or background replacement.",
        "切り抜きとサイズ調整のみを行い、顔や背景は加工しません。",
        "자르기 및 크기 조정만 수행하며 얼굴이나 배경을 수정하지 않습니다.",
        "Recadrage pur uniquement, sans retouche ni changement de fond.",
        "Nur Zuschnitt und Größe — keine Retusche oder Hintergrundänderung.",
        "Solo ritaglio e ridimensionamento, nessun ritocco o cambio sfondo.",
    )
    val save = Loc8("保存到相册", "儲存到相簿", "Save to Photos", "写真に保存", "갤러리에 저장", "Enregistrer", "Speichern", "Salva")
    val saved = Loc8("已保存", "已儲存", "Saved", "保存済み", "저장됨", "Enregistré", "Gespeichert", "Salvata")
    val share = Loc8("分享", "分享", "Share", "共有", "공유", "Partager", "Teilen", "Condividi")
    val printSheet = Loc8("打印排版", "列印排版", "Print sheet", "プリントシート", "인화 시트", "Planche photo", "Druckbogen", "Foglio stampa")
    val batchExportTitle = Loc8("套装导出", "套裝匯出", "Batch export", "一括出力", "일괄 내보내기", "Export par lot", "Stapel-Export", "Esporta multipli")
    val batchExportAction = Loc8("导出所选规格", "匯出所選規格", "Export selected", "選択を書き出し", "선택 규격 내보내기", "Exporter la sélection", "Auswahl exportieren", "Esporta selezionati")
    val complianceReportShare = Loc8("分享合规报告", "分享合規報告", "Share report", "レポート共有", "점검 요약 공유", "Partager bilan", "Bericht teilen", "Condividi report")
    val kbTargetLabel = Loc8("目标体积上限", "目標大小上限", "Target max KB", "容量上限", "최대 용량", "Limite Ko", "Max. KB", "Limite KB")
    val kbTargetAuto = Loc8("默认", "預設", "Auto", "自動", "자동", "Auto", "Auto", "Auto")
    val specLastVerified = Loc8("核验于 %s", "核驗於 %s", "Verified %s", "確認日 %s", "확인일 %s", "Vérifié %s", "Geprüft %s", "Verificato %s")
    val printCutSolid = Loc8("实线", "實線", "Solid", "実線", "실선", "Plein", "Linie", "Continua")
    val printCutDashed = Loc8("虚线", "虛線", "Dashed", "破線", "점선", "Pointillés", "Gestrichelt", "Tratteggiata")
    val printCutNone = Loc8("无", "無", "None", "なし", "없음", "Aucun", "Keine", "Nessuna")
    val printGapLabel = Loc8("间距", "間距", "Gap", "間隔", "간격", "Espace", "Abstand", "Spazio")
    val printMemoToggle = Loc8("边缘打印规格备注", "邊緣列印規格備註", "Print spec memo", "端に規格メモを印字", "여백에 규격 메모", "Note de format", "Format-Hinweis", "Nota formato")
    val printAction = Loc8("系统打印 / PDF", "系統列印 / PDF", "Print / PDF", "印刷 / PDF", "인쇄 / PDF", "Imprimer / PDF", "Drucken / PDF", "Stampa / PDF")
    val pickerTitle = Loc8("选择规格", "選擇規格", "Choose spec", "規格を選択", "규격 선택", "Choisir format", "Format wählen", "Scegli formato")
    val searchPlaceholder = Loc8("搜索国家或证件类型", "搜尋國家或證件類型", "Search country or document", "国や書類名で検索", "국가 또는 서류 검색", "Rechercher pays ou type", "Land oder Dokument suchen", "Cerca paese o documento")
    val aboutTitle = Loc8("关于", "關於", "About", "概要", "소개", "À propos", "Über", "Info")
    val done = Loc8("完成", "完成", "Done", "完了", "완료", "Terminé", "Fertig", "Fine")
    val cameraPermissionTitle = Loc8(
        "需要相机权限", "需要相機權限", "Camera permission required", "カメラの許可が必要です",
        "카메라 권한이 필요합니다", "Accès caméra requis", "Kamerazugriff erforderlich", "Permesso fotocamera richiesto",
    )
    val cameraPermissionAction = Loc8(
        "授权相机", "授權相機", "Allow camera", "カメラを許可", "카메라 허용", "Autoriser", "Erlauben", "Consenti",
    )
    val importFromPhotos = Loc8("从相册导入", "從相簿匯入", "Import photo", "写真から選ぶ", "사진 가져오기", "Importer", "Importieren", "Importa")
    val supportTitle = Loc8("自愿赞助", "自願贊助", "Voluntary Support", "任意のサポート", "자발적 후원", "Soutien volontaire", "Freiwillige Unterstützung", "Supporto volontario")
    val supportEntrySubtitle = Loc8(
        "我们是免费的 · 内购仅为自愿赞助，不影响任何功能",
        "我們是免費的 · 內購僅為自願贊助，不影響任何功能",
        "Free app · In-app tips are 100% optional, zero impact on features",
        "無料アプリです · サポートは完全任意で機能制限はありません",
        "무료 앱입니다 · 후원은 100% 선택 사항이며 기능에 영향 없음",
        "App gratuite · Don 100 % facultatif, aucun impact sur les fonctions",
        "Gratis-App · Unterstützung 100 % freiwillig, nichts gesperrt",
        "App gratuita · Supporto 100% opzionale, nessun impatto sulle funzioni",
    )
    val supportBadgeName = Loc8("支持者", "支持者", "Supporter", "サポーター", "서포터", "Supporter", "Unterstützer", "Supporter")
    val supportBadgePending = Loc8("支持者徽章（待点亮）", "支持者徽章（待點亮）", "Supporter Badge", "サポーターバッジ", "서포터 배지", "Badge Supporter", "Unterstützer-Abzeichen", "Badge Supporter")
    val supportVoluntaryBody = Loc8(
        "FreeID Photo 完全免费，无广告、无水印、无付费墙。内购属于自愿赞助，不是必须的，完全看你的喜好，不赞助也不影响任何功能。任意一档都是一次性支持，点亮相同的「✨ 支持者」徽章。",
        "FreeID Photo 完全免費，無廣告、無浮水印、無付費牆。內購屬於自願贊助，不是必須的，完全看你的喜好，不贊助也不影響任何功能。任意一檔都是一次性支持，點亮相同的「✨ 支持者」徽章。",
        "FreeID Photo is free — no ads, no watermarks, no paywall. In-app purchases are purely optional voluntary tips, not required, and have zero impact on any feature. Every tier is a one-time thank-you that unlocks the exact same “✨ Supporter” badge.",
        "FreeID Photo は完全無料です。広告・透かし・課金壁はありません。アプリ内課金は任意のサポートであり必須ではなく、機能への影響も一切ありません。全プラン共通で同じ「✨ サポーター」バッジが点灯します。",
        "FreeID Photo는 완전 무료이며 광고·워터마크·결제 장벽이 없습니다. 인앱 결제는 필수 사항이 아닌 자발적 후원이며 어떤 기능에도 영향을 주지 않습니다. 모든 단계는 동일한 “✨ 서포터” 배지를 활성화합니다.",
        "FreeID Photo est gratuit — sans pub, filigrane ni paywall. Les achats intégrés sont des dons facultatifs, non obligatoires, sans impact sur les fonctions. Chaque palier active le même badge « ✨ Supporter ».",
        "FreeID Photo ist kostenlos — ohne Werbung, Wasserzeichen oder Paywall. In-App-Käufe sind rein freiwillige Trinkgelder, nicht nötig und sperren nichts. Jede Stufe aktiviert dasselbe „✨ Unterstützer“-Abzeichen.",
        "FreeID Photo è gratuita — senza pubblicità, filigrane o paywall. Gli acquisti in-app sono mance facoltative, non obbligatorie e senza impatto sulle funzioni. Ogni livello attiva lo stesso badge «✨ Supporter».",
    )
    val supportBadgeActiveBody = Loc8(
        "你已点亮专属「✨ 支持者」徽章，徽章会展示在「关于」与首页左上角。感谢你的自愿支持！",
        "你已點亮專屬「✨ 支持者」徽章，徽章會展示在「關於」與首頁左上角。感謝你的自願支持！",
        "Your “✨ Supporter” badge is active in About and the top bar. Thank you for your optional support!",
        "「✨ サポーター」バッジが有効になりました。ご支援ありがとうございます！",
        "“✨ 서포터” 배지가 활성화되었습니다. 따뜻한 후원 감사합니다!",
        "Votre badge « ✨ Supporter » est actif. Merci pour votre soutien !",
        "Dein „✨ Unterstützer“-Abzeichen ist aktiv. Vielen Dank!",
        "Il tuo badge «✨ Supporter» è attivo. Grazie per il supporto!",
    )
    val tipCoffeeTitle = Loc8("请喝杯咖啡", "請喝杯咖啡", "Buy a Coffee", "コーヒーを1杯", "커피 한 잔", "Offrir un café", "Kaffee spendieren", "Offri un caffè")
    val tipCoffeeDesc = Loc8("完全随心，点亮「支持者」徽章。", "完全隨心，點亮「支持者」徽章。", "Optional tip — unlocks the Supporter badge.", "お気持ちでどうぞ。", "가벼운 마음으로 후원.", "Don libre pour le badge.", "Freiwillig für das Abzeichen.", "Mancia libera per il badge.")
    val tipMealTitle = Loc8("请吃顿工作餐", "請吃頓工作餐", "Buy a Lunch", "ランチを1食", "점심 한 끼", "Offrir un déjeuner", "Mittagessen spendieren", "Offri un pranzo")
    val tipMealDesc = Loc8("支持持续打磨，同一款「支持者」徽章。", "支持持續打磨，同一款「支持者」徽章。", "Same Supporter badge, helps polish the app.", "同じサポーターバッジ。", "동일한 서포터 배지.", "Même badge Supporter.", "Gleiches Abzeichen.", "Stesso badge Supporter.")
    val tipFeastTitle = Loc8("强力支持", "強力支持", "Generous Support", "しっかり応援", "든든한 후원", "Soutien généreux", "Großzügige Hilfe", "Supporto generoso")
    val tipFeastDesc = Loc8("特别喜欢时随心支持，同样点亮「支持者」徽章。", "特別喜歡時隨心支持，同樣點亮「支持者」徽章。", "Same Supporter badge, extra encouragement.", "同じサポーターバッジ。", "동일한 서포터 배지.", "Même badge Supporter.", "Gleiches Abzeichen.", "Stesso badge Supporter.")
    val supportFootnote = Loc8(
        "免费应用 · 一次性自愿赞助（非订阅）· 三档徽章相同 · 不赞助不影响任何功能",
        "免費應用 · 一次性自願贊助（非訂閱）· 三檔徽章相同 · 不贊助不影響任何功能",
        "Free app · One-time optional tip (no subscription) · Same badge · Nothing is locked",
        "無料アプリ · 買い切り任意サポート · 全プラン同じバッジ · 機能制限なし",
        "무료 앱 · 1회성 자발적 후원 · 동일 배지 · 기능 제한 없음",
        "App gratuite · Don unique facultatif · Même badge · Rien de bloqué",
        "Gratis-App · Einmalige Gabe · Gleiches Abzeichen · Nichts gesperrt",
        "App gratuita · Contributo unico opzionale · Stesso badge · Nessun blocco",
    )
    val supportRestore = Loc8("恢复徽章", "恢復徽章", "Restore", "復元", "복원", "Restaurer", "Wiederherstellen", "Ripristina")
    val supportOwned = Loc8("已支持", "已支持", "Supported", "支援済み", "후원함", "Soutenu", "Unterstützt", "Supportato")
    val supportUnavailable = Loc8(
        "暂未连接到 Google Play 内购服务，请稍后再试。",
        "暫未連線到 Google Play 內購服務，請稍後再試。",
        "Google Play Billing is unavailable right now. Please try again later.",
        "現在 Google Play 決済に接続できません。",
        "현재 Google Play 결제를 사용할 수 없습니다.",
        "Google Play Billing indisponible pour le moment.",
        "Google Play Billing ist derzeit nicht verfügbar.",
        "Google Play Billing non disponibile al momento.",
    )
    val supportThanks = Loc8(
        "🎉 感谢你的心意！已为你点亮「✨ 支持者」徽章。",
        "🎉 感謝你的心意！已為你點亮「✨ 支持者」徽章。",
        "🎉 Thank you! Your “✨ Supporter” badge is now active.",
        "🎉 ありがとうございます！「✨ サポーター」バッジが点灯しました。",
        "🎉 감사합니다! “✨ 서포터” 배지가 활성화되었습니다.",
        "🎉 Merci ! Votre badge « ✨ Supporter » est actif.",
        "🎉 Danke! Dein „✨ Unterstützer“-Abzeichen ist aktiv.",
        "🎉 Grazie! Il tuo badge «✨ Supporter» è attivo.",
    )
    val resultSupportLink = Loc8(
        "自愿赞助（随心）", "自願贊助（隨心）", "Optional tip", "任意サポート", "자발적 후원", "Don facultatif", "Freiwilliger Tipp", "Supporto opzionale",
    )
}
