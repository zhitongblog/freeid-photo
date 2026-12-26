// All App Store metadata for FreeID Photo, in one editable place.
// release.mjs applies this every run, so a brand-new version inherits it too.
// App Store locale codes (12):
//   en-US, zh-Hans, zh-Hant, ja, ko, fr-FR, de-DE, it, es-MX, es-ES, nl-NL, pt-BR.
//
// ASO strategy:
// - Apple indexes individual tokens across Title + Subtitle + Keywords without boosting duplicates.
// - Never repeat words between Title, Subtitle, and Keywords in the same locale.
// - Adding es-MX unlocks FREE secondary keyword indexing inside the US App Store!
// - Guideline 2.3.7: describe what the app does; never put price claims ("free") in subtitle/keywords.
// - Every locale listed in `appInfoLocalizations` MUST also have a matching entry in `versionLocalizations`.

export const appInfoLocalizations = {
  'en-US':   { name: 'FreeID Photo: Passport & ID',    subtitle: 'Visa, Biometric & 2x2 Maker',    privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'zh-Hans': { name: 'FreeID 证件照 · 护照签证照',     subtitle: '本地处理不上传 · 打印排版',       privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'zh-Hant': { name: 'FreeID 證件照 · 護照簽證照',     subtitle: '本機處理不上傳 · 列印排版',       privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'ja':      { name: 'FreeID 証明写真・パスポート',     subtitle: '履歴書・就活・端末内で作成',      privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'ko':      { name: 'FreeID 증명사진 · 여권 비자',     subtitle: '기기 내 처리 · 인화 시트 제작',   privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'fr-FR':   { name: 'FreeID Photo Passeport & ID',    subtitle: 'Visa, biométrique & hors ligne', privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'de-DE':   { name: 'FreeID Passfoto & Ausweis',      subtitle: 'Biometrisch & Visum auf Gerät',  privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'it':      { name: 'FreeID Foto Tessera & Visto',    subtitle: 'Passaporto biometrico offline',  privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'es-MX':   { name: 'FreeID Foto Pasaporte & Visa',   subtitle: 'Cédula, ID biométrica offline',  privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'es-ES':   { name: 'FreeID Foto Carnet & DNI',       subtitle: 'Pasaporte, visado biométrico',   privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'nl-NL':   { name: 'FreeID Pasfoto & Visum',         subtitle: 'Biometrisch op je apparaat',     privacyPolicyUrl: 'https://doaipm.com/privacy' },
  'pt-BR':   { name: 'FreeID Foto 3x4 & Passaporte',   subtitle: 'Visto, biométrica e offline',    privacyPolicyUrl: 'https://doaipm.com/privacy' },
};

// Version localizations: description (≤4000), keywords (≤100 chars), promotionalText (≤170),
// support/marketing URL, and whatsNew (release notes — required for updates).
export const versionLocalizations = {
  'en-US': {
    description: `FreeID Photo makes a compliant passport, visa, or ID photo on your iPhone in seconds — no watermark, no account, nothing uploaded.

• 36 official specs across 19+ countries & regions (US, UK, Germany, France, Italy, Spain, Netherlands, Schengen, Canada, Australia, New Zealand, Japan, South Korea, China, Hong Kong, Taiwan, Singapore, Malaysia, Thailand, India) plus custom mm/px sizes & exact KB target cap presets.
• Zero-AI-Edits trust badge: strict passport specs lock output to pure crop with no retouching or background edits. Verify requirements with a shareable compliance summary and spec verification dates.
• Hands-free & assisted shooting: 3s / 5s self-timer, auto-capture when aligned, live visual alerts (glare, shadow, tilt, lighting), and an Assist mode with high-contrast guides & voice coaching.
• Multi-spec batch export: generate and export multiple document specs from a single shot in one go, plus studio-clean framing fine-tuning and background replacement (white / blue / red) where allowed.
• Enhanced print sheets: 4×6", L-size (89×127mm), 5×7", and A4 with solid, dashed, or no cut guides, adjustable spacing, optional spec memo labels, true-size 1:1 PDF export, and direct AirPrint.
• Recent originals stay locally on your device — re-export any previous shot into a new spec with one tap.
• Optional Supporter badge: every feature is 100% available with no ads or paywall. A completely optional one-time tip is available solely to support development and lights up a Supporter badge — no features are gated.

Everything runs 100% on-device. Nothing is uploaded.`,
    keywords: 'ds160,green,card,schengen,uk,35x45,4x6,offline,background,remover,checker,size,print,sheet,airprint',
    promotionalText: '36 global specs across 19+ regions: Zero-AI-Edits badge, batch export, KB presets, Assist mode, enhanced print sheets & AirPrint. 100% on-device.',
    whatsNew: `• Expanded to 36 official specs across 19+ countries/regions: added Spain, Netherlands, Thailand visa, South Korea visa, Singapore visa & China CET-4/6.
• Zero-AI-Edits trust badge for strict passport specs, spec verification dates & shareable compliance summary.
• Multi-spec batch export from a single photo + exact KB target cap presets.
• Enhanced print sheets: solid / dashed / none cut guides, spacing control & optional spec memo label.
• Assist mode & live visual alerts for lens glare, shadow, tilt & lighting.
• Added a 100% optional Supporter badge tip jar (zero gated features — everything remains fully available).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'zh-Hans': {
    description: `FreeID Photo 在 iPhone 上几秒做好一张合规的证件照、护照或考试报名照 —— 无水印、无需注册、全程本地不上传。

• 覆盖 19+ 个国家/地区共 36 种官方规格（新增西班牙/荷兰护照、泰国/韩国/新加坡签证、大学英语四六级报名照，以及一寸/二寸、身份证、驾驶证、社保卡、公考/教资、学信网、港澳台通行证、美/英/德/法/意/日/韩/新/马/申根等），支持自定义 mm/px 尺寸与精确 KB 上限预设。
• 零 AI 修饰信任徽章：严格护照规格锁定纯裁剪原图输出，绝不美颜或篡改背景；结果页支持分享合规自检报告并展示规格核验日期。
• 多规格批量导出：一张照片一次勾选多个规格批量生成导出；允许换底的证件支持发丝去色边换底（白/蓝/红）、构图微调与自然亮度/肤质调节。
• 辅助拍摄与实时提醒：新增辅助拍摄模式（高对比框 + 语音提示 + 大图标），以及反光、阴影、歪头、光线实时视觉提醒；保留 3s/5s 倒计时与自动抓拍。
• 打印排版升级：支持 4×6 寸、L 判（89×127mm）、5×7 寸、A4 相纸，新增实线/虚线/无裁切线、照片间距调节与规格备注打印，支持 1:1 物理尺寸 PDF 与 AirPrint 直打。
• 本地历史原片夹：原片仅存本机，随时一键换规格重导出。
• 自愿支持者徽章：所有功能 100% 完整可用，无广告无付费墙；新增完全自愿的一次性打赏，仅用于支持持续维护并点亮徽章，不解锁任何隐藏功能。

全部在设备本地完成，不上传任何照片数据。`,
    keywords: '一寸,二寸,身份证,驾驶证,社保卡,四六级,学信网,考研,教资,公考,港澳通行证,白底,蓝底,红底,换底色,批量,压缩KB,相纸',
    promotionalText: '36 种官方规格覆盖 19+ 地区，新增零 AI 修饰徽章、多规格批量导出、KB 上限预设、辅助拍摄与打印裁切线自定义，全程本地不上传。',
    whatsNew: `• 规格扩充至 19+ 国家/地区共 36 种：新增西班牙护照、荷兰护照、泰国签证、韩国签证、新加坡签证及大学英语四六级。
• 新增「零 AI 修饰」合规徽章、规格核验日期与可分享的合规自检报告。
• 新增多规格批量导出与文件大小 KB 上限预设。
• 打印排版升级：支持实线/虚线/无裁切线、照片间距调节及打印规格备注。
• 新增辅助拍摄模式与反光、阴影、歪头、光线实时提醒。
• 新增完全自愿的「支持者」徽章打赏入口（不赞助也不影响任何功能）。`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'zh-Hant': {
    description: `FreeID Photo 在 iPhone 上幾秒鐘製作合規的證件照、護照或簽證照片 —— 無浮水印、免註冊、全程本機處理不上傳。

• 內建 19+ 個國家/地區共 36 種官方規格（新增西班牙/荷蘭護照、泰國/韓國/新加坡簽證、CET 四六級，以及台灣護照/入台證、香港護照/回鄉證、美/英/德/法/義/日/韓/紐/馬/申根等），支援自訂 mm/px 尺寸與精確 KB 上限預設。
• 零 AI 修飾信任徽章：嚴格護照規格鎖定純裁切原圖輸出，不美顏、不竄改背景；提供規格核驗日期與可分享的合規檢查報告。
• 多規格批次匯出：一張照片同時勾選多個規格批次產生匯出；支援髮絲去色邊換底（白/藍/紅）、構圖微調與本機歷史原片夾。
• 輔助拍攝與即時提醒：新增高對比輔助拍攝模式與鏡片反光、陰影、歪頭、光線即時視覺提醒，搭配 3s/5s 倒數自拍與自動抓拍。
• 列印排版升級：支援 4×6、L 判、5×7 與 A4 相紙，新增實線/虛線/無裁切線、照片間距與規格備註，支援 1:1 PDF 匯出及 AirPrint 直接列印。
• 自願支持者徽章：所有功能完整可用，無廣告無付費牆；提供完全自願的一次性支持並點亮徽章，不包含任何解鎖限制。

所有運算均在您的裝置上離線完成，絕不上傳任何照片。`,
    keywords: '大頭照,一吋,二吋,身分證,健保卡,駕照,台胞證,回鄉證,入台證,去背,白底,藍底,批次,超商列印,壓縮KB',
    promotionalText: '36 種官方規格涵蓋 19+ 地區，支援零 AI 修飾徽章、多規格批次匯出、KB 上限預設、輔助拍攝與 AirPrint，100% 本機離線。',
    whatsNew: `• 擴充至 19+ 地區共 36 種官方規格：新增西班牙護照、荷蘭護照、泰國簽證、韓國簽證、新加坡簽證與 CET 四六級。
• 新增「零 AI 修飾」信任徽章、規格核驗日期與可分享的合規報告。
• 新增多規格批次匯出與檔案大小 KB 上限預設。
• 列印排版升級：支援實線/虛線/無裁切線、照片間距與規格備註。
• 新增輔助拍攝模式及反光、陰影、歪頭、光線即時提醒。
• 新增完全自願的「支持者」徽章贊助選項（不影響任何功能）。`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'ja': {
    description: `FreeID Photo は、パスポート・ビザ・履歴書・在留カードなどの証明写真を iPhone だけで数秒で作成できるアプリです。透かしなし、アカウント登録不要、サーバーへのアップロードも一切ありません。

• 19以上の国と地域・36種類の公式規格に対応（スペイン・オランダのパスポート、タイ・韓国・シンガポールのビザ、中国CET試験を追加。日本パスポート 35×45mm・履歴書/在留カード 30×40mm・米国・英国・独・仏・伊・台湾・香港など）。mm/px カスタムサイズと正確な KB 上限プリセットにも対応。
• AI加工なし信頼バッジ：厳格なパスポート規格は純粋なトリミングのみで出力。規格確認日の表示と、適合チェック結果の共有に対応。
• 複数規格を一括出力：1 枚の写真から複数の規格をまとめて生成・書き出し可能。
• アシスト撮影＆リアルタイム通知：高コントラスト枠と音声案内によるアシストモード、レンズ反射・陰影・傾き・明るさの視覚アラートを搭載。
• プリントシート強化：L判（89×127mm）・4×6・5×7・A4 にてカット線（実線/破線/なし）、余白間隔、規格メモ印字に対応。原寸 PDF 出力・AirPrint 直接印刷も搭載。
• 任意のサポーターバッジ：すべての機能は広告なし・課金壁なしで利用できます。開発を応援したい方向けに完全任意の買い切りサポーターバッジを用意していますが、機能の制限は一切ありません。`,
    keywords: 'ビザ,マイナンバー,運転免許,在留カード,L判,コンビニ,印刷,背景,白,リサイズ,一括出力,容量,pdf,30x40,35x45',
    promotionalText: '19+地域・36規格対応。AI加工なしバッジ、複数規格一括出力、KB上限、アシスト撮影、強化版L判シート＆AirPrintまで端末内で完結。',
    whatsNew: `• 19+の国と地域・36規格に拡大：スペイン・オランダのパスポート、タイ・韓国・シンガポールのビザ、CET試験を追加。
• 厳格規格向け「AI加工なし」信頼バッジ、規格確認日表示、適合チェック結果の共有を追加。
• 1枚の写真から複数規格を一括出力する機能と KB 上限プリセットを追加。
• プリントシートを強化：カット線（実線/破線/なし）、写真間隔、規格メモ印字に対応。
• アシスト撮影モードと反射・陰影・傾き・明るさのリアルタイム警告を追加。
• 完全任意の「サポーター」バッジ応援枠を追加（機能制限はありません）。`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'ko': {
    description: `FreeID Photo는 아이폰에서 몇 초 만에 규격에 맞는 여권, 비자, 증명사진을 만들어 주는 온디바이스 앱입니다 — 워터마크 없음, 회원가입 없음, 서버 업로드 없음.

• 19개 이상 국가/지역 36종 공식 규격 지원(스페인·네덜란드 여권, 태국·한국·싱가포르 비자, 중국 CET 추가. 대한민국 여권, 일본 여권/비자/이력서, 미국·영국·독일·프랑스·이탈리아·호주·중국 등) 및 mm/px 사용자 지정 크기·KB 상한 프리셋 지원.
• AI 보정 없음 신뢰 배지: 엄격한 여권 규격은 보정이나 배경 변경 없이 순수 자르기로만 출력합니다. 규격 확인일 표시 및 규격 점검 요약 공유 지원.
• 다중 규격 일괄 내보내기: 한 장의 사진으로 여러 규격을 선택해 한 번에 생성하고 내보낼 수 있습니다.
• 보조 촬영 및 실시간 알림: 고대비 가이드·음성 안내의 보조 촬영 모드와 빛 반사·그림자·기울어짐·조명 실시간 알림 제공.
• 인화용 시트 업그레이드: 4×6·L판(89×127mm)·5×7·A4에서 실선/점선/없음 재단선, 사진 간격, 규격 메모 인쇄 지원 및 실제 크기 PDF·AirPrint 바로 인쇄.
• 자발적 서포터 배지: 모든 기능은 광고나 결제 장벽 없이 사용 가능합니다. 100% 선택 사항인 1회성 후원으로 서포터 배지를 켤 수 있으며 잠긴 기능은 전혀 없습니다.`,
    keywords: '반명함,이력서,운전면허,주민등록,취업,배경,흰색,용량,크기,일괄,편의점,출력,pdf,35x45,4x6',
    promotionalText: '19+ 지역 36종 규격 지원. AI 보정 없음 배지, 다중 규격 일괄 내보내기, KB 프리셋, 보조 촬영, 업그레이드된 인화 시트 & AirPrint.',
    whatsNew: `• 19+ 국가/지역 총 36종 공식 규격으로 확대: 스페인·네덜란드 여권, 태국·한국·싱가포르 비자, CET 추가.
• 엄격한 여권 규격용 'AI 보정 없음' 신뢰 배지, 규격 확인일 및 점검 요약 공유 추가.
• 한 장으로 여러 규격을 생성하는 일괄 내보내기 및 KB 상한 프리셋 추가.
• 인화 시트 개선: 실선/점선/없음 재단선, 사진 간격 조절, 규격 메모 인쇄 지원.
• 보조 촬영 모드 및 빛 반사·그림자·기울어짐·조명 실시간 알림 추가.
• 100% 선택 사항인 자발적 서포터 배지 후원 추가(잠긴 기능 없음).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'fr-FR': {
    description: `FreeID Photo crée une photo d'identité, de passeport ou de visa conforme en quelques secondes sur votre iPhone — sans filigrane, sans compte et sans aucun envoi sur un serveur.

• 36 formats officiels dans 19+ pays et régions (ajout Espagne, Pays-Bas, visas Thaïlande, Corée du Sud et Singapour, examen CET ; plus France 35×45 mm, Allemagne, Italie, Schengen, États-Unis, Royaume-Uni, Canada, Australie, Japon, etc.), tailles en mm/px et préréglages de poids maximal en Ko.
• Badge « Zéro retouche IA » : les passeports stricts verrouillent l'export au recadrage pur sans retouche ni changement de fond. Date de vérification des formats et bilan de conformité partageable.
• Export par lot multi-formats : générez et exportez plusieurs formats à partir d'une seule photo en un geste.
• Mode assisté et alertes visuelles : guide contrasté, guidage vocal et alertes en direct (reflets, ombre, inclinaison, éclairage), en plus du retardateur 3 s / 5 s et du déclenchement auto.
• Planches d'impression améliorées : 10×15 cm (4×6"), format L (89×127 mm), 5×7" et A4 avec repères pleins, pointillés ou sans repères, espacement réglable, note de format, export PDF 1:1 et AirPrint.
• Badge Supporter facultatif : toutes les fonctions sont accessibles sans pub ni paywall. Un don unique 100 % optionnel active simplement le badge Supporter, sans aucune fonction bloquée.`,
    keywords: 'identité,cni,permis,titre,séjour,schengen,fond,blanc,35x45,recadrage,lot,planche,airprint,pdf',
    promotionalText: "36 formats dans 19+ pays : badge Zéro retouche IA, export par lot, limite Ko, mode assisté, planches photo améliorées et AirPrint.",
    whatsNew: `• 36 formats officiels dans 19+ pays/régions : ajout Espagne, Pays-Bas, visas Thaïlande/Corée/Singapour et CET.
• Badge « Zéro retouche IA » pour les formats stricts, date de vérification et bilan de conformité partageable.
• Export par lot multi-formats et préréglages de poids maximal en Ko.
• Planches photo améliorées : repères pleins / pointillés / aucun, espacement et note de format.
• Mode assisté et alertes visuelles (reflet, ombre, inclinaison, éclairage).
• Ajout d'un badge Supporter 100 % facultatif (aucune fonction verrouillée).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'de-DE': {
    description: `FreeID Photo erstellt in Sekunden ein biometrisches Passfoto, Visumfoto oder Bewerbungsfoto direkt auf Ihrem iPhone — ohne Wasserzeichen, ohne Konto und ohne Cloud-Upload.

• 36 offizielle Formate aus 19+ Ländern & Regionen (neu: Spanien, Niederlande, Visa für Thailand, Südkorea & Singapur, CET; dazu Deutschland 35×45 mm, Frankreich, Italien, Schengen, USA, UK, Kanada, Australien, Japan u. a.) sowie eigene mm-/Pixel-Maße und genaue KB-Presets.
• „Ohne KI-Retusche“-Vertrauensabzeichen: strenge Passformate sperren den Export auf reinen Zuschnitt ohne Retusche oder Hintergrundwechsel. Prüfdatum und teilbarer Prüfbericht inklusive.
• Stapel-Export für mehrere Formate: aus einem einzigen Foto mehrere Dokumentformate auf einmal erzeugen und exportieren.
• Assistenzmodus & Live-Hinweise: kontrastreicher Rahmen, Sprachführung und Live-Warnungen bei Brillenreflexion, Schatten, Schieflage oder Licht. Plus 3 s / 5 s Selbstauslöser & Auto-Auslöser.
• Erweiterte Druckbögen: 10×15 cm (4×6"), L-Format (89×127 mm), 5×7" und A4 mit durchgehenden, gestrichelten oder keinen Schnittmarken, einstellbarem Abstand, optionalem Format-Hinweis, 1:1-PDF und AirPrint.
• Freiwilliges Unterstützer-Abzeichen: alle Funktionen sind ohne Werbung oder Paywall nutzbar. Ein 100 % optionaler Einmal-Tipp aktiviert nur das Abzeichen — nichts ist gesperrt.`,
    keywords: 'reisepass,bewerbungsfoto,führerschein,hintergrund,35x45,stapel,schnittmarken,drucken,airprint,pdf',
    promotionalText: '36 Formate aus 19+ Regionen: Ohne-KI-Retusche-Badge, Stapel-Export, KB-Presets, Assistenzmodus, Druckbögen mit Schnittmarken & AirPrint.',
    whatsNew: `• Auf 36 Formate aus 19+ Ländern erweitert: Spanien, Niederlande, Visa Thailand/Südkorea/Singapur & CET.
• „Ohne KI-Retusche“-Abzeichen für strenge Formate, Prüfdatum & teilbarer Prüfbericht.
• Stapel-Export für mehrere Formate & genaue KB-Dateigrößen-Presets.
• Druckbögen verbessert: durchgehende / gestrichelte / keine Schnittmarken, Abstand & Format-Hinweis.
• Assistenzmodus & Live-Hinweise zu Reflexion, Schatten, Neigung & Licht.
• 100 % freiwilliges Unterstützer-Abzeichen hinzugefügt (keine gesperrten Funktionen).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  'it': {
    description: `FreeID Photo crea in pochi secondi una foto tessera, passaporto o visto conforme direttamente sul tuo iPhone — senza filigrana, senza registrazione e senza caricare nulla online.

• 36 formati ufficiali per 19+ paesi e regioni (aggiunti Spagna, Paesi Bassi, visti Thailandia, Corea del Sud e Singapore, esame CET; oltre a Italia 35×45 mm, Francia, Germania, Schengen, USA, Regno Unito, Canada, Australia, Giappone e altri), misure mm/px personalizzate e preset limite KB.
• Badge «Zero ritocchi IA»: i passaporti severi bloccano l'esportazione al solo ritaglio senza ritocchi né cambi sfondo. Data di verifica del formato e riepilogo conformità condivisibile.
• Esportazione multipla: seleziona più formati ed esportali insieme partendo da una sola foto.
• Modalità assistita e avvisi live: guida ad alto contrasto, voce e avvisi visivi in tempo reale per riflessi, ombre, inclinazione e luce, insieme ad autoscatto 3 s / 5 s e scatto automatico.
• Fogli di stampa potenziati: 10×15 cm (4×6"), formato L (89×127 mm), 5×7" e A4 con linee di taglio continue, tratteggiate o assenti, spaziatura regolabile, nota formato, PDF 1:1 e AirPrint.
• Badge Supporter facoltativo: tutte le funzioni sono disponibili senza pubblicità né paywall. Un supporto una tantum 100% opzionale attiva solo il badge, senza bloccare alcuna funzione.`,
    keywords: 'cie,carta,identità,patente,permesso,soggiorno,sfondo,bianco,35x45,10x15,stampa,ritaglio,airprint',
    promotionalText: '36 formati in 19+ paesi: badge Zero ritocchi IA, esportazione multipla, preset KB, modalità assistita, stampa potenziata e AirPrint.',
    whatsNew: `• 36 formati ufficiali in 19+ paesi/regioni: aggiunti Spagna, Paesi Bassi, visti Thailandia/Corea/Singapore e CET.
• Badge «Zero ritocchi IA» per i formati severi, data di verifica e riepilogo conformità condivisibile.
• Esportazione multipla da una sola foto e preset limite peso KB.
• Fogli di stampa migliorati: linee di taglio continue / tratteggiate / nessuna, spaziatura e nota formato.
• Modalità assistita e avvisi live per riflessi, ombre, inclinazione e luce.
• Aggiunto il badge Supporter 100% facoltativo (nessuna funzione bloccata).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  // High-ROI expansion #1: unlocks FREE secondary keyword indexing in the US App Store!
  'es-MX': {
    description: `FreeID Photo crea una foto de pasaporte, visa o identificación oficial en segundos desde tu iPhone — sin marca de agua, sin cuenta y sin subir nada a la nube.

• 36 formatos oficiales de 19+ países y regiones (EE. UU. 2×2", México/Latam con medidas personalizadas en mm o px, España, Países Bajos, Schengen, Canadá, Reino Unido, Japón, Corea, China y más) más límites exactos de KB.
• Sello «Sin retoques IA»: los pasaportes estrictos bloquean la salida al recorte puro sin editar el rostro ni el fondo. Incluye fecha de verificación y resumen de cumplimiento para compartir.
• Exportación por lotes: genera y exporta varios tamaños desde una sola foto.
• Modo asistido y alertas en vivo: guía de alto contraste, voz y avisos de reflejos, sombra, inclinación e iluminación, además de temporizador 3 s / 5 s y disparo automático.
• Hojas de impresión 4×6", L (89×127 mm), 5×7" y A4 con guías continuas, punteadas o sin guías, espaciado ajustable, nota del formato, PDF 1:1 y AirPrint.
• Insignia Supporter opcional: todas las funciones están disponibles sin anuncios ni muros de pago. Una propina única 100% opcional solo enciende la insignia.`,
    keywords: 'infantil,tamaño,credencial,ine,licencia,green,card,ds160,2x2,fondo,blanco,imprimir,recorte,pdf,lote',
    promotionalText: '36 formatos de 19+ países: sello Sin retoques IA, exportación por lotes, límite KB, modo asistido, hojas 4×6 y AirPrint 100% en tu iPhone.',
    whatsNew: `• 36 formatos oficiales en 19+ países: agregados España, Países Bajos, visas de Tailandia/Corea/Singapur y CET.
• Sello «Sin retoques IA», fecha de verificación y resumen de cumplimiento compartible.
• Exportación por lotes y presets de tamaño máximo en KB.
• Hojas de impresión mejoradas con guías continuas/punteadas, espaciado y nota del formato.
• Modo asistido y alertas en vivo de reflejos, sombra, inclinación e iluminación.
• Insignia Supporter 100% opcional (sin funciones bloqueadas).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  // High-ROI expansion #2: matches bundled es-passport.json
  'es-ES': {
    description: `FreeID Photo prepara en segundos una foto de carnet, DNI, pasaporte o visado conforme directamente en tu iPhone — sin marcas de agua, sin registro y 100% en el dispositivo.

• 36 formatos oficiales de 19+ países y regiones (España pasaporte/DNI 26×32 mm, Schengen, Francia, Alemania, Italia, Países Bajos, EE. UU., Reino Unido, Japón, Corea, China y más) con medidas personalizadas en mm/px y límite KB.
• Sello «Sin retoques IA»: los pasaportes estrictos mantienen el recorte puro sin alterar rasgos ni fondo. Incluye fecha de verificación y resumen de cumplimiento compartible.
• Exportación por lotes desde una sola foto, modo asistido con alertas en vivo (reflejos, sombra, inclinación, luz), temporizador 3 s / 5 s y disparo automático.
• Hojas de impresión 10×15 cm (4×6"), L, 5×7" y A4 con líneas de corte continuas/discontinuas, espaciado, PDF 1:1 y AirPrint.
• Insignia Supporter opcional: todas las funciones están disponibles sin anuncios ni suscripciones. Un apoyo único 100% opcional solo activa la insignia.`,
    keywords: 'nie,permiso,conducir,schengen,fondo,blanco,26x32,35x45,imprimir,plantilla,lote,offline,airprint',
    promotionalText: 'Fotos de carnet, DNI y 36 formatos oficiales: sello Sin retoques IA, exportación por lotes, límite KB, hojas de impresión y AirPrint.',
    whatsNew: `• 36 formatos oficiales: añadidos España (26×32 mm), Países Bajos, visados de Tailandia/Corea/Singapur y CET.
• Sello «Sin retoques IA», fecha de verificación y resumen de cumplimiento compartible.
• Exportación por lotes y presets de límite KB.
• Hojas de impresión con líneas de corte continuas/discontinuas, espaciado y nota.
• Modo asistido y alertas en vivo de reflejos, sombra, inclinación y luz.
• Insignia Supporter 100% opcional (sin funciones bloqueadas).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  // High-ROI expansion #3: matches bundled nl-passport.json
  'nl-NL': {
    description: `FreeID Photo maakt in seconden een goedgekeurde pasfoto of visumfoto op je iPhone — zonder watermerk, zonder account en zonder iets te uploaden.

• 36 officiële formaten uit 19+ landen en regio's (inclusief Nederland paspoort/ID 35×45 mm, Spanje, Duitsland, Frankrijk, Italië, Schengen, VS, VK, Canada, Japan en meer), plus eigen mm/px-maten en exacte KB-limieten.
• ‘Zonder AI-bewerking’-label: strenge paspoortformaten exporteren uitsluitend een zuivere uitsnede zonder retouche of achtergrondwijziging. Inclusief controledatum en deelbaar overzicht.
• Meerdere formaten tegelijk exporteren vanaf één foto, plus hulpmode met hoog contrast, spraakbegeleiding en live meldingen (reflectie, schaduw, scheefstand, licht).
• Printvellen voor 10×15 cm (4×6"), L-formaat, 5×7" en A4 met vaste/gestippelde/geen snijlijnen, tussenruimte, optionele notitie, 1:1-PDF en AirPrint.
• Optionele Supporter-badge: alle functies blijven zonder reclame of betaalmuur beschikbaar. Een volledig optionele eenmalige fooi activeert alleen de badge.`,
    keywords: 'paspoort,rijbewijs,id,kaart,schengen,achtergrond,35x45,printen,snijlijnen,batch,offline,airprint',
    promotionalText: '36 officiële formaten incl. NL 35×45 mm: Zonder AI-bewerking, batch-export, KB-limiet, hulpmode, printvellen & AirPrint. 100% lokaal.',
    whatsNew: `• Uitgebreid naar 36 formaten uit 19+ landen: o.a. Nederland, Spanje, visa Thailand/Zuid-Korea/Singapore en CET.
• ‘Zonder AI-bewerking’-label, controledatum en deelbaar overzicht.
• Meerdere formaten tegelijk exporteren en KB-limieten.
• Verbeterde printvellen met vaste/gestippelde snijlijnen, tussenruimte en notitie.
• Hulpmode en live meldingen voor reflectie, schaduw, scheefstand en licht.
• 100% optionele Supporter-badge toegevoegd (niets vergrendeld).`,
    supportUrl: 'https://doaipm.com', marketingUrl: 'https://doaipm.com',
  },
  // High-ROI expansion #4: Brazil (large iOS download market)
  'pt-BR': {
    description: `O FreeID Photo cria uma foto 3x4, de passaporte ou visto em segundos no seu iPhone — sem marca d'água, sem cadastro e sem enviar nada para a nuvem.

• 36 formatos oficiais de 19+ países e regiões (incluindo medidas personalizadas em mm ou px como 3×4 cm, passaportes de Espanha, Países Baixos, EUA 2×2", Schengen, Canadá, Reino Unido, Japão, Coreia, China e mais) e presets de limite em KB.
• Selo «Sem retoque de IA»: formatos rígidos bloqueiam a saída para recorte puro sem alterar rosto ou fundo. Inclui data de verificação e resumo de conformidade compartilhável.
• Exportação em lote: gere vários formatos a partir de uma única foto.
• Modo assistido e alertas ao vivo (reflexo, sombra, inclinação, iluminação), além de timer de 3 s / 5 s e disparo automático.
• Folhas de impressão 10×15 cm (4×6"), L, 5×7" e A4 com linhas de corte contínuas/tracejadas, espaçamento, nota do formato, PDF 1:1 e AirPrint.
• Selo Supporter opcional: todos os recursos ficam disponíveis sem anúncios ou paywall. Uma gorjeta única 100% opcional apenas ativa o selo.`,
    keywords: 'documento,rg,cnh,2x2,35x45,fundo,branco,imprimir,folha,corte,lote,tamanho,kb,airprint,pdf',
    promotionalText: 'Fotos 3x4 e 36 formatos oficiais: selo Sem retoque de IA, exportação em lote, limite KB, modo assistido, folhas 10×15 e AirPrint.',
    whatsNew: `• 36 formatos oficiais em 19+ países: adicionados Espanha, Países Baixos, vistos Tailândia/Coreia/Singapura e CET.
• Selo «Sem retoque de IA», data de verificação e resumo compartilhável.
• Exportação em lote e presets de limite KB.
• Folhas de impressão com linhas contínuas/tracejadas, espaçamento e nota.
• Modo assistido e alertas ao vivo de reflexo, sombra, inclinação e luz.
• Selo Supporter 100% opcional (nenhum recurso bloqueado).`,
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
// New locales (es-MX, es-ES, nl-NL, pt-BR) inherit primary-language screenshots until localized PNGs are added.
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
