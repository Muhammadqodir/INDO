import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ru'), Locale('uz')];

  /// No description provided for @appName.
  ///
  /// In uz, this message translates to:
  /// **'INDO'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In uz, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @password.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get signIn;

  /// No description provided for @welcomeTitle.
  ///
  /// In uz, this message translates to:
  /// **'INDO’ga xush kelibsiz'**
  String get welcomeTitle;

  /// No description provided for @welcomeText.
  ///
  /// In uz, this message translates to:
  /// **'Uyingiz qurilishini telefoningizdan kuzating: fayllar, to‘lovlar, bosqichlar va jonli kamera.'**
  String get welcomeText;

  /// No description provided for @forgotPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni unutdingizmi?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordHint.
  ///
  /// In uz, this message translates to:
  /// **'Parolni menejeringiz tiklaydi. Unga yozing yoki qo‘ng‘iroq qiling.'**
  String get forgotPasswordHint;

  /// No description provided for @loginHint.
  ///
  /// In uz, this message translates to:
  /// **'Login va parolni menejeringiz beradi.'**
  String get loginHint;

  /// No description provided for @showPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni ko‘rsatish'**
  String get showPassword;

  /// No description provided for @cancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancel;

  /// No description provided for @cancelShort.
  ///
  /// In uz, this message translates to:
  /// **'Bekor'**
  String get cancelShort;

  /// No description provided for @save.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In uz, this message translates to:
  /// **'Saqlandi'**
  String get saved;

  /// No description provided for @close.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get retry;

  /// No description provided for @delete.
  ///
  /// In uz, this message translates to:
  /// **'O‘chirish'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In uz, this message translates to:
  /// **'Tahrirlash'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘shish'**
  String get add;

  /// No description provided for @all.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi'**
  String get all;

  /// No description provided for @search.
  ///
  /// In uz, this message translates to:
  /// **'Qidirish'**
  String get search;

  /// No description provided for @errorGeneric.
  ///
  /// In uz, this message translates to:
  /// **'Nimadir xato ketdi.'**
  String get errorGeneric;

  /// No description provided for @networkError.
  ///
  /// In uz, this message translates to:
  /// **'Server bilan aloqa yo‘q. Internetni tekshiring.'**
  String get networkError;

  /// No description provided for @nothingYet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha hech narsa yo‘q'**
  String get nothingYet;

  /// No description provided for @confirmDelete.
  ///
  /// In uz, this message translates to:
  /// **'«{name}» o‘chirilsinmi?'**
  String confirmDelete(Object name);

  /// No description provided for @cannotUndo.
  ///
  /// In uz, this message translates to:
  /// **'Buni qaytarib bo‘lmaydi.'**
  String get cannotUndo;

  /// No description provided for @tabHome.
  ///
  /// In uz, this message translates to:
  /// **'Asosiy'**
  String get tabHome;

  /// No description provided for @tabFiles.
  ///
  /// In uz, this message translates to:
  /// **'Fayllar'**
  String get tabFiles;

  /// No description provided for @tabFinance.
  ///
  /// In uz, this message translates to:
  /// **'Moliya'**
  String get tabFinance;

  /// No description provided for @tabStages.
  ///
  /// In uz, this message translates to:
  /// **'Bosqichlar'**
  String get tabStages;

  /// No description provided for @tabCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kamera'**
  String get tabCamera;

  /// No description provided for @tabProjects.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalar'**
  String get tabProjects;

  /// No description provided for @tabCameras.
  ///
  /// In uz, this message translates to:
  /// **'Kameralar'**
  String get tabCameras;

  /// No description provided for @tabPeople.
  ///
  /// In uz, this message translates to:
  /// **'Odamlar'**
  String get tabPeople;

  /// No description provided for @tabProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get tabProfile;

  /// No description provided for @goodMorning.
  ///
  /// In uz, this message translates to:
  /// **'Xayrli tong, {name}'**
  String goodMorning(Object name);

  /// No description provided for @goodDay.
  ///
  /// In uz, this message translates to:
  /// **'Xayrli kun, {name}'**
  String goodDay(Object name);

  /// No description provided for @goodEvening.
  ///
  /// In uz, this message translates to:
  /// **'Xayrli kech, {name}'**
  String goodEvening(Object name);

  /// No description provided for @project.
  ///
  /// In uz, this message translates to:
  /// **'Loyiha'**
  String get project;

  /// No description provided for @yourProjects.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalaringiz'**
  String get yourProjects;

  /// No description provided for @newProjectByManager.
  ///
  /// In uz, this message translates to:
  /// **'Yangi loyiha menejer tomonidan qo‘shiladi'**
  String get newProjectByManager;

  /// No description provided for @constructionProgress.
  ///
  /// In uz, this message translates to:
  /// **'Qurilish jarayoni'**
  String get constructionProgress;

  /// No description provided for @stageOf.
  ///
  /// In uz, this message translates to:
  /// **'{n}-bosqich / {total}'**
  String stageOf(Object n, Object total);

  /// No description provided for @handoverOn.
  ///
  /// In uz, this message translates to:
  /// **'topshirish {date}'**
  String handoverOn(Object date);

  /// No description provided for @nextPayment.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi to‘lov'**
  String get nextPayment;

  /// No description provided for @inDays.
  ///
  /// In uz, this message translates to:
  /// **'{n} kundan keyin'**
  String inDays(Object n);

  /// No description provided for @today.
  ///
  /// In uz, this message translates to:
  /// **'Bugun'**
  String get today;

  /// No description provided for @overdueDays.
  ///
  /// In uz, this message translates to:
  /// **'{n} kun o‘tdi'**
  String overdueDays(Object n);

  /// No description provided for @paidLower.
  ///
  /// In uz, this message translates to:
  /// **'to‘langan'**
  String get paidLower;

  /// No description provided for @estimateShort.
  ///
  /// In uz, this message translates to:
  /// **'smeta {amount}'**
  String estimateShort(Object amount);

  /// No description provided for @liveCamera.
  ///
  /// In uz, this message translates to:
  /// **'Jonli kamera'**
  String get liveCamera;

  /// No description provided for @live.
  ///
  /// In uz, this message translates to:
  /// **'JONLI'**
  String get live;

  /// No description provided for @latestNews.
  ///
  /// In uz, this message translates to:
  /// **'So‘nggi yangilik'**
  String get latestNews;

  /// No description provided for @newFiles.
  ///
  /// In uz, this message translates to:
  /// **'Yangi fayllar'**
  String get newFiles;

  /// No description provided for @roleManager.
  ///
  /// In uz, this message translates to:
  /// **'Menejer'**
  String get roleManager;

  /// No description provided for @roleClient.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz'**
  String get roleClient;

  /// No description provided for @noProjects.
  ///
  /// In uz, this message translates to:
  /// **'Sizga hali loyiha biriktirilmagan.'**
  String get noProjects;

  /// No description provided for @notifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In uz, this message translates to:
  /// **'O‘qildi'**
  String get markAllRead;

  /// No description provided for @thisWeek.
  ///
  /// In uz, this message translates to:
  /// **'Shu hafta'**
  String get thisWeek;

  /// No description provided for @earlier.
  ///
  /// In uz, this message translates to:
  /// **'Avvalroq'**
  String get earlier;

  /// No description provided for @noNotifications.
  ///
  /// In uz, this message translates to:
  /// **'Bildirishnomalar yo‘q'**
  String get noNotifications;

  /// No description provided for @filesCount.
  ///
  /// In uz, this message translates to:
  /// **'{n} ta fayl'**
  String filesCount(Object n);

  /// No description provided for @catRender.
  ///
  /// In uz, this message translates to:
  /// **'Renderlar'**
  String get catRender;

  /// No description provided for @catPlan.
  ///
  /// In uz, this message translates to:
  /// **'Rejalar'**
  String get catPlan;

  /// No description provided for @catSize.
  ///
  /// In uz, this message translates to:
  /// **'O‘lchamlar'**
  String get catSize;

  /// No description provided for @catDoc.
  ///
  /// In uz, this message translates to:
  /// **'Hujjatlar'**
  String get catDoc;

  /// No description provided for @catRenderOne.
  ///
  /// In uz, this message translates to:
  /// **'Render'**
  String get catRenderOne;

  /// No description provided for @catPlanOne.
  ///
  /// In uz, this message translates to:
  /// **'Reja'**
  String get catPlanOne;

  /// No description provided for @catSizeOne.
  ///
  /// In uz, this message translates to:
  /// **'O‘lcham'**
  String get catSizeOne;

  /// No description provided for @catDocOne.
  ///
  /// In uz, this message translates to:
  /// **'Hujjat'**
  String get catDocOne;

  /// No description provided for @newBadge.
  ///
  /// In uz, this message translates to:
  /// **'Yangi'**
  String get newBadge;

  /// No description provided for @download.
  ///
  /// In uz, this message translates to:
  /// **'Yuklab olish'**
  String get download;

  /// No description provided for @versionHistory.
  ///
  /// In uz, this message translates to:
  /// **'Versiyalar tarixi · {n}'**
  String versionHistory(Object n);

  /// No description provided for @current.
  ///
  /// In uz, this message translates to:
  /// **'Joriy'**
  String get current;

  /// No description provided for @oldVersion.
  ///
  /// In uz, this message translates to:
  /// **'Eski versiya'**
  String get oldVersion;

  /// No description provided for @currentSuffix.
  ///
  /// In uz, this message translates to:
  /// **'joriy'**
  String get currentSuffix;

  /// No description provided for @pinchToZoom.
  ///
  /// In uz, this message translates to:
  /// **'Kattalashtirish uchun ikki barmoq bilan suring'**
  String get pinchToZoom;

  /// No description provided for @noPreview.
  ///
  /// In uz, this message translates to:
  /// **'Bu faylni ilovada ko‘rib bo‘lmaydi — yuklab oling.'**
  String get noPreview;

  /// No description provided for @paidLabel.
  ///
  /// In uz, this message translates to:
  /// **'To‘langan'**
  String get paidLabel;

  /// No description provided for @estimateOfPct.
  ///
  /// In uz, this message translates to:
  /// **'Smeta {amount} · {pct}%'**
  String estimateOfPct(Object amount, Object pct);

  /// No description provided for @toPay.
  ///
  /// In uz, this message translates to:
  /// **'To‘lanishi kerak'**
  String get toPay;

  /// No description provided for @spent.
  ///
  /// In uz, this message translates to:
  /// **'Sarflangan'**
  String get spent;

  /// No description provided for @cashBalance.
  ///
  /// In uz, this message translates to:
  /// **'Kassa qoldig‘i'**
  String get cashBalance;

  /// No description provided for @cashBalanceHint.
  ///
  /// In uz, this message translates to:
  /// **'to‘langan − sarflangan'**
  String get cashBalanceHint;

  /// No description provided for @tabPayments.
  ///
  /// In uz, this message translates to:
  /// **'To‘lovlar'**
  String get tabPayments;

  /// No description provided for @tabExpenses.
  ///
  /// In uz, this message translates to:
  /// **'Xarajatlar'**
  String get tabExpenses;

  /// No description provided for @tabEstimate.
  ///
  /// In uz, this message translates to:
  /// **'Smeta'**
  String get tabEstimate;

  /// No description provided for @planned.
  ///
  /// In uz, this message translates to:
  /// **'Rejada'**
  String get planned;

  /// No description provided for @paidCount.
  ///
  /// In uz, this message translates to:
  /// **'To‘langan · {n}'**
  String paidCount(Object n);

  /// No description provided for @daysLeft.
  ///
  /// In uz, this message translates to:
  /// **'{n} kun qoldi'**
  String daysLeft(Object n);

  /// No description provided for @methodBank.
  ///
  /// In uz, this message translates to:
  /// **'Bank o‘tkazmasi'**
  String get methodBank;

  /// No description provided for @methodCash.
  ///
  /// In uz, this message translates to:
  /// **'Naqd'**
  String get methodCash;

  /// No description provided for @methodCard.
  ///
  /// In uz, this message translates to:
  /// **'Karta'**
  String get methodCard;

  /// No description provided for @estimateStage.
  ///
  /// In uz, this message translates to:
  /// **'Smeta bosqichi'**
  String get estimateStage;

  /// No description provided for @qtyTimesPrice.
  ///
  /// In uz, this message translates to:
  /// **'Miqdor × narx'**
  String get qtyTimesPrice;

  /// No description provided for @receiptPhoto.
  ///
  /// In uz, this message translates to:
  /// **'Chek surati'**
  String get receiptPhoto;

  /// No description provided for @tapToOpen.
  ///
  /// In uz, this message translates to:
  /// **'Ochish uchun bosing'**
  String get tapToOpen;

  /// No description provided for @typeMaterial.
  ///
  /// In uz, this message translates to:
  /// **'Material'**
  String get typeMaterial;

  /// No description provided for @typeLabor.
  ///
  /// In uz, this message translates to:
  /// **'Ish haqi'**
  String get typeLabor;

  /// No description provided for @typeEquipment.
  ///
  /// In uz, this message translates to:
  /// **'Texnika'**
  String get typeEquipment;

  /// No description provided for @typeTransport.
  ///
  /// In uz, this message translates to:
  /// **'Transport'**
  String get typeTransport;

  /// No description provided for @typeOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa'**
  String get typeOther;

  /// No description provided for @noExpenses.
  ///
  /// In uz, this message translates to:
  /// **'Xarajatlar hali yo‘q'**
  String get noExpenses;

  /// No description provided for @noPayments.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov jadvali bo‘sh'**
  String get noPayments;

  /// No description provided for @estimateVersion.
  ///
  /// In uz, this message translates to:
  /// **'Smeta (v{n})'**
  String estimateVersion(Object n);

  /// No description provided for @leftAmount.
  ///
  /// In uz, this message translates to:
  /// **'qoldiq {amount}'**
  String leftAmount(Object amount);

  /// No description provided for @spentAmount.
  ///
  /// In uz, this message translates to:
  /// **'sarf {amount}'**
  String spentAmount(Object amount);

  /// No description provided for @currency.
  ///
  /// In uz, this message translates to:
  /// **'so‘m'**
  String get currency;

  /// No description provided for @unitMln.
  ///
  /// In uz, this message translates to:
  /// **'mln'**
  String get unitMln;

  /// No description provided for @unitMlrd.
  ///
  /// In uz, this message translates to:
  /// **'mlrd'**
  String get unitMlrd;

  /// No description provided for @records.
  ///
  /// In uz, this message translates to:
  /// **'{n} ta yozuv'**
  String records(Object n);

  /// No description provided for @loadMore.
  ///
  /// In uz, this message translates to:
  /// **'Yana yuklash'**
  String get loadMore;

  /// No description provided for @overallReadiness.
  ///
  /// In uz, this message translates to:
  /// **'umumiy\ntayyorlik'**
  String get overallReadiness;

  /// No description provided for @onSchedule.
  ///
  /// In uz, this message translates to:
  /// **'Rejaga muvofiq'**
  String get onSchedule;

  /// No description provided for @behindSchedule.
  ///
  /// In uz, this message translates to:
  /// **'Rejadan orqada'**
  String get behindSchedule;

  /// No description provided for @startedOn.
  ///
  /// In uz, this message translates to:
  /// **'Boshlandi {date}'**
  String startedOn(Object date);

  /// No description provided for @handoverDateLabel.
  ///
  /// In uz, this message translates to:
  /// **'Topshirish {date}'**
  String handoverDateLabel(Object date);

  /// No description provided for @statusDone.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi'**
  String get statusDone;

  /// No description provided for @statusInProgress.
  ///
  /// In uz, this message translates to:
  /// **'Jarayonda · {p}%'**
  String statusInProgress(Object p);

  /// No description provided for @statusWaiting.
  ///
  /// In uz, this message translates to:
  /// **'Kutilmoqda'**
  String get statusWaiting;

  /// No description provided for @news.
  ///
  /// In uz, this message translates to:
  /// **'Yangiliklar'**
  String get news;

  /// No description provided for @authorManager.
  ///
  /// In uz, this message translates to:
  /// **'{name}, menejer'**
  String authorManager(Object name);

  /// No description provided for @noNews.
  ///
  /// In uz, this message translates to:
  /// **'Yangiliklar hali yo‘q'**
  String get noNews;

  /// No description provided for @camerasOnSite.
  ///
  /// In uz, this message translates to:
  /// **'Obyektdagi kameralar · {n}'**
  String camerasOnSite(Object n);

  /// No description provided for @online.
  ///
  /// In uz, this message translates to:
  /// **'Onlayn'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In uz, this message translates to:
  /// **'Oflayn'**
  String get offline;

  /// No description provided for @offlineTitle.
  ///
  /// In uz, this message translates to:
  /// **'{name} — oflayn'**
  String offlineTitle(Object name);

  /// No description provided for @offlineHint.
  ///
  /// In uz, this message translates to:
  /// **'So‘nggi aloqa {date}. Menejer xabardor.'**
  String offlineHint(Object date);

  /// No description provided for @takePhoto.
  ///
  /// In uz, this message translates to:
  /// **'Surat olish'**
  String get takePhoto;

  /// No description provided for @quality.
  ///
  /// In uz, this message translates to:
  /// **'Sifat'**
  String get quality;

  /// No description provided for @fullscreen.
  ///
  /// In uz, this message translates to:
  /// **'To‘liq ekran'**
  String get fullscreen;

  /// No description provided for @dailyPhotos.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik suratlar'**
  String get dailyPhotos;

  /// No description provided for @dailyPhotosHint.
  ///
  /// In uz, this message translates to:
  /// **'Har kuni 12:00 da avtomatik surat olinadi, 30 kun saqlanadi.'**
  String get dailyPhotosHint;

  /// No description provided for @nextCamera.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi kamera'**
  String get nextCamera;

  /// No description provided for @noCameras.
  ///
  /// In uz, this message translates to:
  /// **'Kameralar hali ulanmagan'**
  String get noCameras;

  /// No description provided for @webSnapshotMode.
  ///
  /// In uz, this message translates to:
  /// **'Brauzerda jonli efir o‘rniga har 15 soniyada yangi surat. Jonli video — mobil ilovada.'**
  String get webSnapshotMode;

  /// No description provided for @connecting.
  ///
  /// In uz, this message translates to:
  /// **'Ulanmoqda…'**
  String get connecting;

  /// No description provided for @videoFailed.
  ///
  /// In uz, this message translates to:
  /// **'Videoni ochib bo‘lmadi'**
  String get videoFailed;

  /// No description provided for @snapshotSaved.
  ///
  /// In uz, this message translates to:
  /// **'Surat olindi'**
  String get snapshotSaved;

  /// No description provided for @pendingPayments.
  ///
  /// In uz, this message translates to:
  /// **'Kutilayotgan to‘lov'**
  String get pendingPayments;

  /// No description provided for @thisMonthCount.
  ///
  /// In uz, this message translates to:
  /// **'{n} tasi shu oyda'**
  String thisMonthCount(Object n);

  /// No description provided for @totalEstimate.
  ///
  /// In uz, this message translates to:
  /// **'Jami smeta'**
  String get totalEstimate;

  /// No description provided for @projectsCount.
  ///
  /// In uz, this message translates to:
  /// **'{n} ta loyiha'**
  String projectsCount(Object n);

  /// No description provided for @onlineLower.
  ///
  /// In uz, this message translates to:
  /// **'onlayn'**
  String get onlineLower;

  /// No description provided for @searchProjects.
  ///
  /// In uz, this message translates to:
  /// **'Loyiha yoki mijoz'**
  String get searchProjects;

  /// No description provided for @filterActive.
  ///
  /// In uz, this message translates to:
  /// **'Faol · {n}'**
  String filterActive(Object n);

  /// No description provided for @filterAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi · {n}'**
  String filterAll(Object n);

  /// No description provided for @filterDone.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan · {n}'**
  String filterDone(Object n);

  /// No description provided for @statusDesign.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalash'**
  String get statusDesign;

  /// No description provided for @statusConstruction.
  ///
  /// In uz, this message translates to:
  /// **'Qurilishda'**
  String get statusConstruction;

  /// No description provided for @statusPaused.
  ///
  /// In uz, this message translates to:
  /// **'To‘xtatilgan'**
  String get statusPaused;

  /// No description provided for @statusCompleted.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlangan'**
  String get statusCompleted;

  /// No description provided for @typeHouse.
  ///
  /// In uz, this message translates to:
  /// **'Hovli uy'**
  String get typeHouse;

  /// No description provided for @typeApartment.
  ///
  /// In uz, this message translates to:
  /// **'Kvartira'**
  String get typeApartment;

  /// No description provided for @typeOffice.
  ///
  /// In uz, this message translates to:
  /// **'Ofis'**
  String get typeOffice;

  /// No description provided for @paidPct.
  ///
  /// In uz, this message translates to:
  /// **'To‘langan {pct}%'**
  String paidPct(Object pct);

  /// No description provided for @progress.
  ///
  /// In uz, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @quickExpense.
  ///
  /// In uz, this message translates to:
  /// **'Xarajat'**
  String get quickExpense;

  /// No description provided for @quickPayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov'**
  String get quickPayment;

  /// No description provided for @quickNews.
  ///
  /// In uz, this message translates to:
  /// **'Yangilik'**
  String get quickNews;

  /// No description provided for @quickFile.
  ///
  /// In uz, this message translates to:
  /// **'Fayl'**
  String get quickFile;

  /// No description provided for @quickExpenseHint.
  ///
  /// In uz, this message translates to:
  /// **'chekni suratga olib'**
  String get quickExpenseHint;

  /// No description provided for @quickPaymentHint.
  ///
  /// In uz, this message translates to:
  /// **'mijozdan qabul qilish'**
  String get quickPaymentHint;

  /// No description provided for @quickNewsHint.
  ///
  /// In uz, this message translates to:
  /// **'surat va progress'**
  String get quickNewsHint;

  /// No description provided for @quickFileHint.
  ///
  /// In uz, this message translates to:
  /// **'yoki yangi versiya'**
  String get quickFileHint;

  /// No description provided for @connectCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kamera ulash'**
  String get connectCamera;

  /// No description provided for @connectCameraHint.
  ///
  /// In uz, this message translates to:
  /// **'Seriya raqami va tasdiqlash kodi'**
  String get connectCameraHint;

  /// No description provided for @newProject.
  ///
  /// In uz, this message translates to:
  /// **'Yangi loyiha'**
  String get newProject;

  /// No description provided for @newProjectHint.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz va smeta keyin qo‘shiladi'**
  String get newProjectHint;

  /// No description provided for @stagesAndProgress.
  ///
  /// In uz, this message translates to:
  /// **'Bosqichlar va progress'**
  String get stagesAndProgress;

  /// No description provided for @financeAndEstimate.
  ///
  /// In uz, this message translates to:
  /// **'Moliya va smeta'**
  String get financeAndEstimate;

  /// No description provided for @filesSummary.
  ///
  /// In uz, this message translates to:
  /// **'{n} ta · {h} tasi mijozdan yashirin'**
  String filesSummary(Object n, Object h);

  /// No description provided for @camerasSummary.
  ///
  /// In uz, this message translates to:
  /// **'{n} ta · {o} tasi oflayn'**
  String camerasSummary(Object n, Object o);

  /// No description provided for @clients.
  ///
  /// In uz, this message translates to:
  /// **'Mijozlar'**
  String get clients;

  /// No description provided for @projectSettings.
  ///
  /// In uz, this message translates to:
  /// **'Loyiha sozlamalari'**
  String get projectSettings;

  /// No description provided for @projectSettingsHint.
  ///
  /// In uz, this message translates to:
  /// **'Nomi, manzil, sanalar, mijozlar'**
  String get projectSettingsHint;

  /// No description provided for @stageUpdateHint.
  ///
  /// In uz, this message translates to:
  /// **'Bosqichni bosib foizni yangilang va mijozga xabar yozing.'**
  String get stageUpdateHint;

  /// No description provided for @overallProgressHint.
  ///
  /// In uz, this message translates to:
  /// **'umumiy progress · bosqichlar o‘rtachasi'**
  String get overallProgressHint;

  /// No description provided for @stage.
  ///
  /// In uz, this message translates to:
  /// **'Bosqich'**
  String get stage;

  /// No description provided for @messageToClient.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga xabar'**
  String get messageToClient;

  /// No description provided for @photo.
  ///
  /// In uz, this message translates to:
  /// **'Surat'**
  String get photo;

  /// No description provided for @notifyClient.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga bildirishnoma'**
  String get notifyClient;

  /// No description provided for @notifyClientHint.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz ilovasida bildirishnoma chiqadi'**
  String get notifyClientHint;

  /// No description provided for @addStage.
  ///
  /// In uz, this message translates to:
  /// **'Bosqich qo‘shish'**
  String get addStage;

  /// No description provided for @editStage.
  ///
  /// In uz, this message translates to:
  /// **'Bosqichni tahrirlash'**
  String get editStage;

  /// No description provided for @stageName.
  ///
  /// In uz, this message translates to:
  /// **'Bosqich nomi'**
  String get stageName;

  /// No description provided for @startDate.
  ///
  /// In uz, this message translates to:
  /// **'Boshlanish sanasi'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In uz, this message translates to:
  /// **'Tugash sanasi'**
  String get endDate;

  /// No description provided for @description.
  ///
  /// In uz, this message translates to:
  /// **'Tavsif'**
  String get description;

  /// No description provided for @postUpdate.
  ///
  /// In uz, this message translates to:
  /// **'Yangilik yozish'**
  String get postUpdate;

  /// No description provided for @receivePayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov qabul qilish'**
  String get receivePayment;

  /// No description provided for @expenseScan.
  ///
  /// In uz, this message translates to:
  /// **'Xarajat · chekni suratga olish'**
  String get expenseScan;

  /// No description provided for @hiddenFromClient.
  ///
  /// In uz, this message translates to:
  /// **'mijozdan yashirin'**
  String get hiddenFromClient;

  /// No description provided for @hasReceipt.
  ///
  /// In uz, this message translates to:
  /// **'chek bor'**
  String get hasReceipt;

  /// No description provided for @addLine.
  ///
  /// In uz, this message translates to:
  /// **'Qator'**
  String get addLine;

  /// No description provided for @saveAsVersion.
  ///
  /// In uz, this message translates to:
  /// **'v{n} sifatida saqlash'**
  String saveAsVersion(Object n);

  /// No description provided for @estimateVersionHint.
  ///
  /// In uz, this message translates to:
  /// **'Smeta o‘zgarsa, yangi versiya saqlanadi va mijozga ko‘rinadi.'**
  String get estimateVersionHint;

  /// No description provided for @unsavedChanges.
  ///
  /// In uz, this message translates to:
  /// **'Saqlanmagan o‘zgarishlar'**
  String get unsavedChanges;

  /// No description provided for @lineName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi'**
  String get lineName;

  /// No description provided for @unit.
  ///
  /// In uz, this message translates to:
  /// **'Birlik'**
  String get unit;

  /// No description provided for @quantity.
  ///
  /// In uz, this message translates to:
  /// **'Miqdor'**
  String get quantity;

  /// No description provided for @price.
  ///
  /// In uz, this message translates to:
  /// **'Narx'**
  String get price;

  /// No description provided for @amountSum.
  ///
  /// In uz, this message translates to:
  /// **'Summa, so‘m'**
  String get amountSum;

  /// No description provided for @addPaymentRow.
  ///
  /// In uz, this message translates to:
  /// **'Jadvalga to‘lov qo‘shish'**
  String get addPaymentRow;

  /// No description provided for @scheduledPayment.
  ///
  /// In uz, this message translates to:
  /// **'Jadvaldagi to‘lov'**
  String get scheduledPayment;

  /// No description provided for @paymentTitle.
  ///
  /// In uz, this message translates to:
  /// **'Nomi (masalan, 5-to‘lov)'**
  String get paymentTitle;

  /// No description provided for @date.
  ///
  /// In uz, this message translates to:
  /// **'Sana'**
  String get date;

  /// No description provided for @dueDate.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov sanasi'**
  String get dueDate;

  /// No description provided for @paymentMethod.
  ///
  /// In uz, this message translates to:
  /// **'To‘lov usuli'**
  String get paymentMethod;

  /// No description provided for @note.
  ///
  /// In uz, this message translates to:
  /// **'Izoh'**
  String get note;

  /// No description provided for @attachReceipt.
  ///
  /// In uz, this message translates to:
  /// **'Kvitansiya biriktirish'**
  String get attachReceipt;

  /// No description provided for @savePayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lovni saqlash'**
  String get savePayment;

  /// No description provided for @afterSavePaid.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangandan keyin to‘langan'**
  String get afterSavePaid;

  /// No description provided for @remains.
  ///
  /// In uz, this message translates to:
  /// **'Qoladi'**
  String get remains;

  /// No description provided for @newExpense.
  ///
  /// In uz, this message translates to:
  /// **'Yangi xarajat'**
  String get newExpense;

  /// No description provided for @editExpense.
  ///
  /// In uz, this message translates to:
  /// **'Xarajatni tahrirlash'**
  String get editExpense;

  /// No description provided for @takeReceiptPhoto.
  ///
  /// In uz, this message translates to:
  /// **'Chekni suratga oling'**
  String get takeReceiptPhoto;

  /// No description provided for @takeReceiptPhotoHint.
  ///
  /// In uz, this message translates to:
  /// **'Surat xarajatga biriktiriladi'**
  String get takeReceiptPhotoHint;

  /// No description provided for @receiptAttached.
  ///
  /// In uz, this message translates to:
  /// **'Chek biriktirildi'**
  String get receiptAttached;

  /// No description provided for @calcFromQty.
  ///
  /// In uz, this message translates to:
  /// **'Miqdor × narxdan hisoblanadi'**
  String get calcFromQty;

  /// No description provided for @estimateLine.
  ///
  /// In uz, this message translates to:
  /// **'Smeta qatori'**
  String get estimateLine;

  /// No description provided for @noLine.
  ///
  /// In uz, this message translates to:
  /// **'Smeta qatorisiz'**
  String get noLine;

  /// No description provided for @supplier.
  ///
  /// In uz, this message translates to:
  /// **'Yetkazib beruvchi'**
  String get supplier;

  /// No description provided for @type.
  ///
  /// In uz, this message translates to:
  /// **'Turi'**
  String get type;

  /// No description provided for @showToClient.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga ko‘rsatish'**
  String get showToClient;

  /// No description provided for @showToClientHint.
  ///
  /// In uz, this message translates to:
  /// **'Xarajatlar tarixida chek bilan ko‘rinadi'**
  String get showToClientHint;

  /// No description provided for @saveExpense.
  ///
  /// In uz, this message translates to:
  /// **'Xarajatni saqlash'**
  String get saveExpense;

  /// No description provided for @uploadFile.
  ///
  /// In uz, this message translates to:
  /// **'Fayl yuklash'**
  String get uploadFile;

  /// No description provided for @fromCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kameradan surat'**
  String get fromCamera;

  /// No description provided for @fromCameraHint.
  ///
  /// In uz, this message translates to:
  /// **'Obyekt yoki qog‘ozdagi chizma'**
  String get fromCameraHint;

  /// No description provided for @fromGallery.
  ///
  /// In uz, this message translates to:
  /// **'Galereyadan'**
  String get fromGallery;

  /// No description provided for @fromGalleryHint.
  ///
  /// In uz, this message translates to:
  /// **'Renderlar va suratlar'**
  String get fromGalleryHint;

  /// No description provided for @fromFiles.
  ///
  /// In uz, this message translates to:
  /// **'Fayllardan'**
  String get fromFiles;

  /// No description provided for @fromFilesHint.
  ///
  /// In uz, this message translates to:
  /// **'PDF, DWG, XLSX'**
  String get fromFilesHint;

  /// No description provided for @newVersionOf.
  ///
  /// In uz, this message translates to:
  /// **'Mavjud faylga yangi versiya'**
  String get newVersionOf;

  /// No description provided for @newVersionHint.
  ///
  /// In uz, this message translates to:
  /// **'Eski versiyalar tarixda qoladi'**
  String get newVersionHint;

  /// No description provided for @newVersion.
  ///
  /// In uz, this message translates to:
  /// **'Yangi versiya'**
  String get newVersion;

  /// No description provided for @hide.
  ///
  /// In uz, this message translates to:
  /// **'Yashirish'**
  String get hide;

  /// No description provided for @unhide.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga ko‘rsatish'**
  String get unhide;

  /// No description provided for @hidden.
  ///
  /// In uz, this message translates to:
  /// **'Yashirin'**
  String get hidden;

  /// No description provided for @title.
  ///
  /// In uz, this message translates to:
  /// **'Nomi'**
  String get title;

  /// No description provided for @category.
  ///
  /// In uz, this message translates to:
  /// **'Toifa'**
  String get category;

  /// No description provided for @changeNote.
  ///
  /// In uz, this message translates to:
  /// **'O‘zgarishlar izohi'**
  String get changeNote;

  /// No description provided for @changeNoteHint.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz versiyalar tarixida shu izohni ko‘radi'**
  String get changeNoteHint;

  /// No description provided for @notifyNewVersion.
  ///
  /// In uz, this message translates to:
  /// **'Mijozga xabar berish'**
  String get notifyNewVersion;

  /// No description provided for @hideFromClient.
  ///
  /// In uz, this message translates to:
  /// **'Mijozdan yashirish'**
  String get hideFromClient;

  /// No description provided for @uploadAsVersion.
  ///
  /// In uz, this message translates to:
  /// **'v{n} sifatida yuklash'**
  String uploadAsVersion(Object n);

  /// No description provided for @upload.
  ///
  /// In uz, this message translates to:
  /// **'Yuklash'**
  String get upload;

  /// No description provided for @chooseFile.
  ///
  /// In uz, this message translates to:
  /// **'Faylni tanlang'**
  String get chooseFile;

  /// No description provided for @filesHint.
  ///
  /// In uz, this message translates to:
  /// **'Qatorni bosib turing: yangi versiya yoki yashirish.'**
  String get filesHint;

  /// No description provided for @uploading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda… {pct}%'**
  String uploading(Object pct);

  /// No description provided for @ezvizConnected.
  ///
  /// In uz, this message translates to:
  /// **'EZVIZ ulangan'**
  String get ezvizConnected;

  /// No description provided for @ezvizNotConnected.
  ///
  /// In uz, this message translates to:
  /// **'EZVIZ ulanmagan — kalitlarni kiriting'**
  String get ezvizNotConnected;

  /// No description provided for @ezvizKeys.
  ///
  /// In uz, this message translates to:
  /// **'EZVIZ kalitlari'**
  String get ezvizKeys;

  /// No description provided for @ezvizKeysHint.
  ///
  /// In uz, this message translates to:
  /// **'Faqat menejerlar uchun'**
  String get ezvizKeysHint;

  /// No description provided for @ezvizKeysText.
  ///
  /// In uz, this message translates to:
  /// **'EZVIZ Open Platform’dagi AppKey va AppSecret. Server ularni tekshirib, shifrlab saqlaydi.'**
  String get ezvizKeysText;

  /// No description provided for @region.
  ///
  /// In uz, this message translates to:
  /// **'Hudud'**
  String get region;

  /// No description provided for @regionAuto.
  ///
  /// In uz, this message translates to:
  /// **'Avtomatik'**
  String get regionAuto;

  /// No description provided for @disconnect.
  ///
  /// In uz, this message translates to:
  /// **'Uzish'**
  String get disconnect;

  /// No description provided for @addCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kamera qo‘shish'**
  String get addCamera;

  /// No description provided for @addCameraHint.
  ///
  /// In uz, this message translates to:
  /// **'Kamera Wi-Fi’ga EZVIZ ilovasi orqali ulangan bo‘lishi kerak. Seriya raqami va 6 harfli tasdiqlash kodi kamera tagidagi yorliqda.'**
  String get addCameraHint;

  /// No description provided for @serial.
  ///
  /// In uz, this message translates to:
  /// **'Seriya raqami'**
  String get serial;

  /// No description provided for @verifyCode.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlash kodi'**
  String get verifyCode;

  /// No description provided for @cameraName.
  ///
  /// In uz, this message translates to:
  /// **'Nomi'**
  String get cameraName;

  /// No description provided for @cameraNameHint.
  ///
  /// In uz, this message translates to:
  /// **'Mijoz ko‘radigan nom'**
  String get cameraNameHint;

  /// No description provided for @checkAndAdd.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirish va qo‘shish'**
  String get checkAndAdd;

  /// No description provided for @unassigned.
  ///
  /// In uz, this message translates to:
  /// **'Biriktirilmagan'**
  String get unassigned;

  /// No description provided for @assign.
  ///
  /// In uz, this message translates to:
  /// **'Biriktirish'**
  String get assign;

  /// No description provided for @filterOffline.
  ///
  /// In uz, this message translates to:
  /// **'Oflayn · {n}'**
  String filterOffline(Object n);

  /// No description provided for @filterUnassigned.
  ///
  /// In uz, this message translates to:
  /// **'Biriktirilmagan · {n}'**
  String filterUnassigned(Object n);

  /// No description provided for @noProject.
  ///
  /// In uz, this message translates to:
  /// **'Loyihasiz'**
  String get noProject;

  /// No description provided for @unlink.
  ///
  /// In uz, this message translates to:
  /// **'Loyihadan ajratish'**
  String get unlink;

  /// No description provided for @removeCamera.
  ///
  /// In uz, this message translates to:
  /// **'Kamerani o‘chirish'**
  String get removeCamera;

  /// No description provided for @rename.
  ///
  /// In uz, this message translates to:
  /// **'Nomini o‘zgartirish'**
  String get rename;

  /// No description provided for @tabClientsN.
  ///
  /// In uz, this message translates to:
  /// **'Mijozlar · {n}'**
  String tabClientsN(Object n);

  /// No description provided for @tabManagersN.
  ///
  /// In uz, this message translates to:
  /// **'Menejerlar · {n}'**
  String tabManagersN(Object n);

  /// No description provided for @searchPeople.
  ///
  /// In uz, this message translates to:
  /// **'Ism yoki telefon'**
  String get searchPeople;

  /// No description provided for @peopleHint.
  ///
  /// In uz, this message translates to:
  /// **'Login va vaqtinchalik parolni mijozga o‘zingiz yetkazasiz.'**
  String get peopleHint;

  /// No description provided for @addUser.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi qo‘shish'**
  String get addUser;

  /// No description provided for @editUser.
  ///
  /// In uz, this message translates to:
  /// **'Foydalanuvchi'**
  String get editUser;

  /// No description provided for @role.
  ///
  /// In uz, this message translates to:
  /// **'Rol'**
  String get role;

  /// No description provided for @roleClientHint.
  ///
  /// In uz, this message translates to:
  /// **'Faqat o‘z loyihalarini ko‘radi'**
  String get roleClientHint;

  /// No description provided for @roleManagerHint.
  ///
  /// In uz, this message translates to:
  /// **'Hammasini boshqaradi'**
  String get roleManagerHint;

  /// No description provided for @fullName.
  ///
  /// In uz, this message translates to:
  /// **'To‘liq ism'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @tempPassword.
  ///
  /// In uz, this message translates to:
  /// **'Vaqtinchalik parol'**
  String get tempPassword;

  /// No description provided for @generate.
  ///
  /// In uz, this message translates to:
  /// **'Yaratish'**
  String get generate;

  /// No description provided for @tempPasswordHint.
  ///
  /// In uz, this message translates to:
  /// **'Kamida 8 belgi. Birinchi kirishda almashtirish so‘raladi.'**
  String get tempPasswordHint;

  /// No description provided for @projects.
  ///
  /// In uz, this message translates to:
  /// **'Loyihalar'**
  String get projects;

  /// No description provided for @you.
  ///
  /// In uz, this message translates to:
  /// **'Siz'**
  String get you;

  /// No description provided for @allProjects.
  ///
  /// In uz, this message translates to:
  /// **'Barcha loyihalar'**
  String get allProjects;

  /// No description provided for @deactivated.
  ///
  /// In uz, this message translates to:
  /// **'O‘chirilgan'**
  String get deactivated;

  /// No description provided for @deactivate.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni o‘chirish'**
  String get deactivate;

  /// No description provided for @activate.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni yoqish'**
  String get activate;

  /// No description provided for @resetPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni tiklash'**
  String get resetPassword;

  /// No description provided for @call.
  ///
  /// In uz, this message translates to:
  /// **'Qo‘ng‘iroq qilish'**
  String get call;

  /// No description provided for @lastLogin.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi kirish {date}'**
  String lastLogin(Object date);

  /// No description provided for @neverSignedIn.
  ///
  /// In uz, this message translates to:
  /// **'Hali kirmagan'**
  String get neverSignedIn;

  /// No description provided for @passwordReset.
  ///
  /// In uz, this message translates to:
  /// **'Yangi vaqtinchalik parol: {password}'**
  String passwordReset(Object password);

  /// No description provided for @language.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get language;

  /// No description provided for @changePassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni o‘zgartirish'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In uz, this message translates to:
  /// **'Joriy parol'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In uz, this message translates to:
  /// **'Yangi parol'**
  String get newPassword;

  /// No description provided for @repeatPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni takrorlang'**
  String get repeatPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In uz, this message translates to:
  /// **'Parollar mos emas'**
  String get passwordsDontMatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In uz, this message translates to:
  /// **'Kamida 8 belgi'**
  String get passwordTooShort;

  /// No description provided for @mustChangeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yangi parol o‘rnating'**
  String get mustChangeTitle;

  /// No description provided for @mustChangeText.
  ///
  /// In uz, this message translates to:
  /// **'Siz vaqtinchalik parol bilan kirdingiz. Davom etish uchun o‘z parolingizni o‘rnating.'**
  String get mustChangeText;

  /// No description provided for @passwordChanged.
  ///
  /// In uz, this message translates to:
  /// **'Parol o‘zgartirildi'**
  String get passwordChanged;

  /// No description provided for @help.
  ///
  /// In uz, this message translates to:
  /// **'Yordam'**
  String get help;

  /// No description provided for @helpHint.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali yozing'**
  String get helpHint;

  /// No description provided for @logout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get logout;

  /// No description provided for @appVersion.
  ///
  /// In uz, this message translates to:
  /// **'INDO {v}'**
  String appVersion(Object v);

  /// No description provided for @account.
  ///
  /// In uz, this message translates to:
  /// **'Hisob'**
  String get account;

  /// No description provided for @appSection.
  ///
  /// In uz, this message translates to:
  /// **'Ilova'**
  String get appSection;

  /// No description provided for @loginLabel.
  ///
  /// In uz, this message translates to:
  /// **'{role} · login: {login}'**
  String loginLabel(Object role, Object login);

  /// No description provided for @projectName.
  ///
  /// In uz, this message translates to:
  /// **'Loyiha nomi'**
  String get projectName;

  /// No description provided for @objectType.
  ///
  /// In uz, this message translates to:
  /// **'Obyekt turi'**
  String get objectType;

  /// No description provided for @address.
  ///
  /// In uz, this message translates to:
  /// **'Manzil'**
  String get address;

  /// No description provided for @area.
  ///
  /// In uz, this message translates to:
  /// **'Maydon, m²'**
  String get area;

  /// No description provided for @status.
  ///
  /// In uz, this message translates to:
  /// **'Holat'**
  String get status;

  /// No description provided for @startsOn.
  ///
  /// In uz, this message translates to:
  /// **'Boshlanish sanasi'**
  String get startsOn;

  /// No description provided for @handoverDate.
  ///
  /// In uz, this message translates to:
  /// **'Topshirish sanasi'**
  String get handoverDate;

  /// No description provided for @access.
  ///
  /// In uz, this message translates to:
  /// **'Kirish huquqi'**
  String get access;

  /// No description provided for @accessHint.
  ///
  /// In uz, this message translates to:
  /// **'Mijozlar faqat o‘z loyihalarini ko‘radi: fayllar, moliya, bosqichlar, kameralar.'**
  String get accessHint;

  /// No description provided for @deleteProject.
  ///
  /// In uz, this message translates to:
  /// **'Loyihani o‘chirish'**
  String get deleteProject;

  /// No description provided for @deleteProjectHint.
  ///
  /// In uz, this message translates to:
  /// **'Barcha fayllar, moliya va bosqichlar butunlay o‘chiriladi. Qaytarib bo‘lmaydi.'**
  String get deleteProjectHint;

  /// No description provided for @createProject.
  ///
  /// In uz, this message translates to:
  /// **'Loyiha yaratish'**
  String get createProject;

  /// No description provided for @selectProject.
  ///
  /// In uz, this message translates to:
  /// **'Loyihani tanlang'**
  String get selectProject;

  /// No description provided for @responsibleManager.
  ///
  /// In uz, this message translates to:
  /// **'Mas’ul menejer'**
  String get responsibleManager;

  /// No description provided for @notSet.
  ///
  /// In uz, this message translates to:
  /// **'Belgilanmagan'**
  String get notSet;

  /// No description provided for @select.
  ///
  /// In uz, this message translates to:
  /// **'Tanlash'**
  String get select;

  /// No description provided for @m2.
  ///
  /// In uz, this message translates to:
  /// **'{n} m²'**
  String m2(Object n);

  /// No description provided for @versionsLabel.
  ///
  /// In uz, this message translates to:
  /// **'Versiyalar'**
  String get versionsLabel;

  /// No description provided for @estimateVersionsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Smeta versiyalari'**
  String get estimateVersionsTitle;

  /// No description provided for @noEstimate.
  ///
  /// In uz, this message translates to:
  /// **'Smeta hali kiritilmagan'**
  String get noEstimate;

  /// No description provided for @stagePlanSpent.
  ///
  /// In uz, this message translates to:
  /// **'{spent} / {plan} so‘m'**
  String stagePlanSpent(Object spent, Object plan);

  /// No description provided for @downloadReceipt.
  ///
  /// In uz, this message translates to:
  /// **'Chekni ochish'**
  String get downloadReceipt;

  /// No description provided for @markPaid.
  ///
  /// In uz, this message translates to:
  /// **'To‘landi deb belgilash'**
  String get markPaid;

  /// No description provided for @editPayment.
  ///
  /// In uz, this message translates to:
  /// **'To‘lovni tahrirlash'**
  String get editPayment;

  /// No description provided for @required.
  ///
  /// In uz, this message translates to:
  /// **'Majburiy maydon'**
  String get required;

  /// No description provided for @invalidNumber.
  ///
  /// In uz, this message translates to:
  /// **'Raqam kiriting'**
  String get invalidNumber;

  /// No description provided for @sending.
  ///
  /// In uz, this message translates to:
  /// **'Yuborilmoqda…'**
  String get sending;

  /// No description provided for @photos.
  ///
  /// In uz, this message translates to:
  /// **'Suratlar'**
  String get photos;

  /// No description provided for @cameraLabel.
  ///
  /// In uz, this message translates to:
  /// **'Kamera'**
  String get cameraLabel;

  /// No description provided for @done.
  ///
  /// In uz, this message translates to:
  /// **'Tayyor'**
  String get done;

  /// No description provided for @copy.
  ///
  /// In uz, this message translates to:
  /// **'Nusxa olish'**
  String get copy;

  /// No description provided for @ezvizSaveKeys.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirish va saqlash'**
  String get ezvizSaveKeys;

  /// No description provided for @ezvizSource.
  ///
  /// In uz, this message translates to:
  /// **'Manba: {source}'**
  String ezvizSource(Object source);

  /// No description provided for @liveView.
  ///
  /// In uz, this message translates to:
  /// **'Jonli ko‘rish'**
  String get liveView;

  /// No description provided for @pickProjectFirst.
  ///
  /// In uz, this message translates to:
  /// **'Avval loyihani tanlang'**
  String get pickProjectFirst;

  /// No description provided for @quickAddTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tez qo‘shish'**
  String get quickAddTitle;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return LEn();
    case 'ru':
      return LRu();
    case 'uz':
      return LUz();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
