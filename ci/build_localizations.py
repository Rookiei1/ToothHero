#!/usr/bin/env python3
"""Generates 9-language Localizable.xcstrings and InfoPlist.xcstrings for ToothHero."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP_DIR = ROOT / "ToothHero"
LOCALES = ["en", "zh-Hans", "zh-Hant", "ja", "ko", "ar", "es", "fr", "de"]

# Compact table: key -> [en, zh-Hans, zh-Hant, ja, ko, ar, es, fr, de]
RAW_STRINGS = {
    # Tabs & Common
    "tab.clinic": [
        "Clinic", "动物诊所", "動物診所", "クリニック", "동물 치과", "العيادة", "Clínica", "Clinique", "Klinik"
    ],
    "tab.encyclopedia": [
        "Tooth Lab", "护牙百科", "護牙百科", "歯の図鑑", "치아 백과", "مختبر الأسنان", "Enciclopedia", "Labo Dents", "Zahn-Labor"
    ],
    "tab.brush": [
        "2-Min Brush", "2分钟刷牙", "2分鐘刷牙", "2分みがき", "2분 양치", "تفريش دقيقتين", "Cepillado 2m", "Brossage 2m", "2-Min Putzen"
    ],
    "common.done": [
        "Done", "完成", "完成", "完了", "완료", "تم", "Listo", "Terminé", "Fertig"
    ],
    "common.cancel": [
        "Cancel", "取消", "取消", "キャンセル", "취소", "إلغاء", "Cancelar", "Annuler", "Abbrechen"
    ],

    # Lobby
    "lobby.title": [
        "ToothHero", "护牙小英雄", "護牙小英雄", "トゥースヒーロー", "치아 히어로", "بطل الأسنان", "ToothHero", "ToothHero", "ZahnHeld"
    ],
    "lobby.welcome_title": [
        "Junior Dentist Clinic", "欢迎来到动物护牙诊所", "歡迎來到動物護牙診所", "どうぶつ歯医者さん", "어린이 동물 치과", "عيادة طبيب الأسنان الصغير", "Clínica Dental Infantil", "Clinique des Petits Dentistes", "Kinder-Tier-Zahnklinik"
    ],
    "lobby.welcome_subtitle": [
        "Pick a friendly animal and help their teeth shine!", "选一位可爱小动物，用科学方法帮它保护牙齿吧！", "選一位可愛小動物，用科學方法幫牠保護牙齒吧！", "どうぶつを選んで、科学の力で歯をピカピカにしよう！", "귀여운 동물을 골라 과학적인 방법으로 치아를 지켜주세요!", "اختر حيواناً لطيفاً وساعد أسنانه على التألق بالعلم!", "¡Elige un animalito y haz brillar sus dientes con ciencia!", "Choisis un animal et fais briller ses dents avec la science !", "Wähle ein Tier und bring seine Zähne wissenschaftlich zum Strahlen!"
    ],
    "lobby.free_badge": [
        "Free", "免费", "免費", "無料", "무료", "مجاني", "Gratis", "Gratuit", "Gratis"
    ],
    "lobby.pro_badge": [
        "Full", "完整版", "完整版", "フル版", "전체판", "كامل", "Pro", "Complet", "Voll"
    ],
    "lobby.toggle_sound": [
        "Toggle Sound", "开关音效", "開關音效", "サウンド切替", "소리 켜기/끄기", "تبديل الصوت", "Activar o silenciar sonido", "Activer ou couper le son", "Ton umschalten"
    ],

    # Parental Gate & Paywall
    "parents.button": [
        "Parents", "家长区", "家長區", "保護者", "부모님", "للآباء", "Padres", "Parents", "Eltern"
    ],
    "parents.zone_title": [
        "For Grown-Ups", "家长中心与解锁", "家長中心與解鎖", "保護者メニュー", "보호자 공간", "قسم الوالدين", "Zona de Padres", "Espace Parents", "Elternbereich"
    ],
    "parents.support_link": [
        "Support & Science Guide", "支持与护牙科普说明", "支援與護牙科普說明", "サポートと解説", "지원 및 과학 안내", "الدعم والدليل العلمي", "Soporte y Guía Científica", "Support et Guide Scientifique", "Support & Wissenschafts-Guide"
    ],
    "parents.privacy_link": [
        "Privacy Policy (Zero Data Collected)", "隐私政策（纯离线零收集）", "隱私政策（純離線零收集）", "プライバシーポリシー（収集ゼロ）", "개인정보 처리방침 (수집 없음)", "سياسة الخصوصية (بدون جمع بيانات)", "Política de Privacidad (Cero Datos)", "Confidentialité (Aucune Donnée)", "Datenschutz (Keine Datensammlung)"
    ],
    "gate.title": [
        "Ask a Grown-Up", "请家长帮忙验证", "請家長幫忙驗證", "おとなの確認", "보호자 확인", "اطلب مساعدة أحد الوالدين", "Pregunta a un Adulto", "Demande à un Adulte", "Frag einen Erwachsenen"
    ],
    "gate.subtitle": [
        "Solve this quick math check to enter the Parents Zone.", "请完成下方简单乘法题，进入家长设置与解锁页面。", "請完成下方簡單乘法題，進入家長設定與解鎖頁面。", "保護者向けメニューを開くには簡単なかけ算に答えてください。", "보호자 공간으로 들어가려면 간단한 곱셈을 풀어주세요.", "حل مسألة الضرب البسيطة للدخول إلى قسم الوالدين.", "Resuelve esta multiplicación rápida para entrar a la zona de padres.", "Résous cette multiplication rapide pour ouvrir l'espace parents.", "Löse diese kurze Rechenaufgabe für den Elternbereich."
    ],
    "gate.answer_placeholder": [
        "Answer", "输入得数", "輸入得數", "答え", "정답", "الإجابة", "Respuesta", "Réponse", "Antwort"
    ],
    "gate.wrong_answer": [
        "Not quite! Try the new question.", "答案不对哦，请再试一题。", "答案不對喔，請再試一題。", "ちがいます。新しい問題に答えてね。", "틀렸어요! 새 문제를 풀어보세요.", "ليست صحيحة! جرّب المسألة الجديدة.", "¡Casi! Prueba la nueva operación.", "Pas tout à fait ! Essaie la nouvelle question.", "Nicht ganz! Versuch die neue Aufgabe."
    ],
    "gate.continue": [
        "Continue", "确认进入", "確認進入", "すすむ", "계속하기", "متابعة", "Continuar", "Continuer", "Weiter"
    ],
    "paywall.title": [
        "Unlock Full Animal Clinic", "解锁全部 8 位小动物病例", "解鎖全部 8 位小動物病例", "全8つのどうぶつ症例をアンロック", "8가지 동물 치과 케이스 전체 잠금 해제", "افتح جميع حالات العيادة الثماني", "Desbloquea Toda la Clínica", "Débloque Toute la Clinique", "Alle 8 Tierfälle freischalten"
    ],
    "paywall.subtitle": [
        "One-time family purchase. No subscriptions, no ads, 100% offline.", "一次买断永久畅玩，无订阅、无广告、全离线。", "一次買斷永久暢玩，無訂閱、無廣告、全離線。", "買い切り1回のみ。サブスクなし・広告なし・完全オフライン。", "1회 영구 구매. 구독 없음, 광고 없음, 100% 오프라인.", "شراء لمرة واحدة للعائلة. بدون اشتراكات، بدون إعلانات، بدون إنترنت.", "Pago único familiar. Sin suscripciones, sin anuncios, 100% offline.", "Achat unique familial. Sans abonnement, sans pub, 100% hors ligne.", "Einmaliger Familienkauf. Kein Abo, keine Werbung, 100 % offline."
    ],
    "paywall.feat_cases": [
        "All 8 scientific cases: tartar, six-year molars, shark teeth & X-ray", "解锁洗牙结石、六龄牙窝沟封闭、双排牙换牙、X光查龋等全部 8 关", "解鎖洗牙結石、六齡牙窩溝封閉、雙排牙換牙、X光查齲等全部 8 關", "歯石除去・6歳臼歯シーラント・乳歯交換・レントゲンまで全8ステージ", "치석 제거, 6세 어금니 실란트, 이중치, 엑스레이 등 8개 전체 단계", "جميع الحالات العلمية الثماني: الجير، أضراس الست سنوات، الأشعة وتبديل الأسنان", "Los 8 casos científicos: sarro, molares de 6 años, rayos X y recambio", "Les 8 cas scientifiques : tartre, molaires de 6 ans, radio et dents de lait", "Alle 8 Fälle: Zahnstein, 6-Jahr-Molaren, Röntgen & Zahnwechsel"
    ],
    "paywall.feat_tools": [
        "All 12 real-inspired kid-safe dental tools & badges", "完整使用 12 种科学儿童牙科工具并收集全部护牙勋章", "完整使用 12 種科學兒童牙科工具並收集全部護牙勳章", "12種類のやさしい歯科ツールと全バッジを解放", "12가지 어린이 치과 도구와 모든 배지 수집", "جميع أدوات طب الأسنان الـ12 الآمنة للأطفال والشارات", "Las 12 herramientas dentales infantiles y todas las insignias", "Les 12 outils dentaires ludiques et tous les badges", "Alle 12 kindgerechten Zahnarzt-Tools & Abzeichen"
    ],
    "paywall.feat_onetime": [
        "Pay once, keep forever on your Apple ID", "一次购买，同一 Apple ID 永久拥有", "一次購買，同一 Apple ID 永久擁有", "一度の購入でずっと遊べます", "한 번 구매로 영구 소장", "ادفع مرة واحدة واحتفظ بها للأبد", "Paga una vez, tuyo para siempre", "Payez une fois, gardez-le à vie", "Einmal zahlen, dauerhaft behalten"
    ],
    "paywall.feat_safe": [
        "Zero ads, zero tracking, Kids-safe design", "零广告、零追踪，专为儿童与亲子科普设计", "零廣告、零追蹤，專為兒童與親子科普設計", "広告ゼロ・追跡ゼロの子ども向け安全設計", "광고 및 추적 전혀 없는 어린이 안전 설계", "بدون إعلانات أو تتبع، تصميم آمن للأطفال", "Cero anuncios, cero rastreo, seguro para niños", "Zéro pub, zéro suivi, conçu pour les enfants", "Keine Werbung, kein Tracking, kindersicher"
    ],
    "paywall.buy_fmt": [
        "Unlock Full Clinic — %@", "一次性买断解锁 — %@", "一次性買斷解鎖 — %@", "フル版を購入 — %@", "전체 버전 잠금 해제 — %@", "افتح العيادة الكاملة — %@", "Desbloquear Todo — %@", "Tout Débloquer — %@", "Vollversion freischalten — %@"
    ],
    "paywall.buy_default": [
        "Unlock Full Clinic", "一次性买断解锁全部病例", "一次性買斷解鎖全部病例", "フル版をアンロック", "전체 버전 잠금 해제", "افتح العيادة الكاملة", "Desbloquear Clínica Completa", "Débloquer Toute la Clinique", "Vollversion freischalten"
    ],
    "paywall.restore": [
        "Restore Purchases", "恢复购买", "恢復購買", "購入を復元", "구매 복원", "استعادة المشتريات", "Restaurar Compras", "Restaurer les Achats", "Käufe wiederherstellen"
    ],
    "paywall.already_unlocked": [
        "Full Clinic Unlocked!", "已解锁全部病例！", "已解鎖全部病例！", "フル版はアンロック済みです！", "전체 버전이 이미 잠금 해제되었습니다!", "العيادة الكاملة مفتوحة بالفعل!", "¡Clínica Completa Desbloqueada!", "Clinique Complète Débloquée !", "Vollversion bereits freigeschaltet!"
    ],
    "paywall.store_unavailable": [
        "App Store is currently unavailable. Please try again when online.", "暂时无法连接 App Store，请联网后再试。", "暫時無法連線 App Store，請聯網後再試。", "現在 App Store に接続できません。オンライン時にお試しください。", "현재 App Store에 연결할 수 없습니다. 온라인 상태에서 다시 시도하세요.", "متجر التطبيقات غير متاح حالياً. حاول مجدداً عند الاتصال.", "App Store no disponible ahora. Intenta de nuevo con conexión.", "App Store indisponible. Réessayez avec une connexion.", "App Store derzeit nicht erreichbar. Bitte online erneut versuchen."
    ],
    "paywall.purchase_success": [
        "Thank you! All 8 animal patients are now unlocked.", "购买成功！8 位小动物病例已全部解锁。", "購買成功！8 位小動物病例已全部解鎖。", "ありがとうございます！全8ステージが解放されました。", "감사합니다! 8명의 동물 환자가 모두 열렸습니다.", "شكراً لك! تم فتح جميع حالات الحيوانات الثماني.", "¡Gracias! Los 8 pacientes ya están desbloqueados.", "Merci ! Les 8 patients sont maintenant débloqués.", "Danke! Alle 8 Tierpatienten sind jetzt frei."
    ],
    "paywall.purchase_pending": [
        "Purchase is awaiting parent approval.", "购买请求正在等待家长审批。", "購買請求正在等待家長審批。", "承認待ちです。", "승인 대기 중입니다.", "عملية الشراء بانتظار الموافقة.", "La compra está pendiente de aprobación.", "Achat en attente d'approbation.", "Kauf wartet auf Freigabe."
    ],
    "paywall.restore_success": [
        "Purchases restored!", "已成功恢复购买！", "已成功恢復購買！", "購入を復元しました！", "구매를 복원했습니다!", "تمت استعادة المشتريات!", "¡Compras restauradas!", "Achats restaurés !", "Käufe wiederhergestellt!"
    ],
    "paywall.restore_empty": [
        "No previous purchase found on this Apple ID.", "当前 Apple ID 下未找到历史购买记录。", "目前 Apple ID 下未找到歷史購買記錄。", "過去の購入履歴は見つかりませんでした。", "이전 구매 내역이 없습니다.", "لم يتم العثور على مشتريات سابقة.", "No se encontraron compras previas.", "Aucun achat précédent trouvé.", "Keine früheren Käufe gefunden."
    ],
    "paywall.verification_failed": [
        "Purchase verification failed.", "购买凭证校验失败。", "購買憑證校驗失敗。", "購入の確認に失敗しました。", "구매 검증에 실패했습니다.", "فشل التحقق من الشراء.", "Error al verificar la compra.", "Échec de la vérification d'achat.", "Kaufprüfung fehlgeschlagen."
    ],

    # Clinic UI & Completion
    "clinic.tools_title": [
        "DENTAL TOOLS", "牙科工具箱", "牙科工具箱", "しかツール", "치과 도구", "أدوات طبيب الأسنان", "HERRAMIENTAS", "OUTILS DENTAIRES", "ZAHNARZT-TOOLS"
    ],
    "clinic.complete_title": [
        "Sparkling Healthy Smile!", "亮晶晶的健康笑容！", "亮晶晶的健康笑容！", "ピカピカの笑顔になったよ！", "반짝반짝 건강한 미소!", "ابتسامة صحية متألقة!", "¡Sonrisa Sana y Brillante!", "Un Sourire Sain et Brillant !", "Strahlend gesundes Lächeln!"
    ],
    "clinic.science_card_title": [
        "Real Dental Science", "小小护牙科学卡", "小小護牙科學卡", "ほんとの歯の科学", "어린이 치아 과학", "علم الأسنان الحقيقي", "Ciencia Dental Real", "Vraie Science Dentaire", "Echte Zahn-Wissenschaft"
    ],
    "clinic.back_to_lobby": [
        "Back to Clinic", "返回动物诊所", "返回動物診所", "クリニックへもどる", "치과 로비로", "العودة إلى العيادة", "Volver a la Clínica", "Retour à la Clinique", "Zurück zur Klinik"
    ],
    "clinic.case_info_title": [
        "Patient Chart", "病例与科普说明", "病例與科普說明", "カルテと解説", "환자 차트", "ملف المريض", "Ficha del Paciente", "Dossier du Patient", "Patientenakte"
    ],
    "clinic.model_note": [
        "Science Note: For accurate kids' learning, all patients use the standard 20 human baby teeth model (plus 4 six-year first permanent molars in advanced cases).",
        "科学小说明：为了让小朋友准确学习自己的牙齿，本诊所统一采用标准人类儿童 20 颗乳牙模型（高阶病例含 4 颗六龄牙/第一恒磨牙）。",
        "科學小說明：為了讓小朋友準確學習自己的牙齒，本診所統一採用標準人類兒童 20 顆乳牙模型（高階病例含 4 顆六齡牙/第一恆磨牙）。",
        "科学メモ：子どもの歯を正しく学べるよう、すべての動物に人間の乳歯20本（上級では6歳臼歯4本追加）の標準モデルを使っています。",
        "과학 안내: 어린이 치아 구조를 정확히 배우기 위해 모든 동물에게 사람 표준 유치 20개(심화 단계는 6세 어금니 4개 추가) 모델을 사용합니다.",
        "ملاحظة علمية: لتعلم دقيق للأطفال، يستخدم جميع المرضى نموذج أسنان الأطفال البشري القياسي المكوّن من 20 سناً لبنياً (مع 4 أضراس دائمة في المراحل المتقدمة).",
        "Nota científica: Para un aprendizaje preciso, todos los pacientes muestran el modelo estándar de 20 dientes de leche humanos (y 4 molares de los 6 años en niveles avanzados).",
        "Note scientifique : Pour un apprentissage fidèle, chaque patient utilise le modèle humain standard de 20 dents de lait (plus 4 molaires de 6 ans aux niveaux avancés).",
        "Wissenschafts-Hinweis: Für genaues Lernen zeigen alle Patienten das echte menschliche Milchgebiss mit 20 Zähnen (plus 4 6-Jahr-Molaren in höheren Leveln)."
    ],

    # Dental Tools (12)
    "tool.disclosingDye.name": ["Plaque Dye", "菌斑显色", "菌斑顯色", "染め出し", "치태 염색", "صبغة البلاك", "Tinte Placa", "Révélateur", "Plaque-Test"],
    "tool.disclosingDye.hint": ["Paints hidden plaque bright pink!", "把看不见的牙菌斑染成亮粉色！", "把看不見的牙菌斑染成亮粉色！", "見えない歯垢をピンクに染めるよ！", "안 보이는 치태를 분홍색으로!", "يلوّن البلاك الخفي بالوردي!", "¡Tiñe la placa invisible de rosa!", "Colore la plaque invisible en rose !", "Färbt unsichtbare Plaque pink!"],

    "tool.xrayScanner.name": ["Mini X-Ray", "迷你X光", "迷你X光", "ミニX線", "미니 X선", "أشعة مصغرة", "Mini Rayos X", "Mini Radio", "Mini-Röntgen"],
    "tool.xrayScanner.hint": ["Slide over teeth to see inside!", "在牙齿上滑过，透视牙缝与恒牙胚！", "在牙齒上滑過，透視牙縫與恆牙胚！", "歯の上を動かして中を見てみよう！", "치아 위를 스캔해 속을 보세요!", "مرّرها فوق الأسنان للرؤية بالداخل!", "¡Desliza para ver dentro del diente!", "Glisse pour voir à l'intérieur !", "Über Zähne gleiten zum Durchleuchten!"],

    "tool.electricBrush.name": ["Toothbrush", "电动牙刷", "電動牙刷", "歯ブラシ", "전동 칫솔", "فرشاة كهربائية", "Cepillo", "Brosse", "Zahnbürste"],
    "tool.electricBrush.hint": ["Brush gently in circles to clean!", "轻轻打圈刷除食物残渣和菌斑！", "輕輕打圈刷除食物殘渣和菌斑！", "やさしくクルクル磨こう！", "부드럽게 둥글게 닦아주세요!", "نظّف بحركات دائرية لطيفة!", "¡Cepilla suavemente en círculos!", "Brosse doucement en cercles !", "Sanft kreisend sauber putzen!"],

    "tool.suctionTube.name": ["Bubble Vac", "小象吸管", "小象吸管", "バキューム", "거품 흡입기", "أنبوب الشفط", "Succión", "Aspirateur", "Sauger"],
    "tool.suctionTube.hint": ["Slurp away toothpaste foam!", "咕噜咕噜吸走口内泡沫！", "咕嚕咕嚕吸走口內泡沫！", "あわをシュッと吸い取ろう！", "치약 거품을 쏙 빨아들여요!", "اشفط رغوة المعجون بلطف!", "¡Aspira la espuma de pasta!", "Aspire la mousse de dentifrice !", "Schaum sanft absaugen!"],

    "tool.ultrasonicScaler.name": ["Wave Scaler", "洁牙震波", "潔牙震波", "超音波", "초음파 스케일러", "مزيل الجير", "Ultrasonido", "Détartreur", "Ultraschall"],
    "tool.ultrasonicScaler.hint": ["Gently shakes off hard tartar!", "温柔震碎牙刷刷不掉的牙结石！", "溫柔震碎牙刷刷不掉的牙結石！", "かたい歯石をやさしく落とすよ！", "딱딱한 치석을 부드럽게 제거해요!", "يزيل الجير الصلب بلطف!", "¡Vibra suave para quitar el sarro!", "Décolle le tartre en douceur !", "Löst harten Zahnstein sanft!"],

    "tool.gentleDrill.name": ["Water Polisher", "喷水去腐", "噴水去腐", "ウォーター", "충치 제거기", "منظّف التسوس", "Limpiador", "Fraise Douce", "Sanft-Reiniger"],
    "tool.gentleDrill.hint": ["Cleans dark decay with cool mist!", "用清凉水雾清理小黑洞里的腐质！", "用清涼水霧清理小黑洞裡的腐質！", "お水ミストでむし歯をきれいに！", "시원한 물안개로 충치를 깨끗이!", "ينظّف التسوس برذاذ ماء لطيف!", "¡Limpia la caries con brisa de agua!", "Nettoie la carie à l'eau douce !", "Reinigt Karies mit Kühlnebel!"],

    "tool.resinFiller.name": ["Resin Pen", "树脂/封闭笔", "樹脂/封閉筆", "レジン", "레진 펜", "قلم الحشو", "Resina", "Résine", "Füllstift"],
    "tool.resinFiller.hint": ["Fills clean holes or deep grooves!", "向干净龋洞补树脂，或填平磨牙深沟！", "向乾淨齲洞補樹脂，或填平磨牙深溝！", "きれいな穴や溝にレジンをぬろう！", "깨끗한 구멍이나 홈을 메워요!", "يملأ التجاويف والشقوق العميقة!", "¡Rellena cavidades o surcos profundos!", "Comble la cavité ou le sillon !", "Füllt Löcher oder tiefe Furchen!"],

    "tool.curingLight.name": ["Blue Light", "蓝光固化", "藍光固化", "青い光", "파란 광중합", "ضوء التصلب", "Luz Azul", "Lampe Bleue", "Blaulicht"],
    "tool.curingLight.hint": ["Hold over resin until it dings!", "照亮树脂或封闭剂直到“叮”一声变硬！", "照亮樹脂或封閉劑直到「叮」一聲變硬！", "ピコンと鳴るまで青い光をあててね！", "띵 소리가 날 때까지 빛을 비춰요!", "سلّط الضوء حتى يرن ويتصلّب!", "¡Ilumina la resina hasta que suene!", "Éclaire la résine jusqu'au bip !", "Leuchten bis es 'Ding!' macht!"],

    "tool.numbingGel.name": ["Berry Gel", "草莓表麻膏", "草莓表麻膏", "いちごジェル", "딸기 마취젤", "جل الفراولة", "Gel Fresa", "Gel Fraise", "Beeren-Gel"],
    "tool.numbingGel.hint": ["Makes loose teeth feel cozy & sleepy!", "涂在松动乳牙旁，换牙完全不害怕！", "塗在鬆動乳牙旁，換牙完全不害怕！", "グラグラ歯をやさしくおやすみ！", "흔들리는 유치를 편안하게 해요!", "يجعل السن اللبني مرتاحاً بلا ألم!", "¡Duerme suave el diente flojo!", "Endort doucement la dent qui bouge !", "Macht den Wackelzahn schmerzfrei!"],

    "tool.gentleExtractor.name": ["Wiggle Helper", "温柔换牙夹", "溫柔換牙夾", "グラグラ外し", "유치 도우미", "ملقط لطيف", "Ayuda Cambio", "Pince Douce", "Wackel-Helfer"],
    "tool.gentleExtractor.hint": ["Gently wiggles out ready baby teeth!", "轻轻摇出已完成使命的松动乳牙！", "輕輕搖出已完成使命的鬆動乳牙！", "準備できた乳歯をそっと外すよ！", "준비된 유치를 살살 빼줘요!", "يحرّك السن اللبني الجاهز برفق!", "¡Mueve suave el diente de leche listo!", "Retire en douceur la dent de lait !", "Löst lockere Milchzähne sanft!"],

    "tool.fluorideBrush.name": ["Fluoride Shield", "涂氟铠甲", "塗氟鎧甲", "フッ素コート", "불소 방패", "درع الفلورايد", "Escudo Flúor", "Bouclier Fluor", "Fluorid-Schild"],
    "tool.fluorideBrush.hint": ["Paints an acid-fighting armor coat!", "给牙齿穿上隐形的防酸氟保护衣！", "給牙齒穿上隱形的防酸氟保護衣！", "酸から守るフッ素バリアをぬろう！", "산을 막아주는 불소 갑옷을 입혀요!", "يطلي الأسنان بدرع يحارب الأحماض!", "¡Pinta un escudo contra el ácido!", "Pose un bouclier anti-acide !", "Streicht einen Säure-Schutzschild!"],

    "tool.soothingRinse.name": ["Gum Mist", "舒缓护龈", "舒緩護齦", "はぐきケア", "잇몸 진정", "رذاذ اللثة", "Bruma Encías", "Brume Gencives", "Zahnfleisch-Nebel"],
    "tool.soothingRinse.hint": ["Calms red puffy gums after cleaning!", "洗净结石后，温柔冲洗舒缓红肿牙龈！", "洗淨結石後，溫柔沖洗舒緩紅腫牙齦！", "赤い歯ぐきをやさしくケアしよう！", "부은 잇몸을 부드럽게 진정시켜요!", "يهدّئ اللثة الحمراء بعد التنظيف!", "¡Calma las encías rojas tras limpiar!", "Apaise les gencives rouges !", "Beruhigt gerötetes Zahnfleisch!"],

    # Tooth Kinds
    "tooth.kind.centralIncisor": ["Central Incisor", "中切牙", "中切牙", "中切歯", "중절치", "قاطع مركزي", "Incisivo Central", "Incisive Centrale", "Mittlerer Schneidezahn"],
    "tooth.kind.lateralIncisor": ["Lateral Incisor", "侧切牙", "側切牙", "側切歯", "측절치", "قاطع جانبي", "Incisivo Lateral", "Incisive Latérale", "Seitlicher Schneidezahn"],
    "tooth.kind.canine": ["Canine", "尖牙", "尖牙", "犬歯", "송곳니", "ناب", "Canino", "Canine", "Eckzahn"],
    "tooth.kind.primaryMolar": ["Baby Molar", "乳磨牙", "乳磨牙", "乳臼歯", "유구치", "ضرس لبني", "Molar de Leche", "Molaire de Lait", "Milchbackenzahn"],
    "tooth.kind.sixYearMolar": ["Six-Year Molar", "六龄牙（恒牙）", "六齡牙（恆牙）", "6歳臼歯（永久歯）", "6세 어금니(영구치)", "ضرس الست سنوات (دائم)", "Molar de 6 Años", "Molaire de 6 Ans", "6-Jahr-Molar (bleibend)"],

    # Assistant Tips & Gentle Corrections
    "tip.use_disclosing": [
        "Step 1: Dab Plaque Dye on the teeth to reveal invisible plaque!",
        "第 1 步：先涂「菌斑显色」，让透明藏匿的牙菌斑现原形！",
        "第 1 步：先塗「菌斑顯色」，讓透明藏匿的牙菌斑現原形！",
        "ステップ1：染め出し液で見えない歯垢をピンクにしよう！",
        "1단계: 치태 염색약으로 숨은 세균막을 찾아내요!",
        "الخطوة 1: ضع صبغة البلاك لتكشف الجراثيم الخفية!",
        "Paso 1: ¡Usa el tinte para ver la placa invisible!",
        "Étape 1 : Applique le révélateur pour voir la plaque invisible !",
        "Schritt 1: Färbe unsichtbare Plaque mit dem Plaque-Test an!"
    ],
    "tip.use_xray": [
        "Slide the Mini X-Ray across the teeth to look inside!",
        "拿着「迷你X光」在牙齿上滑一滑，透视隐藏问题或新恒牙！",
        "拿著「迷你X光」在牙齒上滑一滑，透視隱藏問題或新恆牙！",
        "ミニX線を歯の上で動かして中をチェックしよう！",
        "미니 X선을 치아 위로 움직여 속을 살펴보세요!",
        "مرّر الأشعة المصغرة فوق الأسنان للرؤية بالداخل!",
        "¡Desliza los Mini Rayos X para inspeccionar por dentro!",
        "Glisse la Mini Radio sur les dents pour regarder dedans !",
        "Gleite mit dem Mini-Röntgen über die Zähne!"
    ],
    "tip.use_scaler": [
        "Use the Wave Scaler to gently break off hard yellow tartar!",
        "用「洁牙震波」轻触牙根处的硬牙结石，把它震碎冲走！",
        "用「潔牙震波」輕觸牙根處的硬牙結石，把它震碎沖走！",
        "超音波スケーラーでかたい歯石をやさしく落とそう！",
        "초음파 스케일러로 딱딱한 노란 치석을 부드럽게 떼어내요!",
        "استخدم مزيل الجير لتفتيت الجير الأصفر الصلب بلطف!",
        "¡Usa el Ultrasonido para despegar el sarro duro!",
        "Utilise le Détartreur pour enlever le tartre dur !",
        "Löse den harten gelben Zahnstein sanft mit Ultraschall!"
    ],
    "tip.use_brush": [
        "Brush gently over food crumbs and plaque until foamy!",
        "拿起「电动牙刷」轻轻打圈，把残渣和粉色菌斑都刷干净！",
        "拿起「電動牙刷」輕輕打圈，把殘渣和粉色菌斑都刷乾淨！",
        "歯ブラシで食べかすと歯垢をくるくる磨こう！",
        "전동 칫솔로 음식 찌꺼기와 치태를 뽀득뽀득 닦아주세요!",
        "نظّف بقايا الطعام والبلاك بالفرشاة الكهربائية بلطف!",
        "¡Cepilla suave las migas y la placa hasta hacer espuma!",
        "Brosse doucement les miettes et la plaque !",
        "Putze Krümel und Plaque mit der Zahnbürste sauber!"
    ],
    "tip.use_suction": [
        "Use the Bubble Vac to slurp away all the white foam!",
        "用「小象吸管」咕噜咕噜把嘴里的白色牙膏泡沫吸干净！",
        "用「小象吸管」咕嚕咕嚕把嘴裡的白色牙膏泡沫吸乾淨！",
        "バキュームで白いあわをシュッと吸い取ろう！",
        "거품 흡입기로 하얀 거품을 깨끗하게 빨아들여요!",
        "استخدم أنبوب الشفط لإزالة الرغوة البيضاء!",
        "¡Usa la Succión para aspirar toda la espuma blanca!",
        "Utilise l'Aspirateur pour enlever toute la mousse !",
        "Sauge den weißen Schaum mit dem Sauger weg!"
    ],
    "tip.use_rinse": [
        "Spray gentle Gum Mist on red puffy gums to soothe them!",
        "牙齿干净啦！用「舒缓护龈」温柔喷洒红红的牙龈消消肿！",
        "牙齒乾淨啦！用「舒緩護齦」溫柔噴灑紅紅的牙齦消消腫！",
        "きれいになったね！赤い歯ぐきにミストでケアしよう！",
        "빨갛게 부은 잇몸에 잇몸 진정 미스트를 뿌려주세요!",
        "رشّ رذاذ اللثة اللطيف لتهدئة اللثة الحمراء!",
        "¡Rocía la Bruma en las encías rojas para calmarlas!",
        "Vaporise la Brume sur les gencives rouges pour les apaiser !",
        "Beruhige das rote Zahnfleisch mit dem sanften Nebel!"
    ],
    "tip.use_numbing": [
        "Apply sweet Berry Gel to the loose baby teeth first so it feels cozy!",
        "先给松动乳牙涂一点「草莓表麻膏」，小狐狸就完全不怕啦！",
        "先給鬆動乳牙塗一點「草莓表麻膏」，小狐狸就完全不怕啦！",
        "まずグラグラの乳歯にいちごジェルをぬってあげよう！",
        "먼저 흔들리는 유치에 딸기 마취젤을 발라 편안하게 해요!",
        "ضع جل الفراولة أولاً على الأسنان اللبنية المتخلخلة!",
        "¡Aplica primero Gel de Fresa en los dientes flojos!",
        "Applique d'abord le Gel Fraise sur les dents qui bougent !",
        "Trage zuerst Beeren-Gel auf die Wackelzähne auf!"
    ],
    "tip.use_extractor": [
        "Now gently wiggle the ready baby teeth with the Wiggle Helper!",
        "表麻生效啦！用「温柔换牙夹」轻轻摇出松动乳牙，迎接新恒牙！",
        "表麻生效啦！用「溫柔換牙夾」輕輕搖出鬆動乳牙，迎接新恆牙！",
        "やさしく揺らして乳歯を外し、新しい永久歯を迎えよう！",
        "이제 유치 도우미로 흔들리는 유치를 살살 빼주세요!",
        "الآن حرّك الأسنان اللبنية الجاهزة برفق لإخراجها!",
        "¡Ahora mueve suavemente los dientes de leche listos!",
        "Retire maintenant doucement les dents de lait prêtes !",
        "Löse jetzt vorsichtig die lockeren Milchzähne!"
    ],
    "tip.use_drill": [
        "Use the cool Water Polisher to gently clean dark decay spots!",
        "用「喷水去腐」清凉水雾轻轻清理小黑洞里的蛀坏部分！",
        "用「噴水去腐」清涼水霧輕輕清理小黑洞裡的蛀壞部分！",
        "ウォーターポリッシャーでむし歯の黒い部分をきれいにしよう！",
        "충치 제거기의 시원한 물안개로 까만 충치를 깨끗이 닦아요!",
        "استخدم منظّف التسوس بالرذاذ لتنظيف البقع الداكنة بلطف!",
        "¡Usa el Limpiador con agua para quitar las manchas oscuras!",
        "Utilise la Fraise Douce à l'eau pour nettoyer les caries !",
        "Reinige die dunklen Kariesstellen sanft mit dem Kühlnebel!"
    ],
    "tip.use_resin": [
        "Fill the clean cavity smoothly with the tooth-colored Resin Pen!",
        "小洞清理干净啦！用「树脂笔」填上和牙齿一样白的补牙材料！",
        "小洞清理乾淨啦！用「樹脂筆」填上和牙齒一樣白的補牙材料！",
        "きれいになった穴を白いレジンでなめらかに埋めよう！",
        "깨끗해진 구멍을 치아 색 레진 펜으로 채워주세요!",
        "املأ التجويف النظيف بقلم الحشو بلون السن!",
        "¡Rellena el huequito limpio con la Resina del color del diente!",
        "Comble la cavité propre avec la Résine couleur dent !",
        "Fülle das saubere Loch glatt mit dem Zahn-Füllstift!"
    ],
    "tip.use_sealant": [
        "Paint smooth Sealant into the deep grooves of the Six-Year Molars!",
        "用「封闭笔」给六龄牙深深的窝沟涂上光滑保护层！",
        "用「封閉筆」給六齡牙深深的窩溝塗上光滑保護層！",
        "6歳臼歯の深い溝にシーラントをぬって守ろう！",
        "6세 어금니의 깊은 홈에 실란트 보호막을 발라주세요!",
        "اطلِ الشقوق العميقة لأضراس الست سنوات بالمادة السادة!",
        "¡Pinta sellador en los surcos profundos de los molares de 6 años!",
        "Pose du scellement dans les sillons profonds des molaires de 6 ans !",
        "Versiegle die tiefen Furchen der 6-Jahr-Molaren!"
    ],
    "tip.use_curing": [
        "Shine the magic Blue Light on the resin until it dings solid!",
        "打开魔法「蓝光固化灯」照住刚填好的牙齿，听到“叮”就变坚固啦！",
        "打開魔法「藍光固化燈」照住剛填好的牙齒，聽到「叮」就變堅固啦！",
        "青い光を当てて、ピコンと鳴るまでしっかり固めよう！",
        "파란 광중합 빛을 비춰 띵 소리가 날 때까지 단단히 굳혀요!",
        "سلّط ضوء التصلب الأزرق على الحشو حتى يرن!",
        "¡Ilumina con la Luz Azul hasta que suene y endurezca!",
        "Éclaire avec la Lampe Bleue jusqu'au bip magique !",
        "Leuchte mit dem Blaulicht, bis es 'Ding!' macht!"
    ],
    "tip.use_fluoride": [
        "Final touch: paint every clean tooth with the Fluoride Shield!",
        "最后一步：用「涂氟铠甲」给每一颗干净的牙齿穿上防酸保护衣！",
        "最後一步：用「塗氟鎧甲」給每一顆乾淨的牙齒穿上防酸保護衣！",
        "仕上げに全部の歯へフッ素バリアをぬってあげよう！",
        "마지막 단계! 깨끗한 모든 치아에 불소 방패를 발라주세요!",
        "اللمسة الأخيرة: اطلِ كل سن نظيف بدرع الفلورايد!",
        "Último paso: ¡pinta cada diente con el Escudo de Flúor!",
        "Dernière étape : pose le Bouclier Fluor sur chaque dent !",
        "Letzter Schritt: Streiche jeden Zahn mit dem Fluorid-Schild ein!"
    ],
    "tip.all_done": [
        "Amazing work, Junior Dentist! Every tooth is healthy and bright!",
        "太棒了小牙医！每一颗牙齿都变得又健康又亮晶晶！",
        "太棒了小牙醫！每一顆牙齒都變得又健康又亮晶晶！",
        "すごいぞチビ歯医者さん！全部の歯がピカピカだよ！",
        "대단해요 꼬마 치과의사! 모든 치아가 반짝반짝 건강해졌어요!",
        "عمل رائع يا طبيب الأسنان الصغير! كل الأسنان صحية ولامعة!",
        "¡Genial, pequeño dentista! ¡Todos los dientes brillan sanos!",
        "Bravo petit dentiste ! Toutes les dents sont saines et brillantes !",
        "Super gemacht! Alle Zähne sind gesund und strahlen!"
    ],
    "tip.xray_found_cavity": [
        "Aha! The X-ray spotted a hidden cavity between the teeth!",
        "找到啦！X 光照出了藏在牙缝里面的隐匿蛀牙！",
        "找到啦！X 光照出了藏在牙縫裡面的隱匿蛀牙！",
        "みつけた！X線で歯と歯の間の隠れむし歯を発見したよ！",
        "찾았어요! X선이 치아 사이에 숨은 충치를 발견했어요!",
        "أحسنت! كشفت الأشعة تسوساً مخفياً بين الأسنان!",
        "¡Ajá! ¡Los rayos X hallaron una caries escondida!",
        "Aha ! La radio a repéré une carie cachée entre les dents !",
        "Aha! Das Röntgen hat eine versteckte Karies entdeckt!"
    ],
    "tip.xray_found_permanent": [
        "Look! The X-ray shows a brand-new adult tooth waiting underneath!",
        "快看！X 光片里能看到一颗崭新的恒牙正在下面排队呢！",
        "快看！X 光片裡能看到一顆嶄新的恆牙正在下面排隊呢！",
        "みて！下に新しい永久歯が待っているのが見えたよ！",
        "보세요! 아래에서 새 영구치가 기다리고 있어요!",
        "انظر! تُظهر الأشعة سناً دائماً جديداً ينتظر بالأسفل!",
        "¡Mira! ¡Los rayos X muestran el diente nuevo esperando debajo!",
        "Regarde ! La radio montre la nouvelle dent définitive dessous !",
        "Schau! Im Röntgen wartet schon der neue bleibende Zahn!"
    ],
    "tip.numbing_ready": [
        "Berry Gel applied! Now gently wiggle the loose tooth out.",
        "草莓表麻膏涂好啦！现在用「温柔换牙夹」轻轻摇松它吧。",
        "草莓表麻膏塗好啦！現在用「溫柔換牙夾」輕輕搖鬆它吧。",
        "いちごジェルOK！やさしく乳歯を外してあげよう。",
        "딸기 젤 완료! 이제 부드럽게 유치를 빼주세요.",
        "تم وضع جل الفراولة! الآن أخرج السن المتخلخل برفق.",
        "¡Gel listo! Ahora mueve suavemente el diente flojo.",
        "Gel posé ! Retire maintenant la dent qui bouge en douceur.",
        "Gel ist drauf! Jetzt den Wackelzahn sanft lösen."
    ],
    "tip.permanent_peeking": [
        "Yay! The new permanent tooth now has room to grow straight!",
        "耶！腾出位置啦，崭新的恒牙可以整整齐齐长出来啦！",
        "耶！騰出位置啦，嶄新的恆牙可以整整齊齊長出來啦！",
        "やったね！新しい永久歯がまっすぐ生えるスペースができたよ！",
        "야호! 새 영구치가 곧게 자랄 자리가 생겼어요!",
        "رائع! أصبح للسن الدائم الجديد مساحة لينمو مستقيماً!",
        "¡Bien! ¡El diente permanente ya tiene espacio para crecer recto!",
        "Super ! La nouvelle dent a maintenant la place de pousser droite !",
        "Juhu! Der neue bleibende Zahn hat jetzt Platz zum Wachsen!"
    ],
    "tip.warn_tartar_too_hard": [
        "Tartar is hard like stone—toothbrushes can't remove it. Try the Wave Scaler!",
        "牙结石像小石头一样硬，牙刷刷不掉哦，换「洁牙震波」试试！",
        "牙結石像小石頭一樣硬，牙刷刷不掉喔，換「潔牙震波」試試！",
        "歯石は石みたいに硬くて歯ブラシでは落ちないよ。超音波を使おう！",
        "치석은 돌처럼 딱딱해서 칫솔로 안 빠져요. 초음파 스케일러를 써보세요!",
        "الجير صلب كالحجر ولا تزيله الفرشاة. جرّب مزيل الجير!",
        "El sarro es duro como piedra y el cepillo no puede. ¡Usa Ultrasonido!",
        "Le tartre est dur comme la pierre ! Essaie plutôt le Détartreur.",
        "Zahnstein ist steinhart—die Bürste schafft ihn nicht. Nimm Ultraschall!"
    ],
    "tip.warn_clean_before_rinse": [
        "Clean away tartar and plaque first, then soothe the gums!",
        "先把牙结石和菌斑清理干净，再来喷舒缓护龈雾效果才好哦！",
        "先把牙結石和菌斑清理乾淨，再來噴舒緩護齦霧效果才好喔！",
        "先に歯石や歯垢を落としてから歯ぐきをケアしよう！",
        "치석과 치태를 먼저 제거한 뒤 잇몸을 진정시켜 주세요!",
        "نظّف الجير والبلاك أولاً، ثم هدّئ اللثة!",
        "¡Limpia primero el sarro y la placa antes de calmar las encías!",
        "Nettoie d'abord le tartre et la plaque avant d'apaiser les gencives !",
        "Erst Zahnstein und Plaque entfernen, dann das Zahnfleisch pflegen!"
    ],
    "tip.warn_xray_before_numbing": [
        "Take a quick Mini X-Ray first to check the new adult tooth underneath!",
        "先用「迷你X光」照一照，确认下面恒牙胚的位置再操作哦！",
        "先用「迷你X光」照一照，確認下面恆牙胚的位置再操作喔！",
        "先にミニX線で下の永久歯をチェックしよう！",
        "먼저 미니 X선으로 아래 영구치 위치를 확인해요!",
        "خذ أشعة مصغرة أولاً لفحص السن الدائم بالأسفل!",
        "¡Toma primero una Mini Rayos X para ver el diente debajo!",
        "Fais d'abord une Mini Radio pour vérifier la dent dessous !",
        "Mach erst ein Mini-Röntgen, um den neuen Zahn darunter zu sehen!"
    ],
    "tip.warn_numbing_first": [
        "Put on Berry Gel first so our friend feels comfy and brave!",
        "先涂一点「草莓表麻膏」，让小动物舒舒服服不害怕再换牙！",
        "先塗一點「草莓表麻膏」，讓小動物舒舒服服不害怕再換牙！",
        "先にいちごジェルをぬって安心させてあげよう！",
        "먼저 딸기 마취젤을 발라 안심시켜 주세요!",
        "ضع جل الفراولة أولاً ليشعر صديقنا بالراحة والشجاعة!",
        "¡Pon primero Gel de Fresa para que se sienta cómodo!",
        "Mets d'abord le Gel Fraise pour qu'il soit bien à l'aise !",
        "Trage erst Beeren-Gel auf, damit es ganz sanft bleibt!"
    ],
    "tip.warn_dont_pull_healthy": [
        "Oops! Never pull a healthy tooth—only loose retained baby teeth!",
        "哎呀！健康稳固的牙齿千万不能拔，只能帮松动的滞留乳牙哦！",
        "哎呀！健康穩固的牙齒千萬不能拔，只能幫鬆動的滯留乳牙喔！",
        "おっと！健康な歯は抜かないでね。グラグラの乳歯だけだよ！",
        "앗! 건강한 치아는 절대 뽑으면 안 돼요. 흔들리는 유치만!",
        "انتبه! لا نخلع سناً سليماً أبداً—فقط السن اللبني المتخلخل!",
        "¡Ups! Nunca saques un diente sano, solo los de leche flojos.",
        "Oups ! On ne retire jamais une dent saine, seulement celle qui bouge !",
        "Hoppla! Gesunde Zähne zieht man nie—nur lockere Milchzähne!"
    ],
    "tip.warn_dont_drill_healthy": [
        "Careful! That tooth is healthy—only polish dark cavity spots!",
        "小心哦！这颗是健康好牙不需要磨，只清理发黑的小蛀洞就好！",
        "小心喔！這顆是健康好牙不需要磨，只清理發黑的小蛀洞就好！",
        "気をつけて！そこは健康な歯だよ。黒いむし歯だけきれいにしよう！",
        "조심! 건강한 치아예요. 까만 충치 부분만 깨끗이 해요!",
        "انتبه! هذا السن سليم—نظّف بقع التسوس الداكنة فقط!",
        "¡Cuidado! Ese diente está sano, limpia solo las caries oscuras.",
        "Attention ! Cette dent est saine, nettoie uniquement les caries !",
        "Vorsicht! Dieser Zahn ist gesund—nur dunkle Karies reinigen!"
    ],
    "tip.warn_drill_before_fill": [
        "Clean out the dark decay first before filling with resin!",
        "先把小洞里黑黑的蛀坏部分清理干净，再填树脂才不会继续烂哦！",
        "先把小洞裡黑黑的蛀壞部分清理乾淨，再填樹脂才不會繼續爛喔！",
        "黒いむし歯をきれいにしてからレジンで埋めようね！",
        "까만 충치를 먼저 깨끗이 제거한 뒤 레진을 채워야 해요!",
        "نظّف التسوس الداكن أولاً قبل وضع الحشوة!",
        "¡Limpia la caries oscura antes de rellenar con resina!",
        "Nettoie d'abord la carie avant de poser la résine !",
        "Reinige erst die dunkle Karies, bevor du füllst!"
    ],
    "tip.warn_clean_before_sealant": [
        "Brush and vacuum the grooves clean first so the sealant sticks tight!",
        "先刷干净磨牙窝沟并吸干泡沫，窝沟封闭保护膜才能粘得牢！",
        "先刷乾淨磨牙窩溝並吸乾泡沫，窩溝封閉保護膜才能黏得牢！",
        "先に溝を磨いてあわを吸うとシーラントが長持ちするよ！",
        "먼저 홈을 깨끗이 닦고 거품을 없애야 실란트가 잘 붙어요!",
        "نظّف الشقوق واشفط الرغوة أولاً حتى تلتصق المادة جيداً!",
        "¡Cepilla y seca los surcos primero para que el sellador pegue bien!",
        "Brosse et sèche d'abord les sillons pour que le scellement tienne !",
        "Erst sauber putzen und absaugen, damit die Versiegelung hält!"
    ],
    "tip.warn_clean_before_fluoride": [
        "Finish cleaning and repairing the teeth first, then add the Fluoride Shield!",
        "先把所有牙齿刷干净、补好，最后一步再涂氟保护盾哦！",
        "先把所有牙齒刷乾淨、補好，最後一步再塗氟保護盾喔！",
        "先に歯のお掃除と治療を終えてからフッ素をぬろう！",
        "먼저 치아를 깨끗이 닦고 치료한 뒤 마지막에 불소를 발라요!",
        "أنهِ التنظيف والعلاج أولاً، ثم ضع درع الفلورايد!",
        "¡Termina de limpiar y reparar primero, luego aplica el flúor!",
        "Finis d'abord le nettoyage et les soins avant le fluor !",
        "Erst alles reinigen und reparieren, dann den Fluorid-Schild!"
    ],

    # 8 Animal Cases
    "case.dino.name": ["Popo Dino", "泡泡小恐龙", "泡泡小恐龍", "ポポ恐竜", "포포 공룡", "الديناصور بوبو", "Dino Popo", "Dino Popo", "Dino Popo"],
    "case.dino.title": ["Hidden Plaque Hunt", "糖果菌斑现形记", "糖果菌斑現形記", "隠れ歯垢みつけ隊", "숨은 치태 찾기", "مطاردة البلاك الخفي", "Caza de Placa Oculta", "Chasse à la Plaque", "Versteckte Plaque"],
    "case.dino.story": [
        "Popo ate chewy fruit gummies before bed and forgot to brush! Let's reveal invisible plaque and brush it spotless.",
        "泡泡小恐龙睡前偷吃了软糖忘了刷牙！快用菌斑显色剂找出隐形细菌膜，帮它彻底刷干净吧。",
        "泡泡小恐龍睡前偷吃了軟糖忘了刷牙！快用菌斑顯色劑找出隱形細菌膜，幫牠徹底刷乾淨吧。",
        "ポポは寝る前にグミを食べて歯みがきを忘れちゃった！染め出しで歯垢を見つけて磨こう。",
        "포포가 자기 전에 젤리를 먹고 양치를 깜빡했어요! 치태를 찾아 깨끗이 닦아줘요.",
        "أكل بوبو حلوى قبل النوم ونسي تنظيف أسنانه! لنكشف البلاك الخفي وننظفه.",
        "¡Popo comió gomitas antes de dormir y olvidó cepillarse! Revelemos la placa y limpiémosla.",
        "Popo a mangé des bonbons avant de dormir sans se brosser ! Révélons la plaque et brossons-la.",
        "Popo hat vor dem Schlafen Gummibärchen gegessen! Färben wir die Plaque an und putzen sie weg."
    ],
    "case.dino.takeaway": [
        "Dental plaque is an invisible sticky film of bacteria. Brushing twice a day for 2 minutes clears it before it causes cavities!",
        "牙菌斑是一层肉眼看不见的黏糊糊细菌膜。每天早晚各认真刷牙 2 分钟，就能在它们搞破坏前把细菌赶跑！",
        "牙菌斑是一層肉眼看不見的黏糊糊細菌膜。每天早晚各認真刷牙 2 分鐘，就能在牠們搞破壞前把細菌趕跑！",
        "歯垢は目に見えないネバネバ細菌のかたまり。朝晩2分ずつ磨いてむし歯を防ごう！",
        "치태는 눈에 보이지 않는 끈적한 세균막이에요. 아침저녁 2분씩 닦아 충치를 막아요!",
        "البلاك طبقة بكتيرية لزجة غير مرئية. التفريش مرتين يومياً لدقيقتين يزيلها قبل حدوث التسوس!",
        "La placa es una capa invisible de bacterias. ¡Cepillarse 2 minutos mañana y noche la elimina!",
        "La plaque est un film invisible de bactéries. Deux brossages de 2 minutes par jour l'éliminent !",
        "Plaque ist ein unsichtbarer Bakterienfilm. Zweimal täglich 2 Minuten putzen entfernt ihn!"
    ],
    "case.dino.badge": ["Plaque Detective", "菌斑小侦探", "菌斑小偵探", "歯垢たんてい", "치태 탐정", "محقق البلاك", "Detective de Placa", "Détective Plaque", "Plaque-Detektiv"],

    "case.bear.name": ["Milo Bear", "团团小棕熊", "團團小棕熊", "ミロくま", "밀로 곰", "الدب ميلو", "Osito Milo", "Ourson Milo", "Bär Milo"],
    "case.bear.title": ["Honey Cavity Rescue", "蜂蜜小黑洞大作战", "蜂蜜小黑洞大作戰", "ハチミツむし歯レスキュー", "꿀 충치 구조대", "إنقاذ تسوس العسل", "Rescate de Caries", "Sauvetage Caries", "Honig-Karies-Rettung"],
    "case.bear.story": [
        "Milo loves sweet honey! Three molars have early shallow cavities. Clean them gently, fill with resin, and cure with blue light.",
        "团团小棕熊超爱喝甜蜂蜜，大牙长出了浅浅的小黑洞！趁它还没蛀深，温柔清理、填上树脂再照神奇蓝光！",
        "團團小棕熊超愛喝甜蜂蜜，大牙長出了淺淺的小黑洞！趁牠還沒蛀深，溫柔清理、填上樹脂再照神奇藍光！",
        "ハチミツ大好きなミロの奥歯に小さなむし歯が！やさしく削ってレジンと青い光で治そう。",
        "꿀을 좋아하는 밀로의 어금니에 얕은 충치가 생겼어요! 부드럽게 치료하고 파란 빛으로 굳혀요.",
        "يحب ميلو العسل كثيراً! ظهرت ثلاث تسوسات سطحية. لننظفها ونحشوها ونصلّبها بالضوء الأزرق.",
        "¡Milo ama la miel! Tiene tres caries tempranas. Límpialas suave, rellena y endurece con luz azul.",
        "Milo adore le miel ! Trois petites caries sont apparues. Nettoyons, comblons et éclairons à la lampe bleue.",
        "Milo liebt Honig! Drei kleine Kariesstellen müssen sanft gereinigt, gefüllt und gehärtet werden."
    ],
    "case.bear.takeaway": [
        "Fixing a shallow enamel cavity early is quick and comfy! Waiting too long lets decay reach the sensitive nerve inside.",
        "浅龋只停留在最外层的牙釉质，早点补牙又快又舒服！如果一直拖着，蛀洞深到牙神经才会牙疼哦。",
        "淺齲只停留在最外層的牙釉質，早點補牙又快又舒服！如果一直拖著，蛀洞深到牙神經才會牙疼喔。",
        "浅いむし歯のうちに治せば痛くなくすぐ終わるよ！神経まで進む前に歯医者さんへ行こう。",
        "법랑질의 초기 충치는 빠르고 아프지 않게 치료할 수 있어요! 신경까지 깊어지기 전에 치료해요.",
        "علاج التسوس السطحي مبكراً سريع ومريح! الانتظار طويلاً يسمح له بالوصول إلى العصب الحساس.",
        "¡Reparar una caries temprana es rápido y sin dolor antes de que llegue al nervio!",
        "Soigner une petite carie tôt est rapide et indolore, avant qu'elle n'atteigne le nerf !",
        "Frühe Karies lässt sich schnell und schmerzfrei reparieren, bevor der Nerv betroffen ist!"
    ],
    "case.bear.badge": ["Blue-Light Builder", "蓝光修补师", "藍光修補師", "青い光マイスター", "블루라이트 마스터", "خبير الضوء الأزرق", "Maestro Luz Azul", "Maître Lampe Bleue", "Blaulicht-Profi"],

    "case.bunny.name": ["Mochi Bunny", "糯米小白兔", "糯米小白兔", "モチうさぎ", "모찌 토끼", "الأرنب موتشي", "Conejita Mochi", "Lapin Mochi", "Hase Mochi"],
    "case.bunny.title": ["Fluoride Armor Spa", "牙齿穿防酸铠甲", "牙齒穿防酸鎧甲", "フッ素バリアスパ", "불소 갑옷 스파", "درع الفلورايد الواقي", "Escudo de Flúor", "Bouclier au Fluor", "Fluorid-Schutzschild"],
    "case.bunny.story": [
        "Mochi came for a preventive checkup! Clean every tooth bright and paint a tasty fluoride armor coat.",
        "糯米小白兔来做定期护牙体检啦！先把小牙刷得白白亮亮，再给全口牙齿涂上防酸氟保护衣。",
        "糯米小白兔來做定期護牙體檢啦！先把小牙刷得白白亮亮，再給全口牙齒塗上防酸氟保護衣。",
        "モチは予防検診にきたよ！歯をピカピカにして、おいしいフッ素バリアをぬろう。",
        "모찌가 예방 검진을 왔어요! 치아를 깨끗이 닦고 산을 막는 불소 보호막을 발라줘요.",
        "جاءت موتشي لفحص وقائي! نظّف أسنانها واطلِها بدرع الفلورايد اللذيذ.",
        "¡Mochi vino a su chequeo preventivo! Limpia sus dientes y ponle su escudo de flúor.",
        "Mochi vient pour un bilan préventif ! Nettoie ses dents et pose un bouclier au fluor.",
        "Mochi kommt zur Vorsorge! Putze die Zähne blitzsauber und trage den Fluorid-Schild auf."
    ],
    "case.bunny.takeaway": [
        "Fluoride joins with tooth enamel to build a super-strong armor that resists acid attacks from sugary snacks!",
        "氟离子能和牙釉质结合变成更坚硬的“氟磷灰石铠甲”，让牙齿不怕吃糖后细菌产生的酸液攻击！",
        "氟離子能和牙釉質結合變成更堅硬的「氟磷灰石鎧甲」，讓牙齒不怕吃糖後細菌產生的酸液攻擊！",
        "フッ素はエナメル質を強くして、甘いおやつ後の酸に負けない歯を作ってくれるよ！",
        "불소는 법랑질을 더 단단하게 만들어 달콤한 간식 뒤의 산 공격을 막아줘요!",
        "يتحد الفلورايد مع المينا لبناء درع قوي يقاوم هجمات الأحماض الناتجة عن السكريات!",
        "¡El flúor fortalece el esmalte creando una armadura que resiste los ácidos del azúcar!",
        "Le fluor renforce l'émail pour créer une armure résistante aux attaques acides !",
        "Fluorid stärkt den Zahnschmelz und bildet einen Schutzschild gegen Säureangriffe!"
    ],
    "case.bunny.badge": ["Fluoride Knight", "护牙小骑士", "護牙小騎士", "フッ素ナイト", "불소 기사", "فارس الفلورايد", "Caballero Flúor", "Chevalier Fluor", "Fluorid-Ritter"],

    "case.croc.name": ["Chompy Croc", "咔嚓小鳄鱼", "咔嚓小鱷魚", "ガブわに", "아삭 악어", "التمساح تشومبي", "Coco Chompy", "Croco Chompy", "Kroko Chompy"],
    "case.croc.title": ["Tartar Monster Sweep", "牙结石大扫除", "牙結石大掃除", "歯石モンスター退治", "치석 대청소", "تنظيف وحش الجير", "Limpieza de Sarro", "Chasse au Tartre", "Zahnstein-Putzaktion"],
    "case.croc.story": [
        "Chompy always missed the lower front teeth when brushing! Hard tartar built up and made the gums red and puffy.",
        "咔嚓小鳄鱼刷牙总漏掉下前牙内侧，长出了石头一样的牙结石，把牙龈也顶得红红肿肿的！",
        "咔嚓小鱷魚刷牙總漏掉下前牙內側，長出了石頭一樣的牙結石，把牙齦也頂得紅紅腫腫的！",
        "ガブは下の前歯を磨き残してかたい歯石が！超音波で落として赤い歯ぐきをケアしよう。",
        "아삭이는 아래 앞니를 자주 놓쳐 치석이 쌓이고 잇몸이 부었어요! 초음파로 깨끗이 해요.",
        "نسي تشومبي تنظيف أسنانه السفلية فتراكم الجير الصلب واحمرّت اللثة!",
        "¡Chompy olvidó cepillar abajo y acumuló sarro duro que enrojeció sus encías!",
        "Chompy a oublié ses dents du bas : du tartre dur s'est formé et ses gencives sont rouges !",
        "Chompy hat unten vergessen zu putzen—harter Zahnstein reizt sein Zahnfleisch!"
    ],
    "case.croc.takeaway": [
        "When plaque isn't brushed away, minerals in saliva turn it into rock-hard tartar that irritates gums. Only a dentist's scaler can remove tartar!",
        "牙菌斑长期没刷掉，就会被唾液里的矿物质变成硬邦邦的牙结石、刺激牙龈出血红肿，必须靠牙医的超声波洁牙才能清除！",
        "牙菌斑長期沒刷掉，就會被唾液裡的礦物質變成硬邦邦的牙結石、刺激牙齦出血紅腫，必須靠牙醫的超音波潔牙才能清除！",
        "磨き残した歯垢は唾液で石のような歯石になり歯ぐきを腫らします。歯医者さんのお掃除が大切！",
        "치태가 쌓이면 침 속 미네랄과 합쳐져 돌 같은 치석이 되어 잇몸을 붓게 해요. 스케일링이 필요해요!",
        "عندما لا يُنظف البلاك يتحول إلى جير صلب يهيّج اللثة، ولا يزيله إلا طبيب الأسنان!",
        "La placa olvidada se endurece en sarro e irrita las encías. ¡Solo el dentista puede quitarlo!",
        "La plaque oubliée durcit en tartre et irrite les gencives. Seul le dentiste peut l'enlever !",
        "Bleibt Plaque liegen, wird sie zu hartem Zahnstein, der das Zahnfleisch reizt!"
    ],
    "case.croc.badge": ["Gum Guardian", "牙龈守护者", "牙齦守護者", "はぐきガード", "잇몸 수호자", "حارس اللثة", "Guardián Encías", "Gardien Gencives", "Zahnfleisch-Held"],

    "case.hippo.name": ["Bubu Hippo", "豆豆小河马", "豆豆小河馬", "ブブかば", "부부 하마", "فرس النهر بوبو", "Hipo Bubu", "Hippo Bubu", "Nilpferd Bubu"],
    "case.hippo.title": ["Six-Year Molar Shield", "六龄牙窝沟保护盾", "六齡牙窩溝保護盾", "6歳臼歯シーラント", "6세 어금니 보호막", "درع أضراس الست سنوات", "Sellado Molares 6 Años", "Scellement Molaires 6 Ans", "6-Jahr-Molar Schutz"],
    "case.hippo.story": [
        "Bubu just turned 6 and grew 4 brand-new Six-Year Molars! Their deep chewing grooves need smooth protective sealants.",
        "豆豆小河马 6 岁啦，嘴里最里面刚长出 4 颗一辈子不换的“六龄牙”！快给深深的窝沟做窝沟封闭！",
        "豆豆小河馬 6 歲啦，嘴裡最裡面剛長出 4 顆一輩子不換的「六齡牙」！快給深深的窩溝做窩溝封閉！",
        "6歳になったブブに一生ものの6歳臼歯が生えたよ！深い溝をシーラントで守ろう。",
        "6살이 된 부부에게 평생 쓰는 6세 어금니 4개가 났어요! 깊은 홈을 실란트로 지켜줘요.",
        "أكمل بوبو 6 سنوات وظهرت له 4 أضراس دائمة! لنحمِ شقوقها العميقة بالمادة السادة.",
        "¡Bubu cumplió 6 años y le salieron 4 molares permanentes! Protejamos sus surcos profundos.",
        "Bubu a 6 ans et 4 nouvelles molaires définitives ! Protégeons leurs sillons profonds.",
        "Bubu ist 6 und hat 4 neue 6-Jahr-Molaren! Versiegeln wir die tiefen Furchen."
    ],
    "case.hippo.takeaway": [
        "First permanent molars arrive around age 6 and are NEVER replaced! Pit-and-fissure sealants cover deep grooves like a smooth roof so bacteria can't hide.",
        "6 岁左右长出的“六龄牙”是一辈子都不会换的恒磨牙！窝沟封闭就像给深沟盖上光滑的小屋顶，细菌和食物渣再也藏不住啦！",
        "6 歲左右長出的「六齡牙」是一輩子都不會換的恆磨牙！窩溝封閉就像給深溝蓋上光滑的小屋頂，細菌和食物渣再也藏不住啦！",
        "6歳頃に生える6歳臼歯は一生生え変わりません！シーラントで深い溝をふさぐとむし歯を防げるよ。",
        "6세 무렵 나는 6세 어금니는 평생 바뀌지 않아요! 실란트로 깊은 홈을 덮어 충치를 막아요.",
        "تظهر أضراس الست سنوات ولا تُستبدل أبداً! تغطي المادة السادة الشقوق العميقة كسقف أملس يحميها.",
        "¡Los molares de los 6 años nunca se cambian! El sellador cubre sus surcos profundos contra bacterias.",
        "Les molaires de 6 ans ne tombent jamais ! Le scellement protège leurs sillons profonds des bactéries.",
        "Die 6-Jahr-Molaren bleiben ein Leben lang! Eine Versiegelung schützt ihre tiefen Furchen."
    ],
    "case.hippo.badge": ["Sealant Pro", "窝沟封闭专家", "窩溝封閉專家", "シーラント達人", "실란트 전문가", "خبير السد الوقائي", "Experto Sellado", "Pro Scellement", "Versiegelungs-Profi"],

    "case.fox.name": ["Yuzu Fox", "橘子小狐狸", "橘子小狐狸", "ユズきつね", "유자 여우", "الثعلب يوزو", "Zorrito Yuzu", "Renard Yuzu", "Fuchs Yuzu"],
    "case.fox.title": ["Wiggly Shark Teeth", "双排牙换牙记", "雙排牙換牙記", "二列の乳歯チェンジ", "이중치 유아 치아 교환", "تبديل الأسنان المزدوجة", "Dientes de Tiburón", "Dents en Double Rangée", "Doppelte Zähnchen"],
    "case.fox.story": [
        "Yuzu's new adult teeth are peeking behind two wiggly baby teeth! Check with X-ray, apply Berry Gel, and help them gently step aside.",
        "橘子小狐狸到了换牙期，两颗新恒牙已经在松动乳牙后面冒头成了“双排牙”！先拍 X 光，涂草莓表麻膏，温柔帮乳牙毕业吧！",
        "橘子小狐狸到了換牙期，兩顆新恆牙已經在鬆動乳牙後面冒頭成了「雙排牙」！先拍 X 光，塗草莓表麻膏，溫柔幫乳牙畢業吧！",
        "ユズの乳歯のうしろから大人の歯が！X線で確認して、いちごジェルでやさしく卒業させよう。",
        "유자의 흔들리는 유치 뒤로 새 영구치가 나왔어요! X선 확인 후 딸기 젤을 바르고 도와줘요.",
        "تطل أسنان يوزو الدائمة خلف سنين لبنيين متخلخلين! افحص بالأشعة وضع جل الفراولة وساعدهما برفق.",
        "¡Los dientes nuevos de Yuzu asoman detrás de dos de leche! Revisa con rayos X y ayúdalos suave.",
        "Les dents définitives de Yuzu poussent derrière deux dents de lait ! Radio, gel fraise et retrait en douceur.",
        "Hinter Yuzus Wackelzähnen zeigen sich neue Zähne! Röntgen, Beeren-Gel und sanft Platz machen."
    ],
    "case.fox.takeaway": [
        "Around ages 6–7, adult teeth sometimes erupt behind baby teeth ('shark teeth'). Eating crunchy foods and gentle dental help gives new teeth space to align!",
        "6–7 岁换牙期常出现乳牙还没掉、新牙先冒头的“双排牙”。平时多啃苹果、玉米等耐嚼食物，滞留太久就找牙医轻松处理，新牙才能排整齐！",
        "6–7 歲換牙期常出現乳牙還沒掉、新牙先冒頭的「雙排牙」。平時多啃蘋果、玉米等耐嚼食物，滯留太久就找牙醫輕鬆處理，新牙才能排整齊！",
        "6〜7歳頃は乳歯の後ろから永久歯が生えることがあります。よく噛む食事と歯医者さんのサポートで綺麗に並ぶよ！",
        "6~7세에는 유치 뒤로 영구치가 먼저 나는 이중치가 흔해요. 잘 씹고 치과 도움을 받으면 가지런해져요!",
        "في عمر 6–7 سنوات قد تبرز الأسنان الدائمة خلف اللبنية. مضغ الأطعمة المقرمشة ومساعدة الطبيب يمنحها مساحة مثالية!",
        "Entre los 6 y 7 años pueden salir dientes en doble fila. ¡Masticar alimentos firmes y acudir al dentista los alinea!",
        "Vers 6-7 ans, les dents définitives peuvent pousser derrière les dents de lait. Mâcher croquant et voir le dentiste aide !",
        "Mit 6–7 Jahren wachsen bleibende Zähne manchmal in zweiter Reihe. Knackiges Kauen und der Zahnarzt helfen!"
    ],
    "case.fox.badge": ["Tooth Fairy Helper", "换牙小帮手", "換牙小幫手", "生え変わり名医", "이갈이 도우미", "مساعد تبديل الأسنان", "Hada de Dientes", "Fée des Dents", "Zahnwechsel-Helfer"],

    "case.cat.name": ["Mimi Cat", "奶糖小花猫", "奶糖小花貓", "ミミねこ", "미미 고양이", "القطة ميمي", "Gatita Mimi", "Chaton Mimi", "Katze Mimi"],
    "case.cat.title": ["X-Ray Secret Cavities", "X光透视隐匿蛀牙", "X光透視隱匿蛀牙", "X線で隠れむし歯発見", "X선 숨은 충치 찾기", "أشعة التسوس المخفي", "Caries Secretas Rayos X", "Caries Cachées Radio", "Röntgen-Karies-Suche"],
    "case.cat.story": [
        "Mimi's teeth look white outside, but cold milk feels zingy! Scan with Mini X-Ray to uncover hidden cavities hiding between teeth.",
        "奶糖小花猫的牙齿外面看着白白的，喝冰牛奶却有点酸！快用迷你 X 光透视，把藏在牙缝里的隐匿蛀牙全都找出来补好！",
        "奶糖小花貓的牙齒外面看著白白的，喝冰牛奶卻有點酸！快用迷你 X 光透視，把藏在牙縫裡的隱匿蛀牙全都找出來補好！",
        "外から白く見えても冷たいミルクがしみるミミ。ミニX線で歯の間の隠れむし歯を見つけよう！",
        "겉보기엔 하얗지만 찬 우유가 시린 미미! 미니 X선으로 치아 사이에 숨은 충치를 찾아 치료해요.",
        "تبدو أسنان ميمي بيضاء من الخارج لكنها تتحسس من الحليب البارد! افحص بالأشعة لكشف التسوس المخفي.",
        "Los dientes de Mimi parecen blancos, ¡pero le molesta la leche fría! Usa Rayos X para hallar caries ocultas.",
        "Les dents de Mimi semblent blanches, mais le lait froid la pique ! Scanne à la radio les caries cachées.",
        "Mimis Zähne wirken weiß, aber kalte Milch ziept! Finde mit Mini-Röntgen die versteckte Karies."
    ],
    "case.cat.takeaway": [
        "Cavities love to hide in tight spaces between teeth where toothbrush bristles can't reach. Daily flossing and regular checkups catch them early!",
        "蛀牙特别喜欢藏在牙刷刷毛进不去的牙缝里！每天配合使用儿童牙线棒、每半年做一次口腔检查，就能早早发现隐匿蛀牙！",
        "蛀牙特別喜歡藏在牙刷刷毛進不去的牙縫裡！每天配合使用兒童牙線棒、每半年做一次口腔檢查，就能早早發現隱匿蛀牙！",
        "歯と歯の間は歯ブラシが届きにくい場所。フロスと定期検診で隠れむし歯を早く見つけよう！",
        "충치는 칫솔이 닿지 않는 치아 사이에 잘 숨어요. 매일 치실과 정기 검진이 중요해요!",
        "يحب التسوس الاختباء بين الأسنان حيث لا تصل الفرشاة. الخيط اليومي والفحص الدوري يكشفانه مبكراً!",
        "Las caries se esconden entre los dientes donde el cepillo no llega. ¡El hilo dental diario las previene!",
        "Les caries se cachent entre les dents. Le fil dentaire quotidien et les bilans les repèrent tôt !",
        "Karies versteckt sich gern zwischen den Zähnen. Zahnseide und Vorsorge entdecken sie rechtzeitig!"
    ],
    "case.cat.badge": ["X-Ray Vision Pro", "X光透视眼", "X光透視眼", "X線マスター", "X선 탐험가", "خبير الأشعة", "Visión Rayos X", "Pro de la Radio", "Röntgen-Profi"],

    "case.panda.name": ["Baozi Panda", "团子小熊猫", "團子小熊貓", "パオパンダ", "바오 판다", "الباندا باوزي", "Panda Baozi", "Panda Baozi", "Panda Baozi"],
    "case.panda.title": ["Master Dentist Exam", "小小全科牙医挑战", "小小全科牙醫挑戰", "チビ名医グランド試験", "꼬마 치과의사 마스터", "تحدي طبيب الأسنان البطل", "Gran Reto Dentista", "Grand Défi Dentiste", "Große Zahnarzt-Prüfung"],
    "case.panda.story": [
        "Grand finale! Baozi needs plaque disclosing, X-ray scanning, tartar scaling, cavity repair, molar sealants, and a fluoride shield.",
        "终极挑战来啦！团子小熊猫需要显色、X光、洗结石、补蛀牙、做六龄牙封闭和涂氟护盾——展现你金牌小牙医的全部本领吧！",
        "終極挑戰來啦！團子小熊貓需要顯色、X光、洗結石、補蛀牙、做六齡牙封閉和塗氟護盾——展現你金牌小牙醫的全部本領吧！",
        "最終試験！染め出し・X線・歯石取り・むし歯治療・シーラント・フッ素まで全部こなそう！",
        "최종 마스터 도전! 염색, X선, 스케일링, 충치 치료, 실란트, 불소까지 모두 해내보세요!",
        "التحدي الكبير! يحتاج باوزي كل مهاراتك: الصبغة والأشعة وإزالة الجير والحشو والسد والفلورايد.",
        "¡Gran final! Baozi necesita tinte, rayos X, ultrasonido, relleno, sellador y escudo de flúor.",
        "Grand final ! Baozi a besoin de tous tes talents : révélateur, radio, détartrage, soin, scellement et fluor.",
        "Großes Finale! Baozi braucht alle deine Fähigkeiten—vom Plaque-Test bis zum Fluorid-Schild."
    ],
    "case.panda.takeaway": [
        "Great oral health combines daily brushing, flossing, smart snacking, sealants, fluoride, and friendly 6-month dental visits!",
        "健康牙齿的秘诀不是某一次神奇治疗，而是：早晚刷牙 + 牙线清洁 + 少频繁吃甜食 + 涂氟窝沟封闭 + 每半年快乐看一次牙医！",
        "健康牙齒的秘訣不是某一次神奇治療，而是：早晚刷牙 + 牙線清潔 + 少頻繁吃甜食 + 塗氟窩溝封閉 + 每半年快樂看一次牙醫！",
        "健康な歯のひみつは毎日の歯みがき・フロス・おやつの工夫・予防ケア・半年ごとの検診だよ！",
        "건강한 치아의 비결은 매일 양치, 치실, 건강한 간식, 불소와 실란트, 그리고 6개월 정기 검진이에요!",
        "سر صحة الأسنان هو الجمع بين التفريش اليومي والخيط والوجبات الصحية والفلورايد وزيارة الطبيب كل 6 أشهر!",
        "¡Una sonrisa sana une cepillado diario, hilo dental, buenos snacks, flúor y visitas cada 6 meses!",
        "Un sourire sain réunit brossage, fil dentaire, goûters malins, fluor et visites tous les 6 mois !",
        "Gesunde Zähne entstehen durch Putzen, Zahnseide, schlaue Snacks, Fluorid und halbjährliche Vorsorge!"
    ],
    "case.panda.badge": ["Gold Tooth Hero", "金牌护牙英雄", "金牌護牙英雄", "ゴールド歯のヒーロー", "골드 치아 히어로", "بطل الأسنان الذهبي", "Héroe Dental Oro", "Héros Dentaire d'Or", "Goldener Zahnheld"],

    # Encyclopedia Tabs & Anatomy
    "lab.tab.anatomy": ["Inside a Tooth", "牙齿内部", "牙齒內部", "歯のしくみ", "치아 구조", "داخل السن", "Anatomía", "Anatomie", "Zahnaufbau"],
    "lab.tab.sugar": ["Sugar & Acid Lab", "糖酸实验室", "糖酸實驗室", "おやつ実験", "당분 실험실", "مختبر السكر", "Labo Azúcar", "Labo Sucre", "Zucker-Labor"],
    "lab.tab.quiz": ["Quiz & Badges", "问答与勋章", "問答與勳章", "クイズ＆バッジ", "퀴즈 & 배지", "اختبار وشارات", "Quiz e Insignias", "Quiz & Badges", "Quiz & Orden"],

    "anatomy.enamel.name": ["Enamel", "牙釉质", "牙釉質", "エナメル質", "법랑질", "المينا", "Esmalte", "Émail", "Zahnschmelz"],
    "anatomy.enamel.term": ["Enamel · Hardest tissue in the human body", "Enamel · 人体最坚硬的组织", "Enamel · 人體最堅硬的組織", "エナメル質・体でいちばん硬い組織", "법랑질 · 인체에서 가장 단단한 조직", "المينا · أصلب نسيج في جسم الإنسان", "Esmalte · El tejido más duro del cuerpo", "Émail · Le tissu le plus dur du corps", "Zahnschmelz · Härtestes Gewebe im Körper"],
    "anatomy.enamel.analogy": ["Like a shiny white knight's helmet!", "就像给牙齿戴上的“亮白陶瓷头盔”！", "就像給牙齒戴上的「亮白陶瓷頭盔」！", "ピカピカ白い騎士のヘルメットみたい！", "반짝이는 하얀 기사 투구 같아요!", "مثل خوذة فارس بيضاء لامعة!", "¡Como un casco de caballero blanco brillante!", "Comme un casque de chevalier blanc brillant !", "Wie ein glänzend weißer Ritterhelm!"],
    "anatomy.enamel.detail": [
        "Enamel is harder than bone and protects teeth when chewing. It has no nerves, so tiny cavities don't hurt yet—but acids from sugar can slowly dissolve it.",
        "牙釉质比骨头还硬，保护我们啃苹果和嚼食物。它里面没有神经，所以浅蛀牙一开始不会疼，但糖产生的酸会悄悄腐蚀它。",
        "牙釉質比骨頭還硬，保護我們啃蘋果和嚼食物。它裡面沒有神經，所以淺蛀牙一開始不會疼，但糖產生的酸會悄悄腐蝕它。",
        "骨より硬く噛む力から守ります。神経がないため初期のむし歯は痛みませんが、酸で少しずつ溶けます。",
        "뼈보다 단단해 씹을 때 치아를 지켜줘요. 신경이 없어 초기 충치는 안 아프지만 산에 서서히 녹아요.",
        "المينا أصلب من العظم وتحمي الأسنان عند المضغ. لا تحتوي على أعصاب، لكن أحماض السكر قد تذيبها ببطء.",
        "El esmalte es más duro que el hueso. No tiene nervios, por eso las caries iniciales no duelen, pero el ácido lo disuelve.",
        "L'émail est plus dur que l'os. Sans nerfs, les débuts de carie sont indolores, mais l'acide l'attaque.",
        "Zahnschmelz ist härter als Knochen. Er hat keine Nerven, aber Säure aus Zucker greift ihn langsam an."
    ],

    "anatomy.dentin.name": ["Dentin", "牙本质", "牙本質", "象牙質", "상아질", "العاج", "Dentina", "Dentine", "Dentin"],
    "anatomy.dentin.term": ["Dentin · Sensitive yellow cushion layer", "Dentin · 带微细小管的淡黄缓冲层", "Dentin · 帶微細小管的淡黃緩衝層", "象牙質・冷たさを伝える黄色い層", "상아질 · 시림을 느끼는 노란 완충층", "العاج · طبقة صفراء حساسة", "Dentina · Capa amarilla sensible", "Dentine · Couche jaune sensible", "Dentin · Empfindliche Schutzschicht"],
    "anatomy.dentin.analogy": ["Like a bouncy sponge full of tiny signal tunnels!", "就像布满微小传声管道的“黄色海绵垫”！", "就像布滿微小傳聲管道的「黃色海綿墊」！", "小さなトンネルが並んだクッションみたい！", "작은 신호 통로가 가득한 노란 스펀지 같아요!", "مثل إسفنجة مرنة مليئة بأنابيب إشارة دقيقة!", "¡Como una esponja llena de túneles diminutos!", "Comme une éponge pleine de minuscules tunnels !", "Wie ein Schwamm voller winziger Signal-Röhrchen!"],
    "anatomy.dentin.detail": [
        "Dentin sits under enamel and absorbs chewing shock. Because its tiny tubules lead toward the nerve, cavities reaching dentin make teeth sensitive to cold or sweets.",
        "牙本质藏在牙釉质下面，能缓冲咬东西的冲击力。因为它有成千上万根小管通往牙神经，蛀到这里吃冰激凌或甜食就会酸酸的！",
        "牙本質藏在牙釉質下面，能緩衝咬東西的衝擊力。因為它有成千上萬根小管通往牙神經，蛀到這裡吃冰淇淋或甜食就會酸酸的！",
        "エナメル質の下で衝撃をやわらげます。神経へつながる細い管があるため、ここに達すると冷たい物がしみます。",
        "법랑질 아래에서 충격을 흡수해요. 신경으로 이어진 미세관이 있어 여기까지 썩으면 차가운 게 시려요.",
        "يقع العاج تحت المينا ويمتص صدمات المضغ. عندما يصل التسوس إليه تشعر الأسنان بالتحسس من البارد أو الحلو.",
        "La dentina absorbe golpes al masticar. Sus túbulos conectan con el nervio, causando sensibilidad al frío o dulce.",
        "La dentine amortit la mastication. Ses minuscules tubes mènent au nerf, rendant la dent sensible au froid.",
        "Dentin federt das Kauen ab. Seine feinen Kanälchen führen zum Nerv—deshalb ziept Kälte bei tieferer Karies."
    ],

    "anatomy.pulp.name": ["Pulp", "牙髓", "牙髓", "歯髄（神経）", "치수(신경)", "اللب", "Pulpa", "Pulpe", "Zahnmark"],
    "anatomy.pulp.term": ["Dental Pulp · Nerves & blood vessels", "Dental Pulp · 牙神经与微血管中心", "Dental Pulp · 牙神經與微血管中心", "歯髄・神経と血管の司令室", "치수 · 신경과 혈관의 생명 중심", "لب السن · الأعصاب والأوعية الدموية", "Pulpa Dental · Nervios y vasos", "Pulpe Dentaire · Nerfs et vaisseaux", "Pulpa · Nerven & Blutgefäße"],
    "anatomy.pulp.analogy": ["Like the warm beating heart & alarm center of the tooth!", "就像牙齿里温暖跳动的“生命心脏和警报中心”！", "就像牙齒裡溫暖跳動的「生命心臟和警報中心」！", "歯のあたたかい心臓と警報センター！", "치아 속 따뜻한 심장이자 경보 센터예요!", "مثل القلب الدافئ ومركز الإنذار داخل السن!", "¡Como el corazón cálido y centro de alarma del diente!", "Comme le cœur chaud et le centre d'alerte de la dent !", "Wie das kleine Herz und die Alarmzentrale des Zahns!"],
    "anatomy.pulp.detail": [
        "Dental pulp brings nutrients to keep the tooth alive and sends warning signals when something is too hot, too cold, or injured.",
        "牙髓里住着血管和神经，每天给牙齿送营养；当牙齿太烫、太冰或蛀洞太深时，它就会拉响“牙疼警报”提醒我们去看牙医！",
        "牙髓裡住著血管和神經，每天給牙齒送營養；當牙齒太燙、太冰或蛀洞太深時，它就會拉響「牙疼警報」提醒我們去看牙醫！",
        "歯に栄養を届け、熱さや冷たさ、深いむし歯の危険を痛みで知らせてくれる大切な場所です。",
        "혈관과 신경이 치아에 영양을 주고, 너무 뜨겁거나 충치가 깊을 때 통증 경보를 울려줘요.",
        "يغذي اللب السن ليبقى حياً، ويرسل إشارات تنبيه عند الحرارة أو البرودة الشديدة أو التسوس العميق.",
        "La pulpa nutre al diente para mantenerlo vivo y avisa con dolor si algo está muy frío, caliente o dañado.",
        "La pulpe nourrit la dent et envoie un signal d'alerte quand une carie ou un choc la menace.",
        "Das Zahnmark versorgt den Zahn mit Nährstoffen und warnt bei Gefahr mit Schmerzsignalen."
    ],

    "anatomy.gingiva.name": ["Gums", "牙龈", "牙齦", "歯ぐき", "잇몸", "اللثة", "Encías", "Gencives", "Zahnfleisch"],
    "anatomy.gingiva.term": ["Gingiva · Protective pink tissue collar", "Gingiva · 紧密包裹牙颈部的粉红护圈", "Gingiva · 緊密包裹牙頸部的粉紅護圈", "歯肉・歯の根元を守るピンクの組織", "치은 · 치아를 감싸는 분홍 보호막", "اللثة · النسيج الوردي الواقي", "Encía · Tejido rosa protector", "Gencive · Tissu rose protecteur", "Gingiva · Schützendes Zahnfleisch"],
    "anatomy.gingiva.analogy": ["Like a cozy pink scarf hugging every tooth!", "就像一条紧紧抱住每颗牙齿的“粉红暖围巾”！", "就像一條緊緊抱住每顆牙齒的「粉紅暖圍巾」！", "歯をぎゅっと包むピンクのマフラーみたい！", "치아를 꼭 안아주는 분홍 목도리 같아요!", "مثل وشاح وردي دافئ يحتضن كل سن!", "¡Como una bufanda rosa que abraza cada diente!", "Comme une écharpe rose qui enlace chaque dent !", "Wie ein gemütlicher rosa Schal um jeden Zahn!"],
    "anatomy.gingiva.detail": [
        "Healthy gums are light pink and snug around teeth. If plaque builds up at the gumline, gums turn red, puffy, and may bleed when brushing.",
        "健康的牙龈是淡淡的粉红色、紧紧贴着牙齿。如果牙龈边缘总有牙菌斑，牙龈就会红肿发炎、刷牙容易出血。",
        "健康的牙齦是淡淡的粉紅色、緊緊貼著牙齒。如果牙齦邊緣總有牙菌斑，牙齦就會紅腫發炎、刷牙容易出血。",
        "健康な歯ぐきは薄いピンク色。歯の根元に歯垢がたまると赤く腫れて出血しやすくなります。",
        "건강한 잇몸은 연분홍색이에요. 치태가 쌓이면 빨갛게 붓고 양치할 때 피가 날 수 있어요.",
        "اللثة السليمة وردية فاتحة ومتماسكة. تراكم البلاك عند حافتها يجعلها حمراء ومنتفخة وقد تنزف.",
        "Las encías sanas son rosadas y firmes. Si se acumula placa, se enrojecen, inflaman y sangran.",
        "Des gencives saines sont roses et fermes. La plaque les rend rouges, gonflées et sensibles.",
        "Gesundes Zahnfleisch ist blassrosa und fest. Plaque macht es rot, geschwollen und empfindlich."
    ],

    "anatomy.root.name": ["Root & Ligament", "牙根与牙周膜", "牙根與牙周膜", "歯根と歯根膜", "치근과 치주인대", "الجذر والأربطة", "Raíz y Ligamento", "Racine & Ligament", "Wurzel & Halteband"],
    "anatomy.root.term": ["Cementum & Periodontal Ligament", "牙骨质、牙周膜与牙槽骨", "牙骨質、牙周膜與牙槽骨", "セメント質・歯根膜・歯槽骨", "백악질·치주인대·치조골", "الملاط والرباط اللثوي", "Cemento y Ligamento Periodontal", "Cément et Ligament Parodontal", "Wurzelzement & Halteapparat"],
    "anatomy.root.analogy": ["Like tree roots suspended in a bouncy hammock!", "就像扎在弹性小吊床里的“大树牙根”！", "就像扎在彈性小吊床裡的「大樹牙根」！", "木の根っこを支えるハンモックみたい！", "탄력 있는 해먹에 매달린 나무뿌리 같아요!", "مثل جذور شجرة معلّقة في أرجوحة مرنة!", "¡Como raíces de árbol en una hamaca elástica!", "Comme des racines d'arbre dans un hamac souple !", "Wie Baumwurzeln in einer elastischen Hängematte!"],
    "anatomy.root.detail": [
        "Hidden beneath the gums, roots anchor teeth in jawbone via elastic fibers. When permanent teeth grow underneath, baby tooth roots naturally dissolve so they wiggle out!",
        "藏在牙龈下面的牙根通过弹性纤维牢牢固定在颌骨里。等换牙时，乳牙的牙根会被慢慢吸收变短，牙齿就自然松动掉落啦！",
        "藏在牙齦下面的牙根通過彈性纖維牢牢固定在頜骨裡。等換牙時，乳牙的牙根會被慢慢吸收變短，牙齒就自然鬆動掉落啦！",
        "歯ぐきの下で歯をしっかり支えます。生え変わりの時、乳歯の根は自然に吸収されてグラグラ抜けます！",
        "잇몸 아래 치근이 턱뼈에 치아를 고정해요. 영구치가 올라오면 유치 뿌리가 자연스레 녹아 흔들려요!",
        "تثبّت الجذور الأسنان في عظم الفك بألياف مرنة. وعند نمو الأسنان الدائمة تذوب جذور الأسنان اللبنية طبيعياً!",
        "Las raíces anclan el diente al hueso. Cuando crece el diente permanente, la raíz del de leche se absorbe y afloja.",
        "Les racines ancrent la dent dans l'os. À l'arrivée de la dent définitive, la racine de lait se résorbe naturellement !",
        "Wurzeln verankern den Zahn im Kiefer. Wächst der bleibende Zahn nach, löst sich die Milchzahnwurzel auf!"
    ],

    # Sugar-Acid Stephan Curve Simulator
    "sim.ph_title": ["Mouth Acidity (Stephan Curve)", "口腔酸碱度（实时模拟）", "口腔酸鹼度（即時模擬）", "お口のpH（ステファン曲線）", "입속 산성도 (스테판 곡선)", "حموضة الفم (منحنى ستيفان)", "Acidez Bucal (Curva Stephan)", "Acidité Buccale (Courbe Stephan)", "Mund-pH (Stephan-Kurve)"],
    "sim.critical_badge": ["Safe > pH %@", "安全线 > pH %@", "安全線 > pH %@", "安全 > pH %@", "안전 > pH %@", "آمن > pH %@", "Seguro > pH %@", "Sûr > pH %@", "Sicher > pH %@"],
    "sim.armor_on": ["Fluoride Armor ON", "涂氟铠甲已开启", "塗氟鎧甲已開啟", "フッ素バリアON", "불소 갑옷 ON", "درع الفلورايد مفعل", "Escudo Flúor ON", "Bouclier Fluor ON", "Fluorid-Schild AN"],
    "sim.feed_prompt": ["Tap a snack or drink to watch what bacteria do:", "点一种零食或饮料，观察口腔细菌和 pH 变化：", "點一種零食或飲料，觀察口腔細菌和 pH 變化：", "おやつを選んで細菌とpHの変化を見てみよう：", "간식이나 음료를 눌러 세균과 pH 변화를 봐요:", "اختر وجبة أو مشروباً وشاهد ماذا تفعل البكتيريا:", "Elige un snack o bebida y observa las bacterias:", "Choisis un goûter et observe les bactéries :", "Wähle einen Snack und beobachte die Bakterien:"],
    "sim.food.lollipop": ["Sweet Candy", "棒棒糖", "棒棒糖", "あまいアメ", "달콤한 사탕", "حلوى سكرية", "Caramelo", "Sucette", "Lutscher"],
    "sim.food.soda": ["Fizzy Soda", "甜汽水", "甜汽水", "甘い炭酸", "탄산음료", "مشروب غازي", "Refresco", "Soda Sucré", "Limonade"],
    "sim.food.apple": ["Crunchy Apple", "脆苹果", "脆蘋果", "シャキッとリンゴ", "아삭한 사과", "تفاحة مقرمشة", "Manzana", "Pomme", "Knack-Apfel"],
    "sim.food.water": ["Plain Water", "白开水", "白開水", "お水", "맹물", "ماء نقي", "Agua", "Eau Plate", "Wasser"],
    "sim.action_brush": ["Brush Teeth", "立刻刷牙", "立刻刷牙", "歯をみがく", "양치하기", "تنظيف بالفرشاة", "Cepillar", "Brosser", "Zähne putzen"],
    "sim.action_fluoride": ["Wear Fluoride", "穿涂氟铠甲", "穿塗氟鎧甲", "フッ素バリア", "불소 갑옷", "ارتدِ الفلورايد", "Usar Flúor", "Mettre Fluor", "Fluorid-Schild"],
    "sim.action_armor_active": ["Armor Active ✓", "涂氟铠甲生效 ✓", "塗氟鎧甲生效 ✓", "バリア発動中 ✓", "불소 갑옷 적용 ✓", "الدرع مفعل ✓", "Escudo Activo ✓", "Bouclier Actif ✓", "Schild aktiv ✓"],
    "sim.status.neutral": [
        "Calm & safe! Saliva keeps mouth pH near 7.0 so enamel stays rock-solid.",
        "现在很安全！唾液把口腔 pH 保持在 7.0 左右，牙釉质坚硬又健康。",
        "現在很安全！唾液把口腔 pH 保持在 7.0 左右，牙釉質堅硬又健康。",
        "いまは安全！唾液がお口を中性(pH 7.0)に保って歯を守っているよ。",
        "지금은 안전해요! 침이 입속을 중성(pH 7.0)으로 지켜줘요.",
        "الوضع آمن! يحافظ اللعاب على pH قريب من 7.0 فتبقى المينا قوية.",
        "¡Todo seguro! La saliva mantiene el pH cerca de 7.0 y el esmalte fuerte.",
        "Tout va bien ! La salive garde le pH près de 7,0 et l'émail solide.",
        "Alles sicher! Speichel hält den pH-Wert bei 7,0 und den Schmelz stark."
    ],
    "sim.status.acid_attack": [
        "Acid Alert! Sugar feeds plaque bacteria, dropping pH below 5.5 and dissolving enamel minerals!",
        "产酸警报！口腔里的变形链球菌吃糖后大量产酸，pH 跌破 5.5，牙釉质正在流失矿物质！快喝水或刷牙！",
        "產酸警報！口腔裡的變形鏈球菌吃糖後大量產酸，pH 跌破 5.5，牙釉質正在流失礦物質！快喝水或刷牙！",
        "酸アタック！細菌が糖を食べて酸を出しpHが5.5以下に！歯が溶け始めているよ！",
        "산 공격 경보! 세균이 당분을 먹고 산을 만들어 pH가 5.5 아래로 떨어졌어요!",
        "تنبيه حمضي! تتغذى البكتيريا على السكر فينخفض pH تحت 5.5 وتبدأ المينا بفقدان معادنها!",
        "¡Alerta ácida! Las bacterias convierten el azúcar en ácido y bajan el pH de 5.5.",
        "Alerte acide ! Les bactéries changent le sucre en acide sous pH 5,5 et attaquent l'émail !",
        "Säure-Alarm! Bakterien machen aus Zucker Säure—unter pH 5,5 löst sich Schmelz!"
    ],
    "sim.status.armor_protected": [
        "Fluoride Armor held strong! Fluorapatite lowers the danger line to pH 4.5, protecting enamel!",
        "涂氟铠甲立大功！涂氟形成的氟磷灰石把脱矿警戒线降到了 pH 4.5，成功挡住了酸液攻击！",
        "塗氟鎧甲立大功！塗氟形成的氟磷灰石把脫礦警戒線降到了 pH 4.5，成功擋住了酸液攻擊！",
        "フッ素バリアが守ったよ！危険ラインがpH 4.5まで下がって歯が溶けにくくなるんだ！",
        "불소 갑옷이 지켜냈어요! 위험 기준이 pH 4.5로 낮아져 산 공격을 막아줬어요!",
        "صمد درع الفلورايد! يخفض الفلورايد خط الخطر إلى pH 4.5 فيحمي المينا!",
        "¡El escudo de flúor resistió! Baja el punto crítico a pH 4.5 protegiendo el esmalte.",
        "Le bouclier au fluor a tenu ! Il abaisse le seuil critique à pH 4,5 !",
        "Der Fluorid-Schild hält! Er senkt die kritische Grenze auf pH 4,5!"
    ],
    "sim.status.crunchy_snack": [
        "Nice choice! Crunchy fruits boost saliva flow, which naturally washes teeth and balances pH.",
        "好选择！耐嚼的脆苹果能刺激健康唾液分泌，自然冲刷牙面、帮颌骨发育！",
        "好選擇！耐嚼的脆蘋果能刺激健康唾液分泌，自然沖刷牙面、幫頜骨發育！",
        "いい選択！シャキシャキ噛むと唾液がたくさん出てお口をきれいにしてくれるよ。",
        "좋은 선택! 아삭한 과일을 씹으면 침이 잘 나와 치아를 자연스럽게 씻어줘요.",
        "اختيار رائع! الأطعمة المقرمشة تحفّز اللعاب لتنظيف الأسنان وتوازن الحموضة.",
        "¡Buena elección! Las frutas crujientes estimulan la saliva que protege los dientes.",
        "Bon choix ! Croquer une pomme stimule la salive protectrice.",
        "Gute Wahl! Knackiges Obst regt den schützenden Speichelfluss an."
    ],
    "sim.status.water_rinse": [
        "Refreshing! Drinking plain water washes away sugars and brings oral pH back toward safe neutral.",
        "真清爽！喝口白开水漱漱口，立刻冲走残余糖分、把口腔 pH 拉回安全区！",
        "真清爽！喝口白開水漱漱口，立刻沖走殘餘糖分、把口腔 pH 拉回安全區！",
        "すっきり！お水でうがいすると糖分が流れてpHが安全な数値へ戻るよ！",
        "상쾌해요! 맹물로 헹구면 당분이 씻겨 내려가고 pH가 안전하게 돌아와요!",
        "منعش! شرب الماء النقي يغسل السكريات ويعيد الحموضة إلى المستوى الآمن.",
        "¡Refrescante! El agua limpia el azúcar y devuelve el pH a un nivel seguro.",
        "Rafraîchissant ! L'eau rince le sucre et ramène le pH dans la zone sûre.",
        "Erfrischend! Wasser spült Zucker weg und bringt den pH-Wert zurück ins Sichere."
    ],
    "sim.status.brushed": [
        "Spotless! Brushing removed plaque bacteria and restored tooth-safe neutral pH 7.0!",
        "一尘不染！刷牙赶走了产酸细菌，口腔瞬间回到最健康的 pH 7.0！",
        "一塵不染！刷牙趕走了產酸細菌，口腔瞬間回到最健康的 pH 7.0！",
        "ピカピカ！歯みがきで細菌を落として安全なpH 7.0に戻ったよ！",
        "반짝반짝! 양치로 세균을 없애고 안전한 pH 7.0으로 회복했어요!",
        "نظافة مثالية! أزالت الفرشاة البكتيريا وأعادت الفم إلى pH 7.0 الآمن!",
        "¡Impecable! El cepillado eliminó las bacterias y restauró el pH 7.0.",
        "Impeccable ! Le brossage a chassé les bactéries et rétabli pH 7,0 !",
        "Blitzsauber! Putzen entfernt Bakterien und stellt pH 7,0 wieder her!"
    ],
    "sim.status.fluoride_on": [
        "Fluoride Armor activated! Enamel now resists acids all the way down to pH 4.5.",
        "涂氟铠甲激活！牙齿现在拥有超强防酸盾，直到 pH 4.5 才怕酸哦！",
        "塗氟鎧甲激活！牙齒現在擁有超強防酸盾，直到 pH 4.5 才怕酸喔！",
        "フッ素バリア発動！pH 4.5まで酸に負けない強い歯になったよ！",
        "불소 갑옷 발동! 이제 pH 4.5까지 산을 견딜 수 있어요!",
        "تم تفعيل درع الفلورايد! تقاوم المينا الآن الأحماض حتى pH 4.5.",
        "¡Escudo de flúor activo! Ahora el esmalte resiste ácidos hasta pH 4.5.",
        "Bouclier fluor activé ! L'émail résiste désormais jusqu'à pH 4,5.",
        "Fluorid-Schild aktiv! Der Schmelz hält jetzt bis pH 4,5 stand."
    ],

    # Quiz & Badges UI
    "quiz.progress_fmt": ["Solved %d / %d", "已答对 %d / %d 题", "已答對 %d / %d 題", "%d / %d 問クリア", "%d / %d 문제 해결", "تم حل %d / %d", "Resueltas %d / %d", "Réussies %d / %d", "Gelöst %d / %d"],
    "quiz.correct_title": ["Spot on! True Dental Hero!", "答对啦！真是个护牙小博士！", "答對啦！真是個護牙小博士！", "大正解！歯の博士だね！", "정답이에요! 치아 박사님!", "إجابة صحيحة! بطل أسنان حقيقي!", "¡Exacto! ¡Todo un héroe dental!", "Bravo ! Vrai héros des dents !", "Volltreffer! Echter Zahnheld!"],
    "quiz.try_remember_title": ["Good try! Here's the science:", "差点就对啦！来看看科学小知识：", "差點就對啦！來看看科學小知識：", "おしい！科学のヒミツを見てみよう：", "아쉬워요! 과학 상식을 확인해요:", "محاولة جيدة! إليك الحقيقة العلمية:", "¡Buen intento! Mira la ciencia:", "Bien essayé ! Voici la science :", "Guter Versuch! Hier ist die Wissenschaft:"],
    "quiz.prev": ["Prev", "上一题", "上一題", "まえへ", "이전", "السابق", "Anterior", "Précédent", "Zurück"],
    "quiz.next": ["Next", "下一题", "下一題", "つぎへ", "다음", "التالي", "Siguiente", "Suivant", "Weiter"],
    "badges.wall_title": ["Clinic Hero Badges", "护牙英雄勋章墙", "護牙英雄勳章牆", "クリニック・バッジ集", "치과 히어로 배지", "شارات بطل العيادة", "Insignias de la Clínica", "Badges de la Clinique", "Klinik-Abzeichen"],

    # 12 Kids Dental Science Quizzes
    "quiz.q1.prompt": ["How many baby teeth do children normally have?", "小朋友正常情况下一共有多少颗乳牙？", "小朋友正常情況下一共有多少顆乳牙？", "子どもの乳歯は全部で何本あるかな？", "어린이의 유치는 보통 몇 개일까요?", "كم عدد الأسنان اللبنية لدى الأطفال عادةً؟", "¿Cuántos dientes de leche tienen los niños normalmente?", "Combien de dents de lait ont les enfants ?", "Wie viele Milchzähne haben Kinder normalerweise?"],
    "quiz.q1.opt0": ["12 teeth", "12 颗", "12 顆", "12本", "12개", "12 سناً", "12 dientes", "12 dents", "12 Zähne"],
    "quiz.q1.opt1": ["20 teeth", "20 颗", "20 顆", "20本", "20개", "20 سناً", "20 dientes", "20 dents", "20 Zähne"],
    "quiz.q1.opt2": ["32 teeth", "32 颗", "32 顆", "32本", "32개", "32 سناً", "32 dientes", "32 dents", "32 Zähne"],
    "quiz.q1.explain": ["Children have 20 baby teeth (10 top, 10 bottom). Adults later have 28–32 permanent teeth!", "小朋友有 20 颗乳牙（上排 10 颗、下排 10 颗），长大换完恒牙后会有 28–32 颗！", "小朋友有 20 顆乳牙（上排 10 顆、下排 10 顆），長大換完恆牙後會有 28–32 顆！", "乳歯は上下10本ずつの合計20本。大人の永久歯は28〜32本になります！", "유치는 위아래 10개씩 총 20개이고, 어른 영구치는 28~32개예요!", "يمتلك الأطفال 20 سناً لبنياً (10 علوية و10 سفلية)، بينما يمتلك الكبار 28–32 سناً دائماً.", "Los niños tienen 20 dientes de leche (10 arriba y 10 abajo). Los adultos tienen 28–32.", "Les enfants ont 20 dents de lait (10 en haut, 10 en bas), puis 28 à 32 dents définitives.", "Kinder haben 20 Milchzähne (10 oben, 10 unten). Erwachsene haben 28–32 Zähne."],

    "quiz.q2.prompt": ["How long should you brush your teeth each time?", "每次刷牙应该认真刷多久才够干净？", "每次刷牙應該認真刷多久才夠乾淨？", "1回の歯みがきはどれくらい磨くのがベスト？", "양치는 한 번에 얼마나 해야 깨끗할까요?", "كم دقيقة يجب تنظيف الأسنان في كل مرة؟", "¿Cuánto tiempo debes cepillarte los dientes cada vez?", "Combien de temps faut-il se brosser les dents ?", "Wie lange sollte man jedes Mal Zähne putzen?"],
    "quiz.q2.opt0": ["2 full minutes", "整整 2 分钟", "整整 2 分鐘", "しっかり2分間", "꼭 2분 동안", "دقيقتان كاملتان", "2 minutos completos", "2 minutes complètes", "Volle 2 Minuten"],
    "quiz.q2.opt1": ["15 seconds", "15 秒随便刷两下", "15 秒隨便刷兩下", "15秒だけ", "15초만", "15 ثانية", "15 segundos", "15 secondes", "15 Sekunden"],
    "quiz.q2.opt2": ["10 minutes", "10 分钟", "10 分鐘", "10分間", "10분", "10 دقائق", "10 minutos", "10 minutes", "10 Minuten"],
    "quiz.q2.explain": ["Brushing gently for 2 minutes morning and night gives every tooth surface enough time to get clean!", "早晚各轻柔刷满 2 分钟，才能把牙齿的外面、里面和咬合面都照顾到！", "早晚各輕柔刷滿 2 分鐘，才能把牙齒的外面、裡面和咬合面都照顧到！", "朝晩2分間やさしく磨くことで、表も裏も噛む面もきれいにできます！", "아침저녁 2분씩 부드럽게 닦아야 치아 모든 면이 깨끗해져요!", "التفريش اللطيف لمدة دقيقتين صباحاً ومساءً يمنح كل سطح وقتاً كافياً للنظافة.", "¡2 minutos mañana y noche permiten limpiar bien todas las caras de cada diente!", "2 minutes matin et soir permettent de nettoyer chaque face de chaque dent !", "2 Minuten morgens und abends reichen, um jede Zahnfläche gründlich zu reinigen!"],

    "quiz.q3.prompt": ["How much fluoride toothpaste should kids ages 3–6 use?", "3～6 岁小朋友每次应该挤多少含氟牙膏？", "3～6 歲小朋友每次應該擠多少含氟牙膏？", "3〜6歳のフッ素入り歯みがき粉の量は？", "3~6세 어린이의 불소 치약 적정량은?", "ما كمية معجون الفلورايد المناسبة للأطفال بعمر 3–6 سنوات؟", "¿Cuánta pasta con flúor deben usar los niños de 3 a 6 años?", "Quelle quantité de dentifrice fluoré pour les 3-6 ans ?", "Wie viel Fluorid-Zahnpasta brauchen Kinder von 3–6 Jahren?"],
    "quiz.q3.opt0": ["Cover the whole brush head", "挤满整个牙刷头", "擠滿整個牙刷頭", "ブラシいっぱい", "칫솔모 가득", "تغطية كامل الفرشاة", "Cubrir todo el cepillo", "Tout le long de la brosse", "Die ganze Bürste voll"],
    "quiz.q3.opt1": ["Half a tube", "挤半管", "擠半管", "チューブ半分", "치약 반 통", "نصف الأنبوب", "Medio tubo", "Un demi-tube", "Eine halbe Tube"],
    "quiz.q3.opt2": ["One small pea-sized dot", "一颗小豌豆大小", "一顆小豌豆大小", "小さなグリーンピース1粒", "작은 완두콩 크기", "حجم حبة بازلاء صغيرة", "Tamaño de un guisante", "La taille d'un petit pois", "Eine kleine Erbsengröße"],
    "quiz.q3.explain": ["Ages 3–6 only need a pea-sized dot (under 3: a rice-grain smear), and remember to spit out the foam!", "3～6 岁只需一颗小豌豆大小（3 岁以下只需大米粒大小），刷完记得把泡沫吐出来哦！", "3～6 歲只需一顆小豌豆大小（3 歲以下只需大米粒大小），刷完記得把泡沫吐出來喔！", "3〜6歳はグリーンピース1粒ほど（3歳未満は米粒ほど）。磨いたらペッと吐き出そう！", "3~6세는 완두콩 크기(3세 미만은 쌀알 크기)면 충분해요. 거품은 꼭 뱉어요!", "يكفي حجم حبة بازلاء صغيرة للأعمار 3–6 سنوات (وحبة أرز لمن دون 3 سنوات)، مع بصق الرغوة.", "Solo hace falta el tamaño de un guisante (menores de 3 años: un grano de arroz) y escupir la espuma.", "La taille d'un petit pois suffit (grain de riz avant 3 ans), et on recrache la mousse !", "Eine Erbsengröße genügt (unter 3 Jahren: Reiskorngröße) und danach ausspucken!"],

    "quiz.q4.prompt": ["Which teeth arrive around age 6 and are NEVER replaced?", "大约 6 岁长出来、一辈子都不会换的是哪颗牙？", "大約 6 歲長出來、一輩子都不會換的是哪顆牙？", "6歳ごろに生えて一生生え変わらない歯は？", "만 6세쯤 나서 평생 바뀌지 않는 치아는?", "أي أسنان تظهر بعمر 6 سنوات ولا تُستبدل أبداً؟", "¿Qué dientes salen a los 6 años y nunca se reemplazan?", "Quelles dents poussent vers 6 ans pour toute la vie ?", "Welche Zähne kommen mit ca. 6 Jahren für immer?"],
    "quiz.q4.opt0": ["Front baby incisors", "最前面的乳门牙", "最前面的乳門牙", "前の乳歯", "앞쪽 유치", "القواطع اللبنية", "Incisivos de leche", "Incisives de lait", "Vordere Milchzähne"],
    "quiz.q4.opt1": ["Six-Year First Permanent Molars", "六龄牙（第一恒磨牙）", "六齡牙（第一恆磨牙）", "6歳臼歯（第一大臼歯）", "6세 어금니(제1대구치)", "أضراس الست سنوات الدائمة", "Molares de los 6 años", "Molaires de 6 ans", "Die 6-Jahr-Molaren"],
    "quiz.q4.opt2": ["Baby canines", "乳尖牙", "乳尖牙", "乳犬歯", "유견치", "الأنياب اللبنية", "Caninos de leche", "Canines de lait", "Milch-Eckzähne"],
    "quiz.q4.explain": ["Six-year molars erupt behind the baby molars—many parents mistake them for baby teeth, so sealants and careful brushing are vital!", "六龄牙悄悄长在最后一颗乳磨牙后面，很多家长会误以为它还会换，所以一定要认真刷并及时做窝沟封闭！", "六齡牙悄悄長在最後一顆乳磨牙後面，很多家長會誤以為它還會換，所以一定要認真刷並及時做窩溝封閉！", "6歳臼歯は乳歯の奥に静かに生える一生の歯！シーラントと丁寧な歯みがきが大切です。", "6세 어금니는 유치 뒤쪽에 조용히 나는 평생 치아예요! 실란트와 꼼꼼한 양치가 꼭 필요해요.", "تظهر أضراس الست سنوات خلف الأضراس اللبنية ولا تُستبدل أبداً، لذا فالسد الوقائي مهم جداً!", "Salen detrás de los molares de leche y son permanentes: ¡cuidarlos y sellarlos es clave!", "Elles poussent derrière les dents de lait et restent à vie : brossage et scellement essentiels !", "Sie wachsen hinter den Milchbackenzähnen und bleiben lebenslang—Versiegelung hilft super!"],

    "quiz.q5.prompt": ["What is the hardest substance in the entire human body?", "人体全身最坚硬的组织是什么？", "人體全身最堅硬的組織是什麼？", "人間の体の中でいちばん硬いものは？", "우리 몸에서 가장 단단한 물질은 무엇일까요?", "ما أصلب مادة في جسم الإنسان بأكمله؟", "¿Cuál es la sustancia más dura del cuerpo humano?", "Quelle est la substance la plus dure du corps humain ?", "Was ist die härteste Substanz im menschlichen Körper?"],
    "quiz.q5.opt0": ["Tooth Enamel", "牙齿外层的牙釉质", "牙齒外層的牙釉質", "歯のエナメル質", "치아 법랑질", "مينا الأسنان", "El esmalte dental", "L'émail des dents", "Der Zahnschmelz"],
    "quiz.q5.opt1": ["Leg bone", "大腿骨", "大腿骨", "足の骨", "다리뼈", "عظم الساق", "El hueso de la pierna", "L'os de la jambe", "Der Beinknochen"],
    "quiz.q5.opt2": ["Fingernails", "手指甲", "手指甲", "つめ", "손톱", "الأظافر", "Las uñas", "Les ongles", "Die Fingernägel"],
    "quiz.q5.explain": ["Enamel is 96% mineral—even harder than bone! Yet acids can still weaken it if plaque isn't cleaned.", "牙釉质 96% 都是矿物质，比骨头还要坚硬！但如果不清理菌斑，细菌产的酸依然会腐蚀它哦。", "牙釉質 96% 都是礦物質，比骨頭還要堅硬！但如果不清理菌斑，細菌產的酸依然會腐蝕它喔。", "エナメル質は骨よりも硬いんです！でも細菌が出す酸には弱いので毎日のケアが大切。", "법랑질은 96%가 미네랄로 뼈보다 단단해요! 그래도 산에는 약하니 양치가 중요해요.", "تتكوّن المينا من 96% معادن وهي أصلب من العظم! لكن الأحماض تضعفها إن لم ننظف البلاك.", "El esmalte es 96% mineral, más duro que el hueso, aunque el ácido puede debilitarlo.", "L'émail est composé à 96 % de minéraux, plus dur que l'os, mais sensible aux acides.", "Zahnschmelz besteht zu 96 % aus Mineralien—härter als Knochen, aber anfällig für Säure."],

    "quiz.q6.prompt": ["Why do cavities form when we eat candy?", "为什么爱吃糖容易长蛀牙？", "為什麼愛吃糖容易長蛀牙？", "甘いものを食べるとむし歯になりやすいのはなぜ？", "사탕을 먹으면 왜 충치가 생길까요?", "لماذا يسبب تناول الحلوى تسوس الأسنان؟", "¿Por qué se forman caries al comer dulces?", "Pourquoi les bonbons causent-ils des caries ?", "Warum verursacht Süßes Karies?"],
    "quiz.q6.opt0": ["Candy freezes teeth", "糖果会把牙齿冻裂", "糖果會把牙齒凍裂", "歯が冷えるから", "사탕이 치아를 얼려서", "الحلوى تجمّد الأسنان", "El dulce congela el diente", "Le sucre gèle les dents", "Süßes friert Zähne ein"],
    "quiz.q6.opt1": ["Tiny worms bite teeth", "有小虫子直接咬牙齿", "有小蟲子直接咬牙齒", "小さな虫がかじるから", "작은 벌레가 갉아먹어서", "ديدان صغيرة تعض الأسنان", "Gusanos muerden el diente", "Des vers mangent la dent", "Kleine Würmer beißen"],
    "quiz.q6.opt2": ["Plaque bacteria turn sugar into acid", "牙菌斑细菌吃糖后产生酸腐蚀牙齿", "牙菌斑細菌吃糖後產生酸腐蝕牙齒", "細菌が糖から酸を作り歯を溶かすから", "치태 세균이 당을 산으로 바꿔 치아를 녹여서", "تحوّل بكتيريا البلاك السكر إلى حمض يذيب السن", "Las bacterias convierten el azúcar en ácido", "Les bactéries transforment le sucre en acide", "Bakterien verwandeln Zucker in Säure"],
    "quiz.q6.explain": ["There are no real worms in teeth! Microscopic plaque bacteria eat sugar and release acids that soften enamel.", "牙齿里其实没有“小虫子”哦！真正的元凶是显微镜下才能看见的产酸细菌，它们吃糖后释放酸液腐蚀牙釉质。", "牙齒裡其實沒有「小蟲子」喔！真正的元兇是顯微鏡下才能看見的產酸細菌，牠們吃糖後釋放酸液腐蝕牙釉質。", "本当に虫がいるわけではなく、目に見えない細菌が糖を分解して出す『酸』が歯を溶かすんです！", "치아에 진짜 벌레가 있는 게 아니라, 세균이 당분을 분해해 만든 산이 법랑질을 녹여요!", "لا توجد ديدان حقيقية! بل بكتيريا مجهرية تأكل السكر وتطلق أحماضاً تضعف المينا.", "¡No hay gusanos! Son bacterias microscópicas que producen ácido al comer azúcar.", "Pas de vrais vers ! Ce sont des bactéries qui produisent de l'acide avec le sucre.", "Es gibt keine echten Würmer—Bakterien produzieren aus Zucker Säure, die den Schmelz angreift."],

    "quiz.q7.prompt": ["Which snack habit is gentler on teeth?", "下面哪种吃零食习惯对牙齿伤害更小？", "下面哪種吃零食習慣對牙齒傷害更小？", "歯にやさしいおやつの食べ方はどっち？", "치아에 덜 해로운 간식 습관은?", "أي عادة للوجبات الخفيفة ألطف على الأسنان؟", "¿Qué hábito de snacks cuida mejor los dientes?", "Quelle habitude de goûter protège mieux les dents ?", "Welche Snack-Gewohnheit schont die Zähne mehr?"],
    "quiz.q7.opt0": ["Sipping sweet juice all afternoon", "整个下午每隔几分钟喝一口甜果汁", "整個下午每隔幾分鐘喝一口甜果汁", "午後じゅう甘いジュースをちびちび飲む", "오후 내내 단 주스를 조금씩 마시기", "شرب العصير المحلى طوال فترة المساء", "Beber jugo dulce toda la tarde", "Siroter du jus sucré tout l'après-midi", "Den ganzen Nachmittag Saft nippen"],
    "quiz.q7.opt1": ["Enjoying a treat at mealtime, then drinking water", "饭后一次吃完，接着喝口白开水", "飯後一次吃完，接著喝口白開水", "食事と一緒に食べてお水を飲む", "식사 때 함께 먹고 물로 헹구기", "تناول الحلوى مع الوجبة ثم شرب الماء", "Comerlo en la comida y luego beber agua", "Le manger au repas puis boire de l'eau", "Zum Essen genießen und dann Wasser trinken"],
    "quiz.q7.opt2": ["Eating sticky candy right before sleep", "睡前刚刷完牙又吃黏牙糖", "睡前剛刷完牙又吃黏牙糖", "寝る直前にキャラメルを食べる", "자기 직전에 끈적한 사탕 먹기", "أكل حلوى لزجة قبل النوم مباشرة", "Comer dulces pegajosos antes de dormir", "Manger un bonbon collant avant de dormir", "Klebrige Bonbons direkt vorm Schlafen"],
    "quiz.q7.explain": ["Frequent snacking keeps acid attacks going nonstop! Having sweets with meals and rinsing with water protects enamel.", "频繁吃甜食会让口腔反复处于酸性攻击状态！把点心安排在正餐后一次吃完并喝白开水，伤害小得多。", "頻繁吃甜食會讓口腔反覆處於酸性攻擊狀態！把點心安排在正餐後一次吃完並喝白開水，傷害小得多。", "ダラダラ食べは酸の攻撃が続きます。食事とまとめ、お水で流すのが歯にやさしいよ！", "자주 조금씩 먹으면 산 공격이 계속돼요! 식사 때 한 번에 먹고 물을 마시는 게 훨씬 좋아요.", "تكرار السكريات يبقي الهجوم الحمضي مستمراً! تناولها مع الوجبة ثم شرب الماء يحمي المينا.", "Picar todo el día mantiene el ataque ácido. ¡Mejor con las comidas y enjuagando con agua!", "Grignoter sans arrêt prolonge l'attaque acide. Mieux vaut au repas puis boire de l'eau !", "Dauernaschen hält Säureangriffe am Laufen—lieber zum Essen und danach Wasser trinken!"],

    "quiz.q8.prompt": ["How do you clean tight spaces between two touching teeth?", "两颗紧挨着的牙缝里藏了残渣，应该用什么清理？", "兩顆緊挨著的牙縫裡藏了殘渣，應該用什麼清理？", "歯と歯のせまいすき間は何できれいにする？", "딱 붙은 치아 사이는 무엇으로 닦아야 할까요?", "كيف ننظف الفراغات الضيقة بين الأسنان المتلاصقة؟", "¿Cómo limpias los espacios estrechos entre los dientes?", "Comment nettoyer entre deux dents serrées ?", "Wie reinigt man enge Zahnzwischenräume?"],
    "quiz.q8.opt0": ["Dental floss (with parent help)", "儿童牙线或牙线棒（可请家长帮忙）", "兒童牙線或牙線棒（可請家長幫忙）", "デンタルフロス（おとなと一緒に）", "치실 (부모님 도움과 함께)", "خيط الأسنان (بمساعدة الوالدين)", "Hilo dental (con ayuda de un adulto)", "Fil dentaire (avec l'aide d'un adulte)", "Zahnseide (mit Hilfe der Eltern)"],
    "quiz.q8.opt1": ["A sharp toothpick", "尖尖的牙签硬戳", "尖尖的牙籤硬戳", "とがったつまようじ", "뾰족한 이쑤시개", "عود أسنان حاد", "Un palillo afilado", "Un cure-dent pointu", "Ein spitzer Zahnstocher"],
    "quiz.q8.opt2": ["Ignore it forever", "不管它让它自己掉", "不管它讓它自己掉", "そのままにする", "그냥 두기", "تجاهلها للأبد", "Ignorarlo", "L'ignorer", "Einfach ignorieren"],
    "quiz.q8.explain": ["Toothbrush bristles can't fit between touching teeth. Gentle flossing prevents hidden interproximal cavities!", "牙刷刷毛很难伸进紧贴的牙缝里，轻轻使用牙线就能把缝里的菌斑带出来，预防隐匿邻面龋！", "牙刷刷毛很難伸進緊貼的牙縫裡，輕輕使用牙線就能把縫裡的菌斑帶出來，預防隱匿鄰面齲！", "歯ブラシの届かないすき間はフロスが活躍！隠れむし歯をしっかり防ぎます。", "칫솔이 닿지 않는 치아 사이는 치실로 닦아야 숨은 충치를 예방할 수 있어요!", "لا تصل شعيرات الفرشاة بين الأسنان المتلاصقة؛ الخيط اللطيف يمنع التسوس المخفي!", "El cepillo no llega entre los dientes: ¡el hilo dental evita caries ocultas!", "La brosse ne passe pas entre les dents : le fil dentaire évite les caries cachées !", "Borsten kommen nicht in enge Lücken—Zahnseide verhindert versteckte Karies!"],

    "quiz.q9.prompt": ["Can a regular toothbrush remove rock-hard tartar?", "普通的牙刷能把硬邦邦的牙结石刷掉吗？", "普通的牙刷能把硬邦邦的牙結石刷掉嗎？", "かたい歯石はふつうの歯ブラシで落ちるかな？", "딱딱한 치석은 일반 칫솔로 닦아낼 수 있을까요?", "هل تزيل الفرشاة العادية الجير الصلب كالحجر؟", "¿Puede un cepillo normal quitar el sarro duro?", "Une brosse normale peut-elle enlever le tartre dur ?", "Kann eine normale Zahnbürste harten Zahnstein entfernen?"],
    "quiz.q9.opt0": ["Yes, if you scrub super hard", "能，只要使劲横着猛刷就行", "能，只要使勁橫著猛刷就行", "力いっぱいこすれば落ちる", "세게 문지르면 돼요", "نعم، بالفرك القوي جداً", "Sí, frotando muy fuerte", "Oui, en frottant très fort", "Ja, mit ganz festem Schrubben"],
    "quiz.q9.opt1": ["No—tartar needs professional dental scaling", "不能，需要牙医洁牙清除，平时靠刷净菌斑来预防", "不能，需要牙醫潔牙清除，平時靠刷淨菌斑來預防", "いいえ、歯医者さんの専用クリーニングが必要", "아니요, 치과 스케일링이 필요해요", "لا، يحتاج لتنظيف عند طبيب الأسنان", "No, requiere limpieza profesional en el dentista", "Non, il faut un détartrage chez le dentiste", "Nein, dafür braucht es eine Zahnreinigung beim Zahnarzt"],
    "quiz.q9.opt2": ["Only with cold water", "用冷水漱口就能掉", "用冷水漱口就能掉", "冷たい水でうがいするだけ", "찬물로 헹구면 돼요", "بالماء البارد فقط", "Solo con agua fría", "Juste avec de l'eau froide", "Nur mit kaltem Wasser"],
    "quiz.q9.explain": ["Scrubbing too hard only hurts gums! Tartar is calcified plaque, so dentists remove it safely while daily brushing stops it from forming.", "使劲猛刷只会伤到牙龈和牙釉质！已经钙化的牙结石要找牙医安全清除，每天刷净软菌斑就能不让它长出来。", "使勁猛刷只會傷到牙齦和牙釉質！已經鈣化的牙結石要找牙醫安全清除，每天刷淨軟菌斑就能不讓它長出來。", "強くこすると歯ぐきを傷つけます。歯石は歯医者さんにお任せし、毎日の歯みがきで予防しよう！", "세게 닦으면 잇몸만 다쳐요! 이미 생긴 치석은 치과에서 제거하고 평소 양치로 예방해요.", "الفرك العنيف يؤذي اللثة! الجير المتكلس يزيله الطبيب بأمان، والتفريش اليومي يمنع تكونه.", "¡Frotar fuerte lastima las encías! El sarro lo quita el dentista y el cepillado diario evita que aparezca.", "Frotter fort blesse les gencives ! Le dentiste retire le tartre, le brossage l'empêche de se former.", "Festes Schrubben verletzt das Zahnfleisch! Zahnstein entfernt der Zahnarzt, Putzen beugt vor."],

    "quiz.q10.prompt": ["How often should kids visit the dentist for a friendly checkup?", "小朋友最好隔多久去做一次快乐的口腔检查？", "小朋友最好隔多久去做一次快樂的口腔檢查？", "子どもはどのくらいの間隔で歯科検診に行くのがいい？", "어린이는 얼마나 자주 치과 정기 검진을 받는 게 좋을까요?", "كل كم شهر يُنصح بزيارة طبيب الأسنان للفحص الدوري؟", "¿Cada cuánto conviene visitar al dentista para revisión?", "À quelle fréquence faire un bilan chez le dentiste ?", "Wie oft sollten Kinder zur Kontrolle zum Zahnarzt?"],
    "quiz.q10.opt0": ["Only when a tooth hurts badly", "只有牙疼受不了才去", "只有牙疼受不了才去", "ひどく痛くなった時だけ", "아주 아플 때만", "فقط عند الألم الشديد", "Solo cuando duele mucho", "Seulement quand ça fait mal", "Nur bei starken Schmerzen"],
    "quiz.q10.opt1": ["Once every 5 years", "每 5 年去一次", "每 5 年去一次", "5年に1回", "5년에 한 번", "مرة كل 5 سنوات", "Cada 5 años", "Tous les 5 ans", "Alle 5 Jahre"],
    "quiz.q10.opt2": ["About every 6 months", "大约每 6 个月一次", "大約每 6 個月一次", "およそ6か月ごと", "약 6개월마다", "كل 6 أشهر تقريباً", "Cada 6 meses aprox.", "Tous les 6 mois environ", "Etwa alle 6 Monate"],
    "quiz.q10.explain": ["Regular 6-month checkups keep visits easy, gentle, and fun—catching tiny spots long before they ever hurt!", "每半年做一次涂氟和检查，看牙会变成轻松有趣的小体验，把小问题挡在牙疼发生之前！", "每半年做一次塗氟和檢查，看牙會變成輕鬆有趣的小體驗，把小問題擋在牙疼發生之前！", "半年ごとの検診なら、痛くなる前にやさしくチェックできて歯医者さんも怖くないよ！", "6개월마다 정기 검진을 받으면 아프기 전에 미리 지켜서 치과가 무섭지 않아요!", "الفحص كل 6 أشهر يجعل الزيارة سهلة وممتعة ويكشف أي مشكلة قبل أن تسبب ألماً.", "¡Ir cada 6 meses hace la visita fácil y divertida, detectando todo antes de que duela!", "Un bilan tous les 6 mois rend la visite facile et évite les douleurs !", "Halbjährliche Kontrollen bleiben entspannt und entdecken Probleme lange vor Schmerzen!"],

    "quiz.q11.prompt": ["What helps prevent cavities in deep molar chewing grooves?", "什么科学方法能像“屋顶”一样保护大牙深深的窝沟？", "什麼科學方法能像「屋頂」一樣保護大牙深深的窩溝？", "奥歯の深い溝をむし歯から守る科学ケアは？", "어금니의 깊은 홈을 보호하는 과학적인 방법은?", "ما الطريقة العلمية لحماية شقوق الأضراس العميقة؟", "¿Qué protege como un techo los surcos profundos de los molares?", "Qu'est-ce qui protège les sillons profonds des molaires ?", "Was schützt tiefe Furchen der Backenzähne wie ein Dach?"],
    "quiz.q11.opt0": ["Pit-and-fissure sealant", "窝沟封闭", "窩溝封閉", "シーラント（溝のコーティング）", "치아 홈 메우기(실란트)", "السد الوقائي للشقوق", "Sellador de fosas y fisuras", "Scellement des sillons", "Fissurenversiegelung"],
    "quiz.q11.opt1": ["Chewing ice cubes", "天天咬硬冰块", "天天咬硬冰塊", "氷をガリガリ噛む", "얼음 깨물어 먹기", "مضغ مكعبات الثلج", "Masticar cubos de hielo", "Croquer des glaçons", "Eiswürfel kauen"],
    "quiz.q11.opt2": ["Skipping brushing", "不刷大牙", "不刷大牙", "奥歯を磨かない", "어금니 안 닦기", "عدم تنظيف الأضراس", "No cepillar molares", "Ne pas brosser le fond", "Backenzähne auslassen"],
    "quiz.q11.explain": ["Sealants are painless protective coatings cured with blue light that smooth out deep molar grooves!", "窝沟封闭完全不疼、不用磨牙！涂上保护树脂照一下蓝光，就能把深窝沟填光滑，大大减少大牙蛀牙！", "窩溝封閉完全不疼、不用磨牙！塗上保護樹脂照一下藍光，就能把深窩溝填光滑，大大減少大牙蛀牙！", "シーラントは削らず痛くなく、青い光で溝をなめらかにしてむし歯を大きく減らします！", "실란트는 치아를 깎지 않고 아프지도 않아요! 파란 빛으로 굳혀 깊은 홈의 충치를 막아줘요.", "السد الوقائي غير مؤلم ويُصلّب بالضوء الأزرق لتنعيم الشقوق العميقة وحمايتها!", "¡El sellador es indoloro, se endurece con luz azul y alisa los surcos profundos!", "Le scellement est indolore, durci à la lampe bleue, et lisse les sillons profonds !", "Eine Versiegelung tut nicht weh, härtet mit Blaulicht und schützt tiefe Furchen!"],

    "quiz.q12.prompt": ["How should you brush near your gums?", "刷牙时怎样对待牙龈边缘最科学？", "刷牙時怎樣對待牙齦邊緣最科學？", "歯ぐきのきわはどう磨くのが正しいかな？", "잇몸 경계는 어떻게 닦는 것이 가장 좋을까요?", "كيف ننظف الأسنان قرب حافة اللثة؟", "¿Cómo debes cepillar cerca de las encías?", "Comment brosser près des gencives ?", "Wie putzt man am besten am Zahnfleischrand?"],
    "quiz.q12.opt0": ["Use a hard brush and scrub sideways fast", "用硬毛牙刷使劲左右拉锯", "用硬毛牙刷使勁左右拉鋸", "かたいブラシで強く横みがき", "뻣뻣한 칫솔로 세게 옆으로", "بفرشاة قاسية وفرك جانبي عنيف", "Cepillo duro frotando fuerte", "Brosse dure en frottant fort", "Mit harter Bürste fest schrubben"],
    "quiz.q12.opt1": ["Soft bristles tilted gently in small circles", "用软毛牙刷轻轻画小圆圈或拂刷牙龈沟", "用軟毛牙刷輕輕畫小圓圈或拂刷牙齦溝", "やわらかブラシでやさしく小さくクルクル", "부드러운 칫솔로 살살 작은 원을 그리며", "بشعيرات ناعمة بحركات دائرية لطيفة", "Cerdas suaves en pequeños círculos", "Poils souples en petits cercles doux", "Weiche Borsten in kleinen sanften Kreisen"],
    "quiz.q12.opt2": ["Never touch near the gums", "完全避开牙龈附近不刷", "完全避開牙齦附近不刷", "歯ぐきの近くは一切磨かない", "잇몸 근처는 아예 안 닦기", "عدم لمس قرب اللثة أبداً", "Nunca tocar cerca de encías", "Ne jamais toucher près des gencives", "Den Rand gar nicht putzen"],
    "quiz.q12.explain": ["Plaque loves hiding right along the gumline! Soft bristles in gentle circles clean thoroughly without hurting gums.", "牙菌斑最爱躲在牙齿和牙龈交界处！用软毛牙刷轻轻画圆弧（圆弧刷牙法），既能清掉菌斑又温柔护龈！", "牙菌斑最愛躲在牙齒和牙齦交界處！用軟毛牙刷輕輕畫圓弧（圓弧刷牙法），既能清掉菌斑又溫柔護齦！", "歯と歯ぐきの境目は歯垢がたまりやすい場所。やわらかいブラシでやさしくクルクル磨こう！", "치아와 잇몸 경계에 치태가 잘 쌓여요! 부드러운 칫솔로 작은 원을 그리듯 닦아주세요.", "يختبئ البلاك عند حافة اللثة! الشعيرات الناعمة بحركات دائرية لطيفة تنظفه دون إيذاء اللثة.", "¡La placa se esconde en el borde de la encía! Círculos suaves con cerdas blandas la limpian sin dañar.", "La plaque se cache au bord des gencives : de petits cercles doux aux poils souples nettoient sans irriter !", "Am Zahnfleischrand sammelt sich Plaque—kleine sanfte Kreise mit weichen Borsten reinigen schonend!"],

    # 2-Minute Brushing Helper
    "brush.header_title": [
        "2-Minute Brushing Buddy", "2 分钟趣味刷牙小帮手", "2 分鐘趣味刷牙小幫手", "2分間ハミガキおうえん", "2분 양치 도우미", "رفيق التفريش لدقيقتين", "Ayudante de Cepillado 2m", "Coach Brossage 2 Min", "2-Minuten-Zahnputz-Helfer"
    ],
    "brush.ready_subtitle": [
        "4 zones × 30 seconds each. Tap Start and brush along!", "科学四分区，每区 30 秒！点开始跟着小兔子一起认真刷吧。", "科學四分區，每區 30 秒！點開始跟著小兔子一起認真刷吧。", "4つのエリアを30秒ずつ！スタートを押していっしょに磨こう。", "4구역 × 30초씩! 시작을 눌러 토끼와 함께 닦아요.", "4 مناطق × 30 ثانية لكل منطقة. اضغط ابدأ وفرّش معنا!", "4 zonas × 30 segundos. ¡Pulsa Iniciar y cepilla juntos!", "4 zones × 30 secondes. Appuie sur Démarrer et brosse !", "4 Bereiche × 30 Sekunden. Tippe auf Start und putz mit!"
    ],
    "brush.done_banner": [
        "Woohoo! 2 full minutes complete—sparkling clean teeth!", "耶！刷满 2 分钟啦！记得把泡沫吐出来哦！", "耶！刷滿 2 分鐘啦！記得把泡沫吐出來喔！", "やったね！2分間クリア！あわはペッと吐き出してね！", "야호! 2분 양치 완료! 거품은 꼭 뱉어주세요!", "رائع! أكملت دقيقتين كاملتين—أسنان نظيفة ولامعة!", "¡Genial! ¡2 minutos completos y dientes relucientes!", "Bravo ! 2 minutes complètes pour des dents brillantes !", "Juhu! Volle 2 Minuten geschafft—blitzsaubere Zähne!"
    ],
    "brush.sessions_fmt": [
        "Completed %d sessions", "累计认真刷牙 %d 次", "累計認真刷牙 %d 次", "合計 %d 回クリア", "누적 %d회 양치 완료", "أكملت %d جلسة تفريش", "%d sesiones completadas", "%d brossages réussis", "%d Mal fertig geputzt"
    ],
    "brush.quad.upper_left": [
        "Zone 1 / 4: Upper Left Teeth — gentle small circles!", "第 1 区 / 共 4 区：左上排牙齿——画小圆圈轻轻刷！", "第 1 區 / 共 4 區：左上排牙齒——畫小圓圈輕輕刷！", "エリア1/4：上の左がわ——小さくクルクル磨こう！", "1/4 구역: 왼쪽 윗니 — 작은 원을 그리며 닦아요!", "المنطقة 1/4: الأسنان العلوية اليسرى — دوائر لطيفة!", "Zona 1/4: Arriba izquierda — ¡círculos suaves!", "Zone 1/4 : En haut à gauche — petits cercles doux !", "Zone 1/4: Oben links — kleine sanfte Kreise!"
    ],
    "brush.quad.upper_right": [
        "Zone 2 / 4: Upper Right Teeth — front, back & chewing top!", "第 2 区 / 共 4 区：右上排牙齿——外面、里面、咬合面都刷到！", "第 2 區 / 共 4 區：右上排牙齒——外面、裡面、咬合面都刷到！", "エリア2/4：上の右がわ——表も裏も噛む面も！", "2/4 구역: 오른쪽 윗니 — 앞면, 뒷면, 씹는 면까지!", "المنطقة 2/4: الأسنان العلوية اليمنى — من كل الجوانب!", "Zona 2/4: Arriba derecha — ¡por fuera, dentro y arriba!", "Zone 2/4 : En haut à droite — devant, derrière et dessus !", "Zone 2/4: Oben rechts — außen, innen und Kauflächen!"
    ],
    "brush.quad.lower_left": [
        "Zone 3 / 4: Lower Left Teeth — don't forget the gumline!", "第 3 区 / 共 4 区：左下排牙齿——别忘了牙龈交界处哦！", "第 3 區 / 共 4 區：左下排牙齒——別忘了牙齦交界處喔！", "エリア3/4：下の左がわ——歯ぐきのきわも忘れずに！", "3/4 구역: 왼쪽 아랫니 — 잇몸 경계도 꼼꼼히!", "المنطقة 3/4: الأسنان السفلية اليسرى — لا تنسَ حافة اللثة!", "Zona 3/4: Abajo izquierda — ¡sin olvidar las encías!", "Zone 3/4 : En bas à gauche — sans oublier les gencives !", "Zone 3/4: Unten links — den Zahnfleischrand nicht vergessen!"
    ],
    "brush.quad.lower_right": [
        "Zone 4 / 4: Lower Right Teeth — final stretch, almost shining!", "第 4 区 / 共 4 区：右下排牙齿——最后冲刺，马上亮晶晶！", "第 4 區 / 共 4 區：右下排牙齒——最後衝刺，馬上亮晶晶！", "エリア4/4：下の右がわ——ラストスパートだよ！", "4/4 구역: 오른쪽 아랫니 — 마지막까지 힘내요!", "المنطقة 4/4: الأسنان السفلية اليمنى — الخطوة الأخيرة!", "Zona 4/4: Abajo derecha — ¡último empujón!", "Zone 4/4 : En bas à droite — dernière ligne droite !", "Zone 4/4: Unten rechts — Endspurt zum strahlenden Lächeln!"
    ],
    "brush.start": ["Start 2:00", "开始刷牙", "開始刷牙", "スタート", "양치 시작", "ابدأ 2:00", "Iniciar 2:00", "Démarrer 2:00", "Start 2:00"],
    "brush.pause": ["Pause", "暂停", "暫停", "いちじ停止", "일시정지", "إيقاف مؤقت", "Pausar", "Pause", "Pause"],
    "brush.again": ["Brush Again", "再来一次", "再來一次", "もう一回", "다시 하기", "مرة أخرى", "Otra vez", "Recommencer", "Nochmal"],
    "brush.reset": ["Reset Timer", "重置计时", "重置計時", "リセット", "초기화", "إعادة ضبط", "Reiniciar", "Réinitialiser", "Zurücksetzen"],
    "brush.science_tip_title": [
        "Pediatric Dentist Tip (Fones Circle Method)", "儿童牙医小贴士（圆弧刷牙法）", "兒童牙醫小貼士（圓弧刷牙法）", "小児歯科のコツ（くるくる磨き）", "소아치과 팁 (둥글게 닦기)", "نصيحة طبيب أسنان الأطفال", "Consejo de Dentista Infantil", "Conseil du Dentiste Pédiatrique", "Kinderzahnarzt-Tipp"
    ],
    "brush.science_tip_body": [
        "Use a soft brush with a pea-sized dot of fluoride toothpaste. Brush gently in small circles across outer, inner, and chewing surfaces, then spit out foam without heavy rinsing!",
        "选软毛儿童牙刷，挤一颗小豌豆大小的含氟牙膏。按照四分区轻轻画小圆圈，把外侧、内侧和咬合面都刷满 2 分钟，最后吐出泡沫即可（7 岁以下建议家长帮着补刷一遍）！",
        "選軟毛兒童牙刷，擠一顆小豌豆大小的含氟牙膏。按照四分區輕輕畫小圓圈，把外側、內側和咬合面都刷滿 2 分鐘，最後吐出泡沫即可（7 歲以下建議家長幫著補刷一遍）！",
        "やわらか歯ブラシと豆粒ほどのフッ素入り歯みがき粉で、表・裏・噛む面を小さくクルクル2分間。仕上げ磨きもおすすめ！",
        "부드러운 칫솔에 완두콩 크기 불소 치약을 짜서 바깥면, 안쪽면, 씹는 면을 작은 원으로 2분간 닦고 거품을 뱉어요!",
        "استخدم فرشاة ناعمة ونقطة بحجم البازلاء من معجون الفلورايد. فرّش بلطف بحركات دائرية لمدة دقيقتين ثم ابصق الرغوة.",
        "Usa un cepillo suave y pasta con flúor del tamaño de un guisante. Haz círculos suaves 2 minutos y escupe la espuma.",
        "Brosse souple + un petit pois de dentifrice fluoré : petits cercles doux pendant 2 minutes, puis on recrache la mousse !",
        "Weiche Bürste + erbsengroße Fluorid-Zahnpasta: 2 Minuten sanft kreisen (außen, innen, Kauflächen) und Schaum ausspucken!"
    ]
}

INFO_PLIST_STRINGS = {
    "CFBundleDisplayName": [
        "ToothHero", "护牙小英雄", "護牙小英雄", "トゥースヒーロー", "치아 히어로", "بطل الأسنان", "ToothHero", "ToothHero", "ZahnHeld"
    ],
    "CFBundleName": [
        "ToothHero", "护牙小英雄", "護牙小英雄", "トゥースヒーロー", "치아 히어로", "بطل الأسنان", "ToothHero", "ToothHero", "ZahnHeld"
    ],
}


def build_xcstrings(table: dict) -> dict:
    strings = {}
    for key, values in sorted(table.items()):
        assert len(values) == len(LOCALES), f"Key {key} has {len(values)} translations, expected {len(LOCALES)}"
        locs = {}
        for locale, text in zip(LOCALES, values):
            assert text.strip(), f"Empty translation for {key} [{locale}]"
            locs[locale] = {
                "stringUnit": {
                    "state": "translated",
                    "value": text
                }
            }
        strings[key] = {
            "extractionState": "manual",
            "localizations": locs
        }
    return {
        "sourceLanguage": "en",
        "strings": strings,
        "version": "1.0"
    }


def main():
    loc_out = APP_DIR / "Localizable.xcstrings"
    info_out = APP_DIR / "InfoPlist.xcstrings"

    loc_data = build_xcstrings(RAW_STRINGS)
    info_data = build_xcstrings(INFO_PLIST_STRINGS)

    loc_out.write_text(json.dumps(loc_data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    info_out.write_text(json.dumps(info_data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Generated {loc_out.name} ({len(RAW_STRINGS)} keys x {len(LOCALES)} locales) and {info_out.name}")


if __name__ == "__main__":
    main()
