// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class LUz extends L {
  LUz([String locale = 'uz']) : super(locale);

  @override
  String get appName => 'INDO';

  @override
  String get login => 'Login';

  @override
  String get password => 'Parol';

  @override
  String get signIn => 'Kirish';

  @override
  String get welcomeTitle => 'INDO’ga xush kelibsiz';

  @override
  String get welcomeText => 'Uyingiz qurilishini telefoningizdan kuzating: fayllar, to‘lovlar, bosqichlar va jonli kamera.';

  @override
  String get forgotPassword => 'Parolni unutdingizmi?';

  @override
  String get forgotPasswordHint => 'Parolni menejeringiz tiklaydi. Unga yozing yoki qo‘ng‘iroq qiling.';

  @override
  String get loginHint => 'Login va parolni menejeringiz beradi.';

  @override
  String get showPassword => 'Parolni ko‘rsatish';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get cancelShort => 'Bekor';

  @override
  String get save => 'Saqlash';

  @override
  String get saved => 'Saqlandi';

  @override
  String get close => 'Yopish';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get delete => 'O‘chirish';

  @override
  String get edit => 'Tahrirlash';

  @override
  String get add => 'Qo‘shish';

  @override
  String get all => 'Hammasi';

  @override
  String get search => 'Qidirish';

  @override
  String get errorGeneric => 'Nimadir xato ketdi.';

  @override
  String get networkError => 'Server bilan aloqa yo‘q. Internetni tekshiring.';

  @override
  String get nothingYet => 'Hozircha hech narsa yo‘q';

  @override
  String confirmDelete(Object name) {
    return '«$name» o‘chirilsinmi?';
  }

  @override
  String get cannotUndo => 'Buni qaytarib bo‘lmaydi.';

  @override
  String get tabHome => 'Asosiy';

  @override
  String get tabFiles => 'Fayllar';

  @override
  String get tabFinance => 'Moliya';

  @override
  String get tabStages => 'Bosqichlar';

  @override
  String get tabCamera => 'Kamera';

  @override
  String get tabProjects => 'Loyihalar';

  @override
  String get tabCameras => 'Kameralar';

  @override
  String get tabPeople => 'Odamlar';

  @override
  String get tabProfile => 'Profil';

  @override
  String goodMorning(Object name) {
    return 'Xayrli tong, $name';
  }

  @override
  String goodDay(Object name) {
    return 'Xayrli kun, $name';
  }

  @override
  String goodEvening(Object name) {
    return 'Xayrli kech, $name';
  }

  @override
  String get project => 'Loyiha';

  @override
  String get yourProjects => 'Loyihalaringiz';

  @override
  String get newProjectByManager => 'Yangi loyiha menejer tomonidan qo‘shiladi';

  @override
  String get constructionProgress => 'Qurilish jarayoni';

  @override
  String stageOf(Object n, Object total) {
    return '$n-bosqich / $total';
  }

  @override
  String handoverOn(Object date) {
    return 'topshirish $date';
  }

  @override
  String get nextPayment => 'Keyingi to‘lov';

  @override
  String inDays(Object n) {
    return '$n kundan keyin';
  }

  @override
  String get today => 'Bugun';

  @override
  String overdueDays(Object n) {
    return '$n kun o‘tdi';
  }

  @override
  String get paidLower => 'to‘langan';

  @override
  String estimateShort(Object amount) {
    return 'smeta $amount';
  }

  @override
  String get liveCamera => 'Jonli kamera';

  @override
  String get live => 'JONLI';

  @override
  String get latestNews => 'So‘nggi yangilik';

  @override
  String get newFiles => 'Yangi fayllar';

  @override
  String get roleManager => 'Menejer';

  @override
  String get roleClient => 'Mijoz';

  @override
  String get noProjects => 'Sizga hali loyiha biriktirilmagan.';

  @override
  String get notifications => 'Bildirishnomalar';

  @override
  String get markAllRead => 'O‘qildi';

  @override
  String get thisWeek => 'Shu hafta';

  @override
  String get earlier => 'Avvalroq';

  @override
  String get noNotifications => 'Bildirishnomalar yo‘q';

  @override
  String filesCount(Object n) {
    return '$n ta fayl';
  }

  @override
  String get catRender => 'Renderlar';

  @override
  String get catPlan => 'Rejalar';

  @override
  String get catSize => 'O‘lchamlar';

  @override
  String get catDoc => 'Hujjatlar';

  @override
  String get catRenderOne => 'Render';

  @override
  String get catPlanOne => 'Reja';

  @override
  String get catSizeOne => 'O‘lcham';

  @override
  String get catDocOne => 'Hujjat';

  @override
  String get newBadge => 'Yangi';

  @override
  String get download => 'Yuklab olish';

  @override
  String versionHistory(Object n) {
    return 'Versiyalar tarixi · $n';
  }

  @override
  String get current => 'Joriy';

  @override
  String get oldVersion => 'Eski versiya';

  @override
  String get currentSuffix => 'joriy';

  @override
  String get pinchToZoom => 'Kattalashtirish uchun ikki barmoq bilan suring';

  @override
  String get noPreview => 'Bu faylni ilovada ko‘rib bo‘lmaydi — yuklab oling.';

  @override
  String get paidLabel => 'To‘langan';

  @override
  String estimateOfPct(Object amount, Object pct) {
    return 'Smeta $amount · $pct%';
  }

  @override
  String get toPay => 'To‘lanishi kerak';

  @override
  String get spent => 'Sarflangan';

  @override
  String get cashBalance => 'Kassa qoldig‘i';

  @override
  String get cashBalanceHint => 'to‘langan − sarflangan';

  @override
  String get tabPayments => 'To‘lovlar';

  @override
  String get tabExpenses => 'Xarajatlar';

  @override
  String get tabEstimate => 'Smeta';

  @override
  String get planned => 'Rejada';

  @override
  String paidCount(Object n) {
    return 'To‘langan · $n';
  }

  @override
  String daysLeft(Object n) {
    return '$n kun qoldi';
  }

  @override
  String get methodBank => 'Bank o‘tkazmasi';

  @override
  String get methodCash => 'Naqd';

  @override
  String get methodCard => 'Karta';

  @override
  String get estimateStage => 'Smeta bosqichi';

  @override
  String get qtyTimesPrice => 'Miqdor × narx';

  @override
  String get receiptPhoto => 'Chek surati';

  @override
  String get tapToOpen => 'Ochish uchun bosing';

  @override
  String get typeMaterial => 'Material';

  @override
  String get typeLabor => 'Ish haqi';

  @override
  String get typeEquipment => 'Texnika';

  @override
  String get typeTransport => 'Transport';

  @override
  String get typeOther => 'Boshqa';

  @override
  String get noExpenses => 'Xarajatlar hali yo‘q';

  @override
  String get noPayments => 'To‘lov jadvali bo‘sh';

  @override
  String estimateVersion(Object n) {
    return 'Smeta (v$n)';
  }

  @override
  String leftAmount(Object amount) {
    return 'qoldiq $amount';
  }

  @override
  String spentAmount(Object amount) {
    return 'sarf $amount';
  }

  @override
  String get currency => 'so‘m';

  @override
  String get unitMln => 'mln';

  @override
  String get unitMlrd => 'mlrd';

  @override
  String records(Object n) {
    return '$n ta yozuv';
  }

  @override
  String get loadMore => 'Yana yuklash';

  @override
  String get overallReadiness => 'umumiy\ntayyorlik';

  @override
  String get onSchedule => 'Rejaga muvofiq';

  @override
  String get behindSchedule => 'Rejadan orqada';

  @override
  String startedOn(Object date) {
    return 'Boshlandi $date';
  }

  @override
  String handoverDateLabel(Object date) {
    return 'Topshirish $date';
  }

  @override
  String get statusDone => 'Bajarildi';

  @override
  String statusInProgress(Object p) {
    return 'Jarayonda · $p%';
  }

  @override
  String get statusWaiting => 'Kutilmoqda';

  @override
  String get news => 'Yangiliklar';

  @override
  String authorManager(Object name) {
    return '$name, menejer';
  }

  @override
  String get noNews => 'Yangiliklar hali yo‘q';

  @override
  String camerasOnSite(Object n) {
    return 'Obyektdagi kameralar · $n';
  }

  @override
  String get online => 'Onlayn';

  @override
  String get offline => 'Oflayn';

  @override
  String offlineTitle(Object name) {
    return '$name — oflayn';
  }

  @override
  String offlineHint(Object date) {
    return 'So‘nggi aloqa $date. Menejer xabardor.';
  }

  @override
  String get takePhoto => 'Surat olish';

  @override
  String get quality => 'Sifat';

  @override
  String get fullscreen => 'To‘liq ekran';

  @override
  String get dailyPhotos => 'Kunlik suratlar';

  @override
  String get dailyPhotosHint => 'Har kuni 12:00 da avtomatik surat olinadi, 30 kun saqlanadi.';

  @override
  String get nextCamera => 'Keyingi kamera';

  @override
  String get noCameras => 'Kameralar hali ulanmagan';

  @override
  String get webSnapshotMode => 'Brauzerda jonli efir o‘rniga har 15 soniyada yangi surat. Jonli video — mobil ilovada.';

  @override
  String get connecting => 'Ulanmoqda…';

  @override
  String get videoFailed => 'Videoni ochib bo‘lmadi';

  @override
  String get snapshotSaved => 'Surat olindi';

  @override
  String get pendingPayments => 'Kutilayotgan to‘lov';

  @override
  String thisMonthCount(Object n) {
    return '$n tasi shu oyda';
  }

  @override
  String get totalEstimate => 'Jami smeta';

  @override
  String projectsCount(Object n) {
    return '$n ta loyiha';
  }

  @override
  String get onlineLower => 'onlayn';

  @override
  String get searchProjects => 'Loyiha yoki mijoz';

  @override
  String filterActive(Object n) {
    return 'Faol · $n';
  }

  @override
  String filterAll(Object n) {
    return 'Hammasi · $n';
  }

  @override
  String filterDone(Object n) {
    return 'Yakunlangan · $n';
  }

  @override
  String get statusDesign => 'Loyihalash';

  @override
  String get statusConstruction => 'Qurilishda';

  @override
  String get statusPaused => 'To‘xtatilgan';

  @override
  String get statusCompleted => 'Yakunlangan';

  @override
  String get typeHouse => 'Hovli uy';

  @override
  String get typeApartment => 'Kvartira';

  @override
  String get typeOffice => 'Ofis';

  @override
  String paidPct(Object pct) {
    return 'To‘langan $pct%';
  }

  @override
  String get progress => 'Progress';

  @override
  String get quickExpense => 'Xarajat';

  @override
  String get quickPayment => 'To‘lov';

  @override
  String get quickNews => 'Yangilik';

  @override
  String get quickFile => 'Fayl';

  @override
  String get quickExpenseHint => 'chekni suratga olib';

  @override
  String get quickPaymentHint => 'mijozdan qabul qilish';

  @override
  String get quickNewsHint => 'surat va progress';

  @override
  String get quickFileHint => 'yoki yangi versiya';

  @override
  String get connectCamera => 'Kamera ulash';

  @override
  String get connectCameraHint => 'Seriya raqami va tasdiqlash kodi';

  @override
  String get newProject => 'Yangi loyiha';

  @override
  String get newProjectHint => 'Mijoz va smeta keyin qo‘shiladi';

  @override
  String get stagesAndProgress => 'Bosqichlar va progress';

  @override
  String get financeAndEstimate => 'Moliya va smeta';

  @override
  String filesSummary(Object n, Object h) {
    return '$n ta · $h tasi mijozdan yashirin';
  }

  @override
  String camerasSummary(Object n, Object o) {
    return '$n ta · $o tasi oflayn';
  }

  @override
  String get clients => 'Mijozlar';

  @override
  String get projectSettings => 'Loyiha sozlamalari';

  @override
  String get projectSettingsHint => 'Nomi, manzil, sanalar, mijozlar';

  @override
  String get stageUpdateHint => 'Bosqichni bosib foizni yangilang va mijozga xabar yozing.';

  @override
  String get overallProgressHint => 'umumiy progress · bosqichlar o‘rtachasi';

  @override
  String get stage => 'Bosqich';

  @override
  String get messageToClient => 'Mijozga xabar';

  @override
  String get photo => 'Surat';

  @override
  String get notifyClient => 'Mijozga bildirishnoma';

  @override
  String get notifyClientHint => 'Mijoz ilovasida bildirishnoma chiqadi';

  @override
  String get addStage => 'Bosqich qo‘shish';

  @override
  String get editStage => 'Bosqichni tahrirlash';

  @override
  String get stageName => 'Bosqich nomi';

  @override
  String get startDate => 'Boshlanish sanasi';

  @override
  String get endDate => 'Tugash sanasi';

  @override
  String get description => 'Tavsif';

  @override
  String get postUpdate => 'Yangilik yozish';

  @override
  String get receivePayment => 'To‘lov qabul qilish';

  @override
  String get expenseScan => 'Xarajat · chekni suratga olish';

  @override
  String get hiddenFromClient => 'mijozdan yashirin';

  @override
  String get hasReceipt => 'chek bor';

  @override
  String get addLine => 'Qator';

  @override
  String saveAsVersion(Object n) {
    return 'v$n sifatida saqlash';
  }

  @override
  String get estimateVersionHint => 'Smeta o‘zgarsa, yangi versiya saqlanadi va mijozga ko‘rinadi.';

  @override
  String get unsavedChanges => 'Saqlanmagan o‘zgarishlar';

  @override
  String get lineName => 'Nomi';

  @override
  String get unit => 'Birlik';

  @override
  String get quantity => 'Miqdor';

  @override
  String get price => 'Narx';

  @override
  String get amountSum => 'Summa, so‘m';

  @override
  String get addPaymentRow => 'Jadvalga to‘lov qo‘shish';

  @override
  String get scheduledPayment => 'Jadvaldagi to‘lov';

  @override
  String get paymentTitle => 'Nomi (masalan, 5-to‘lov)';

  @override
  String get date => 'Sana';

  @override
  String get dueDate => 'To‘lov sanasi';

  @override
  String get paymentMethod => 'To‘lov usuli';

  @override
  String get note => 'Izoh';

  @override
  String get attachReceipt => 'Kvitansiya biriktirish';

  @override
  String get savePayment => 'To‘lovni saqlash';

  @override
  String get afterSavePaid => 'Saqlangandan keyin to‘langan';

  @override
  String get remains => 'Qoladi';

  @override
  String get newExpense => 'Yangi xarajat';

  @override
  String get editExpense => 'Xarajatni tahrirlash';

  @override
  String get takeReceiptPhoto => 'Chekni suratga oling';

  @override
  String get takeReceiptPhotoHint => 'Surat xarajatga biriktiriladi';

  @override
  String get receiptAttached => 'Chek biriktirildi';

  @override
  String get calcFromQty => 'Miqdor × narxdan hisoblanadi';

  @override
  String get estimateLine => 'Smeta qatori';

  @override
  String get noLine => 'Smeta qatorisiz';

  @override
  String get supplier => 'Yetkazib beruvchi';

  @override
  String get type => 'Turi';

  @override
  String get showToClient => 'Mijozga ko‘rsatish';

  @override
  String get showToClientHint => 'Xarajatlar tarixida chek bilan ko‘rinadi';

  @override
  String get saveExpense => 'Xarajatni saqlash';

  @override
  String get uploadFile => 'Fayl yuklash';

  @override
  String get fromCamera => 'Kameradan surat';

  @override
  String get fromCameraHint => 'Obyekt yoki qog‘ozdagi chizma';

  @override
  String get fromGallery => 'Galereyadan';

  @override
  String get fromGalleryHint => 'Renderlar va suratlar';

  @override
  String get fromFiles => 'Fayllardan';

  @override
  String get fromFilesHint => 'PDF, DWG, XLSX';

  @override
  String get newVersionOf => 'Mavjud faylga yangi versiya';

  @override
  String get newVersionHint => 'Eski versiyalar tarixda qoladi';

  @override
  String get newVersion => 'Yangi versiya';

  @override
  String get hide => 'Yashirish';

  @override
  String get unhide => 'Mijozga ko‘rsatish';

  @override
  String get hidden => 'Yashirin';

  @override
  String get title => 'Nomi';

  @override
  String get category => 'Toifa';

  @override
  String get changeNote => 'O‘zgarishlar izohi';

  @override
  String get changeNoteHint => 'Mijoz versiyalar tarixida shu izohni ko‘radi';

  @override
  String get notifyNewVersion => 'Mijozga xabar berish';

  @override
  String get hideFromClient => 'Mijozdan yashirish';

  @override
  String uploadAsVersion(Object n) {
    return 'v$n sifatida yuklash';
  }

  @override
  String get upload => 'Yuklash';

  @override
  String get chooseFile => 'Faylni tanlang';

  @override
  String get filesHint => 'Qatorni bosib turing: yangi versiya yoki yashirish.';

  @override
  String uploading(Object pct) {
    return 'Yuklanmoqda… $pct%';
  }

  @override
  String get ezvizConnected => 'EZVIZ ulangan';

  @override
  String get ezvizNotConnected => 'EZVIZ ulanmagan — kalitlarni kiriting';

  @override
  String get ezvizKeys => 'EZVIZ kalitlari';

  @override
  String get ezvizKeysHint => 'Faqat menejerlar uchun';

  @override
  String get ezvizKeysText => 'EZVIZ Open Platform’dagi AppKey va AppSecret. Server ularni tekshirib, shifrlab saqlaydi.';

  @override
  String get region => 'Hudud';

  @override
  String get regionAuto => 'Avtomatik';

  @override
  String get disconnect => 'Uzish';

  @override
  String get addCamera => 'Kamera qo‘shish';

  @override
  String get addCameraHint =>
      'Kamera Wi-Fi’ga EZVIZ ilovasi orqali ulangan bo‘lishi kerak. Seriya raqami va 6 harfli tasdiqlash kodi kamera tagidagi yorliqda.';

  @override
  String get serial => 'Seriya raqami';

  @override
  String get verifyCode => 'Tasdiqlash kodi';

  @override
  String get cameraName => 'Nomi';

  @override
  String get cameraNameHint => 'Mijoz ko‘radigan nom';

  @override
  String get checkAndAdd => 'Tekshirish va qo‘shish';

  @override
  String get unassigned => 'Biriktirilmagan';

  @override
  String get assign => 'Biriktirish';

  @override
  String filterOffline(Object n) {
    return 'Oflayn · $n';
  }

  @override
  String filterUnassigned(Object n) {
    return 'Biriktirilmagan · $n';
  }

  @override
  String get noProject => 'Loyihasiz';

  @override
  String get unlink => 'Loyihadan ajratish';

  @override
  String get removeCamera => 'Kamerani o‘chirish';

  @override
  String get rename => 'Nomini o‘zgartirish';

  @override
  String tabClientsN(Object n) {
    return 'Mijozlar · $n';
  }

  @override
  String tabManagersN(Object n) {
    return 'Menejerlar · $n';
  }

  @override
  String get searchPeople => 'Ism yoki telefon';

  @override
  String get peopleHint => 'Login va vaqtinchalik parolni mijozga o‘zingiz yetkazasiz.';

  @override
  String get addUser => 'Foydalanuvchi qo‘shish';

  @override
  String get editUser => 'Foydalanuvchi';

  @override
  String get role => 'Rol';

  @override
  String get roleClientHint => 'Faqat o‘z loyihalarini ko‘radi';

  @override
  String get roleManagerHint => 'Hammasini boshqaradi';

  @override
  String get fullName => 'To‘liq ism';

  @override
  String get phone => 'Telefon';

  @override
  String get tempPassword => 'Vaqtinchalik parol';

  @override
  String get generate => 'Yaratish';

  @override
  String get tempPasswordHint => 'Kamida 8 belgi. Birinchi kirishda almashtirish so‘raladi.';

  @override
  String get projects => 'Loyihalar';

  @override
  String get you => 'Siz';

  @override
  String get allProjects => 'Barcha loyihalar';

  @override
  String get deactivated => 'O‘chirilgan';

  @override
  String get deactivate => 'Hisobni o‘chirish';

  @override
  String get activate => 'Hisobni yoqish';

  @override
  String get resetPassword => 'Parolni tiklash';

  @override
  String get call => 'Qo‘ng‘iroq qilish';

  @override
  String lastLogin(Object date) {
    return 'Oxirgi kirish $date';
  }

  @override
  String get neverSignedIn => 'Hali kirmagan';

  @override
  String passwordReset(Object password) {
    return 'Yangi vaqtinchalik parol: $password';
  }

  @override
  String get language => 'Til';

  @override
  String get changePassword => 'Parolni o‘zgartirish';

  @override
  String get currentPassword => 'Joriy parol';

  @override
  String get newPassword => 'Yangi parol';

  @override
  String get repeatPassword => 'Parolni takrorlang';

  @override
  String get passwordsDontMatch => 'Parollar mos emas';

  @override
  String get passwordTooShort => 'Kamida 8 belgi';

  @override
  String get mustChangeTitle => 'Yangi parol o‘rnating';

  @override
  String get mustChangeText => 'Siz vaqtinchalik parol bilan kirdingiz. Davom etish uchun o‘z parolingizni o‘rnating.';

  @override
  String get passwordChanged => 'Parol o‘zgartirildi';

  @override
  String get help => 'Yordam';

  @override
  String get helpHint => 'Telegram orqali yozing';

  @override
  String get logout => 'Chiqish';

  @override
  String appVersion(Object v) {
    return 'INDO $v';
  }

  @override
  String get account => 'Hisob';

  @override
  String get appSection => 'Ilova';

  @override
  String loginLabel(Object role, Object login) {
    return '$role · login: $login';
  }

  @override
  String get projectName => 'Loyiha nomi';

  @override
  String get objectType => 'Obyekt turi';

  @override
  String get address => 'Manzil';

  @override
  String get area => 'Maydon, m²';

  @override
  String get status => 'Holat';

  @override
  String get startsOn => 'Boshlanish sanasi';

  @override
  String get handoverDate => 'Topshirish sanasi';

  @override
  String get access => 'Kirish huquqi';

  @override
  String get accessHint => 'Mijozlar faqat o‘z loyihalarini ko‘radi: fayllar, moliya, bosqichlar, kameralar.';

  @override
  String get deleteProject => 'Loyihani o‘chirish';

  @override
  String get deleteProjectHint => 'Barcha fayllar, moliya va bosqichlar butunlay o‘chiriladi. Qaytarib bo‘lmaydi.';

  @override
  String get createProject => 'Loyiha yaratish';

  @override
  String get selectProject => 'Loyihani tanlang';

  @override
  String get responsibleManager => 'Mas’ul menejer';

  @override
  String get notSet => 'Belgilanmagan';

  @override
  String get select => 'Tanlash';

  @override
  String m2(Object n) {
    return '$n m²';
  }

  @override
  String get versionsLabel => 'Versiyalar';

  @override
  String get estimateVersionsTitle => 'Smeta versiyalari';

  @override
  String get noEstimate => 'Smeta hali kiritilmagan';

  @override
  String stagePlanSpent(Object spent, Object plan) {
    return '$spent / $plan so‘m';
  }

  @override
  String get downloadReceipt => 'Chekni ochish';

  @override
  String get markPaid => 'To‘landi deb belgilash';

  @override
  String get editPayment => 'To‘lovni tahrirlash';

  @override
  String get required => 'Majburiy maydon';

  @override
  String get invalidNumber => 'Raqam kiriting';

  @override
  String get sending => 'Yuborilmoqda…';

  @override
  String get photos => 'Suratlar';

  @override
  String get cameraLabel => 'Kamera';

  @override
  String get done => 'Tayyor';

  @override
  String get copy => 'Nusxa olish';

  @override
  String get ezvizSaveKeys => 'Tekshirish va saqlash';

  @override
  String ezvizSource(Object source) {
    return 'Manba: $source';
  }

  @override
  String get liveView => 'Jonli ko‘rish';

  @override
  String get pickProjectFirst => 'Avval loyihani tanlang';

  @override
  String get quickAddTitle => 'Tez qo‘shish';
}
