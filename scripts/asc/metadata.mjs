// All App Store metadata for FreeID Photo, in one editable place.
// release.mjs applies this every run, so a brand-new version inherits it too.
// App Store locale codes: en-US, zh-Hans, zh-Hant, ja, ko, fr-FR, de-DE, it.

// App-level info localizations: name (≤30 chars) + subtitle (≤30 chars) + privacy policy URL.
// Guideline 2.3.7: describe what the app does; never put price claims ("free") in subtitle.
// Every locale listed here MUST also have a matching entry in `versionLocalizations` below.
export const appInfoLocalizations = {
  'en-US':   { name: 'FreeID Photo: Passport & ID',   subtitle: 'On-device ID photo maker',       privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'zh-Hans': { name: 'FreeID 证件照 · 护照签证照',    subtitle: '本地处理不上传 · 打印排版',      privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'zh-Hant': { name: 'FreeID 證件照 · 護照簽證照',    subtitle: '本機處理不上傳 · 列印排版',      privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'ja':      { name: 'FreeID 証明写真・パスポート',    subtitle: '端末内で作る証明写真・履歴書',   privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'ko':      { name: 'FreeID 증명사진 · 여권 비자',    subtitle: '기기 내 처리 · 인화 시트 제작',  privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'fr-FR':   { name: 'FreeID Photo Passeport & ID',   subtitle: "Photos d'identité hors ligne",   privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'de-DE':   { name: 'FreeID Passfoto & Ausweis',     subtitle: 'Biometrische Fotos auf Gerät',   privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'it':      { name: 'FreeID Foto Tessera & Visto',   subtitle: 'Foto tessera sul dispositivo',   privacyPolicyUrl: 'https://doaipm.com/privacy' },
};

// Version localizations: description (≤4000), keywords (≤100 chars), promotionalText (≤170),
// support/marketing URL, and whatsNew (release notes — required for updates).
export const versionLocalizations = {
  'en-US': {
    description: `FreeID Photo makes a compliant passport, visa, or ID photo on your iPhone in seconds — no watermark, no account, nothing uploaded.

• 30 official specs across 17 countries & regions (US, UK, Germany, France, Italy, Schengen, Canada, Australia, New Zealand, Japan, South Korea, China, Hong Kong, Taiwan, Singapore, Malaysia, India) plus custom mm/px sizes & max KB limits.
• Hands-free shooting: 3s / 5s self-timer, auto-capture when aligned, and back-camera voice coaching.
• Studio-clean output: automatic roll straightening, halo-reduced background replacement (white / blue / red) where allowed, gentle brightness & natural skin refinement, plus framing fine-tuning and an expandable compliance checklist.
• Recent originals stay locally on your device — re-export a previous shot in any new spec with one tap.
• Print sheets for 4×6", L-size (89×127mm), 5×7", and A4 with cut guides, true-size PDF export, and direct AirPrint.

Everything runs 100% on-device. Nothing is uploaded.`,
    keywords: 'passport photo,id photo,visa photo,headshot,biometric,2x2,background,print sheet,airprint,pdf',
    promotionalText: 'On-device passport, visa & ID photos across 30 global specs — self-timer, auto-capture, AirPrint & true-size PDF.',
    whatsNew: `• Self-timer (3s / 5s) and auto-capture mode for effortless solo shooting.
• Automatic roll straightening, cleaner hair-edge background replacement, plus framing fine-tuning and an expandable compliance checklist on the result screen.
• Expanded to 30 official specs across 17 countries/regions (added Japan, Germany, France, Italy, New Zealand & Malaysia passports), plus custom pixel sizes and Recent specs.
• Print sheet upgrades: L-size (89×127mm) paper, true-size PDF export, and direct AirPrint.`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'zh-Hans': {
    description: `FreeID Photo 在 iPhone 上几秒做好一张合规的证件照、护照或考试报名照 —— 无水印、无需注册、全程本地不上传。

• 覆盖 17 个国家/地区共 30 种官方规格（一寸/二寸、身份证、驾驶证、社保卡、四六级/教资/公考报名照、学信网、港澳台通行证、美/英/德/法/意/日/韩/新/马/申根护照签证等），支持自定义毫米与像素（px）尺寸及 KB 上限。
• 单人自拍更轻松：支持 3 秒 / 5 秒倒计时与对准绿框自动抓拍，后置镜头支持语音引导。
• 更稳的成片质感：自动水平拉直、发丝边缘去色边换底（白/蓝/红）、自然亮度与肤质微调，结果页支持构图微调与可展开的合规自检清单。
• 本地历史原片夹：拍过一次留存在本机，随时一键换规格重导出。
• 支持 4×6 寸、L 判（89×127mm）、5×7 寸、A4 冲印排版，以及 1:1 物理尺寸 PDF 导出与 AirPrint 直接打印。

全部在设备本地完成，不上传任何照片数据。`,
    keywords: '证件照,护照照片,签证照,一寸照,二寸照,驾驶证,社保卡,四六级,学信网,换底色,白底,蓝底,打印排版',
    promotionalText: '覆盖 30 种国内外证件与考试规格，支持倒计时自拍、构图微调、AirPrint 与 1:1 PDF 打印，全程本地不上传。',
    whatsNew: `• 新增 3 秒 / 5 秒自拍倒计时与合规自动抓拍模式，单人自拍更从容。
• 新增自动水平拉直与发丝边缘去色边换底；结果页支持微调构图及可展开的合规自检清单。
• 扩充至 17 国/地区 30 种规格（新增日本、德国、法国、意大利、新西兰、马来西亚护照），规格页新增「最近使用」与像素（px）自定义尺寸。
• 打印排版升级：新增日本/东亚常用 L 判相纸、1:1 真实尺寸 PDF 导出与 AirPrint 一键打印。`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'zh-Hant': {
    description: `FreeID Photo 在 iPhone 上幾秒鐘製作合規的證件照、護照或簽證照片 —— 無浮水印、免註冊、全程本機處理不上傳。

• 內建 17 個國家/地區共 30 種官方規格（台灣護照/入台證、香港特區護照/回鄉證、日本/韓國/美國/英國/德國/法國/義大利/紐西蘭/馬來西亞/申根護照簽證等），並支援自訂公釐或像素（px）尺寸與檔案 KB 上限。
• 輕鬆自拍：新增 3 秒 / 5 秒倒數計時與對準自動抓拍，後置鏡頭支援語音引導。
• 精緻成片：自動水平拉直、髮絲邊緣去色邊換底（白/藍/紅）、自然亮度與膚質微調，結果頁可微調構圖並展開合規自檢清單。
• 本機歷史原片夾隨時一鍵換規格重匯出；支援 4×6、L 判、5×7 與 A4 排版、1:1 PDF 匯出及 AirPrint 直接列印。

所有運算均在您的裝置上離線完成，絕不上傳任何照片。`,
    keywords: '證件照,護照照片,簽證照,台灣護照,香港護照,入台證,回鄉證,一吋照,二吋照,換背景,白底,列印排版',
    promotionalText: '內建 30 種全球護照與證件照規格，支援倒數自拍、構圖微調、1:1 PDF 與 AirPrint，100% 本機離線。',
    whatsNew: `• 新增 3 秒 / 5 秒倒數自拍與對準自動抓拍模式。
• 新增自動水平拉直與髮絲邊緣去色邊換底；結果頁新增構圖微調與可展開的合規自檢清單。
• 擴充至 17 個地區共 30 種規格（新增日本、德國、法國、義大利、紐西蘭與馬來西亞護照），並支援像素（px）自訂尺寸與最近使用。
• 列印排版新增 L 判（89×127mm）相紙、1:1 實體尺寸 PDF 匯出與 AirPrint 直接列印。`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'ja': {
    description: `FreeID Photo は、パスポート・ビザ・履歴書・在留カードなどの証明写真を iPhone だけで数秒で作成できるアプリです。透かしなし、アカウント登録不要、サーバーへのアップロードも一切ありません。

• 17の国と地域・30種類の公式規格に対応（日本パスポート 35×45mm・ビザ・履歴書/在留カード 30×40mm、米国・英国・ドイツ・フランス・イタリア・韓国・台湾・香港など）。mm / px 単位のカスタムサイズと KB 上限も指定可能。
• 3秒・5秒セルフタイマーと自動シャッターで一人撮影もスムーズ。
• 自動水平補正、髪まわりの色フチを抑えた自然な背景変更、構図の微調整、詳細な規格チェックリストを搭載。
• コンビニ印刷に便利な L判（89×127mm）・4×6・5×7・A4 プリントシート、原寸 PDF 出力、AirPrint 直接印刷に対応。`,
    keywords: '証明写真,パスポート写真,履歴書写真,ビザ写真,L判,在留カード,運転免許,背景変更,白背景,コンビニ印刷',
    promotionalText: '日本パスポート・履歴書など30規格対応。タイマー撮影・L判シート・原寸PDF・AirPrintまで端末内で完結。',
    whatsNew: `• 3秒・5秒セルフタイマーと緑枠キープの自動撮影モードを追加。
• 自動水平補正、髪まわりの色フチを抑えた背景合成、結果画面での構図微調整と規格チェックリストを追加。
• 日本パスポート（35×45mm）および独・仏・伊・NZ・マレーシアを追加し全30規格に拡大。px カスタムサイズと最近使った規格にも対応。
• プリントシートに L判（89×127mm）、原寸 PDF 共有、AirPrint 直接印刷を追加。`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'ko': {
    description: `FreeID Photo는 아이폰에서 몇 초 만에 규격에 맞는 여권, 비자, 증명사진을 만들어 주는 온디바이스 앱입니다 — 워터마크 없음, 회원가입 없음, 서버 업로드 없음.

• 17개 국가/지역 30종 공식 규격 지원(대한민국 여권, 일본 여권/비자/이력서, 미국·영국·독일·프랑스·이탈리아·호주·뉴질랜드·말레이시아·중국 등) 및 mm/px 사용자 지정 크기·최대 KB 설정 지원.
• 3초/5초 셀프 타이머 및 정렬 시 자동 촬영 모드로 혼자서도 간편하게 촬영.
• 자동 수평 보정, 머리카락 경계 번짐을 줄인 깔끔한 배경 교체, 결과 화면 구도 미세 조정 및 규격 자가 점검 리스트 제공.
• 4×6·L판(89×127mm)·5×7·A4 인화용 시트, 실제 크기 PDF 내보내기 및 AirPrint 바로 인쇄 지원.`,
    keywords: '증명사진,여권사진,비자사진,반명함,이력서사진,운전면허,신분증사진,배경제거,흰색배경,인화시트',
    promotionalText: '30종 글로벌 여권·비자·증명사진 규격 지원. 셀프 타이머, 구도 미세 조정, 실제 크기 PDF 및 AirPrint 지원.',
    whatsNew: `• 혼자 촬영하기 편한 3초/5초 셀프 타이머 및 자동 촬영 모드 추가.
• 자동 수평 보정, 깔끔해진 머리카락 경계 배경 합성, 결과 화면 구도 미세 조정 및 규격 체크리스트 추가.
• 일본·독일·프랑스·이탈리아·뉴질랜드·말레이시아 여권을 추가해 총 30종 규격으로 확대, px 사용자 지정 및 최근 사용 목록 지원.
• L판(89×127mm) 용지, 실제 크기 PDF 공유 및 AirPrint 바로 인쇄 추가.`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'fr-FR': {
    description: `FreeID Photo crée une photo d'identité, de passeport ou de visa conforme en quelques secondes sur votre iPhone — sans filigrane, sans compte et sans aucun envoi sur un serveur.

• 30 formats officiels dans 17 pays et régions (France passeport/CNI 35×45 mm, Allemagne, Italie, Schengen, États-Unis, Royaume-Uni, Canada, Australie, Japon, Corée, Chine, etc.), plus tailles personnalisées en mm ou pixels (px) et limite en Ko.
• Retardateur 3 s / 5 s et déclenchement automatique dès que le visage est bien aligné.
• Redressement automatique de l'horizon, détourage plus propre sans halo coloré, ajustement fin du cadrage et liste de contrôle détaillée sur l'écran résultat.
• Planches d'impression 10×15 cm (4×6"), format L (89×127 mm), 5×7" et A4, export PDF taille réelle 1:1 et impression directe AirPrint.`,
    keywords: 'photo identité,passeport,visa,schengen,35x45,permis,biométrique,fond blanc,planche photo,airprint',
    promotionalText: "Photos d'identité 100 % sur l'appareil — 30 formats officiels dont France 35×45, retardateur, PDF 1:1 et AirPrint.",
    whatsNew: `• Ajout du retardateur (3 s / 5 s) et du mode de capture automatique.
• Redressement automatique, détourage amélioré sans halo, ajustement fin du cadrage et liste de contrôle détaillée.
• 30 formats officiels dans 17 pays (ajout France, Allemagne, Italie, Japon, Nouvelle-Zélande et Malaisie), tailles en pixels (px) et formats récents.
• Planches d'impression : format L (89×127 mm), export PDF 1:1 et impression AirPrint.`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'de-DE': {
    description: `FreeID Photo erstellt in Sekunden ein biometrisches Passfoto, Visumfoto oder Bewerbungsfoto direkt auf Ihrem iPhone — ohne Wasserzeichen, ohne Konto und ohne Cloud-Upload.

• 30 offizielle Formate aus 17 Ländern & Regionen (Deutschland Reisepass/Ausweis 35×45 mm, Frankreich, Italien, Schengen, USA, Großbritannien, Kanada, Australien, Japan, Südkorea, China u. a.) sowie eigene mm-/Pixel-Maße und maximale KB-Größe.
• 3 s / 5 s Selbstauslöser und automatische Auslösung bei optimaler Ausrichtung.
• Automatische Horizont-Begradigung, sauberere Haarkanten beim Hintergrundwechsel, Ausschnitt-Feinjustierung und detaillierter Prüfbericht.
• Druckbögen in 10×15 cm (4×6"), L-Format (89×127 mm), 5×7" und A4, maßstabsgetreuer PDF-Export und direkter AirPrint-Druck.`,
    keywords: 'passfoto,biometrisch,ausweis,reisepass,visum,35x45,bewerbungsfoto,führerschein,airprint,pdf',
    promotionalText: 'Biometrische Passfotos lokal auf dem iPhone — 30 Formate inkl. Deutschland 35×45, Selbstauslöser, PDF 1:1 & AirPrint.',
    whatsNew: `• Neu: 3 s / 5 s Selbstauslöser und automatische Aufnahme bei richtiger Ausrichtung.
• Automatische Begradigung, sauberere Kanten beim Hintergrundwechsel, Ausschnitt-Feinjustierung und ausklappbarer Prüfbericht.
• Auf 30 Formate aus 17 Ländern erweitert (inkl. Deutschland, Frankreich, Italien, Japan, Neuseeland & Malaysia) plus Pixel-Größen und Zuletzt verwendet.
• Druckbogen-Upgrade: L-Format (89×127 mm), maßstabsgetreuer PDF-Export und AirPrint.`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'it': {
    description: `FreeID Photo crea in pochi secondi una foto tessera, passaporto o visto conforme direttamente sul tuo iPhone — senza filigrana, senza registrazione e senza caricare nulla online.

• 30 formati ufficiali per 17 paesi e regioni (Italia passaporto/CIE 35×45 mm, Francia, Germania, Schengen, Stati Uniti, Regno Unito, Canada, Australia, Giappone, Corea, Cina e altri), oltre a misure personalizzate in mm o pixel (px) e limite in KB.
• Autoscatto 3 s / 5 s e scatto automatico quando il viso è allineato.
• Raddrizzamento automatico, scontorno capelli più pulito senza aloni, regolazione fine dell'inquadratura e controllo conformità dettagliato.
• Fogli di stampa 10×15 cm (4×6"), formato L (89×127 mm), 5×7" e A4, esportazione PDF in scala 1:1 e stampa diretta con AirPrint.`,
    keywords: 'foto tessera,passaporto,visto,carta identità,patente,biometrica,35x45,sfondo bianco,airprint',
    promotionalText: 'Foto tessera e passaporto sul dispositivo — 30 formati ufficiali incluso Italia 35×45, autoscatto, PDF 1:1 e AirPrint.',
    whatsNew: `• Nuovi autoscatto (3 s / 5 s) e modalità scatto automatico.
• Raddrizzamento automatico, scontorno capelli migliorato, regolazione fine dell'inquadratura e checklist di conformità espandibile.
• 30 formati ufficiali in 17 paesi (aggiunti Italia, Francia, Germania, Giappone, Nuova Zelanda e Malesia), dimensioni in pixel (px) e formati recenti.
• Fogli di stampa: formato L (89×127 mm), esportazione PDF 1:1 e stampa diretta AirPrint.`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
};

// App / version-level fields.
export const appFields = {
  primaryCategory: 'PHOTO_AND_VIDEO',
  secondaryCategory: 'UTILITIES',
  contentRightsDeclaration: 'DOES_NOT_USE_THIRD_PARTY_CONTENT',
  copyright: '2026 doaipm',
  releaseType: 'AFTER_APPROVAL', // auto-publish once approved
};

// App Review contact (Apple uses it only if they need to reach you during review).
// Kept out of source (public repo) — set ASC_CONTACT_* in your env before a release.
export const reviewContact = {
  contactFirstName: process.env.ASC_CONTACT_FIRST || 'Xiangdong',
  contactLastName:  process.env.ASC_CONTACT_LAST  || 'Li',
  contactPhone:     process.env.ASC_CONTACT_PHONE || '',
  contactEmail:     process.env.ASC_CONTACT_EMAIL || '',
  demoAccountRequired: false,
};

// Age rating → 4+ (everything none/false). Apple's schema requires ALL these keys.
export const ageRating = {
  alcoholTobaccoOrDrugUseOrReferences: 'NONE', contests: 'NONE', gamblingSimulated: 'NONE',
  horrorOrFearThemes: 'NONE', matureOrSuggestiveThemes: 'NONE', medicalOrTreatmentInformation: 'NONE',
  profanityOrCrudeHumor: 'NONE', sexualContentGraphicAndNudity: 'NONE', sexualContentOrNudity: 'NONE',
  violenceCartoonOrFantasy: 'NONE', violenceRealistic: 'NONE', violenceRealisticProlongedGraphicOrSadistic: 'NONE',
  gunsOrOtherWeapons: 'NONE',
  gambling: false, unrestrictedWebAccess: false, advertising: false, lootBox: false,
  userGeneratedContent: false, ageAssurance: false, healthOrWellnessTopics: false,
  messagingAndChat: false, parentalControls: false,
  socialMedia: false, socialMediaAgeRestricted: false,
};

// Screenshots: 6.9" (1290x2796) marketing images per locale, generated by screenshots.swift.
export const screenshots = {
  displayType: 'APP_IPHONE_67',
  dir: new URL('./screenshots/', import.meta.url).pathname,
  locales: {
    'en-US':   ['ss_en_1.png',     'ss_en_2.png',     'ss_en_3.png'],
    'zh-Hans': ['ss_zh_1.png',     'ss_zh_2.png',     'ss_zh_3.png'],
    'zh-Hant': ['ss_zhtw_1.png',   'ss_zhtw_2.png',   'ss_zhtw_3.png'],
    'ja':      ['ss_ja_1.png',     'ss_ja_2.png',     'ss_ja_3.png'],
    'ko':      ['ss_ko_1.png',     'ss_ko_2.png',     'ss_ko_3.png'],
    'fr-FR':   ['ss_fr_1.png',     'ss_fr_2.png',     'ss_fr_3.png'],
    'de-DE':   ['ss_de_1.png',     'ss_de_2.png',     'ss_de_3.png'],
    'it':      ['ss_it_1.png',     'ss_it_2.png',     'ss_it_3.png'],
  },
};
