// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appName => 'INDO';

  @override
  String get loginTitle => 'Tizimga kirish';

  @override
  String get loginSubtitle => 'Administrator bergan login va parolni kiriting.';

  @override
  String get loginLabel => 'Login';

  @override
  String get passwordLabel => 'Parol';

  @override
  String get signIn => 'Kirish';

  @override
  String get showPassword => 'Parolni ko‘rsatish';

  @override
  String get hidePassword => 'Parolni yashirish';

  @override
  String get fieldRequired => 'Maydonni to‘ldiring';

  @override
  String get networkError => 'Server bilan aloqa yo‘q. Internetni tekshiring.';

  @override
  String get unknownError => 'Nimadir xato ketdi. Qayta urinib ko‘ring.';

  @override
  String get forbiddenError => 'Sizda bunga ruxsat yo‘q.';

  @override
  String get retry => 'Qayta urinish';

  @override
  String get tabProjects => 'Obyektlar';

  @override
  String get tabPeople => 'Odamlar';

  @override
  String get tabMore => 'Yana';

  @override
  String get projectsTitle => 'Obyektlar';

  @override
  String get projectsEmptySubtitle => 'Hali obyekt yo‘q';

  @override
  String get projectsEmptyTitle => 'Birinchi obyektni qo‘shing';

  @override
  String get projectsEmptyBody =>
      'Nom va manzilni kiriting, so‘ng chizmalarni yuklang va prorablarni biriktiring.';

  @override
  String get newProject => 'Yangi obyekt';

  @override
  String get peopleTitle => 'Odamlar';

  @override
  String get searchHint => 'Ism, login yoki telefon';

  @override
  String get filterAll => 'Hammasi';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleForeman => 'Prorab';

  @override
  String get newUser => 'Yangi foydalanuvchi';

  @override
  String get editUser => 'Tahrirlash';

  @override
  String get nameLabel => 'Ism familiya';

  @override
  String get phoneLabel => 'Telefon';

  @override
  String get roleLabel => 'Rol';

  @override
  String get passwordNewHint => 'Kamida 8 belgi';

  @override
  String get passwordKeepHint => 'O‘zgartirmaslik uchun bo‘sh qoldiring';

  @override
  String get newPasswordLabel => 'Yangi parol';

  @override
  String get activeLabel => 'Tizimga kira oladi';

  @override
  String get activeHint =>
      'Hisobni o‘chirmasdan kirishni yopish uchun o‘chiring.';

  @override
  String get inactiveBadge => 'O‘chirilgan';

  @override
  String get youBadge => 'Siz';

  @override
  String get save => 'Saqlash';

  @override
  String get create => 'Yaratish';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get delete => 'O‘chirish';

  @override
  String get deleteUser => 'Foydalanuvchini o‘chirish';

  @override
  String get deleteUserTitle => 'Foydalanuvchini o‘chirasizmi?';

  @override
  String get saved => 'Saqlandi';

  @override
  String get userCreated => 'Foydalanuvchi qo‘shildi';

  @override
  String get noUsersFound => 'Hech kim topilmadi';

  @override
  String get noUsersFoundBody => 'Boshqa so‘z yoki filtr bilan qidiring.';

  @override
  String get moreTitle => 'Yana';

  @override
  String get account => 'Hisob';

  @override
  String get language => 'Til';

  @override
  String get signOut => 'Chiqish';

  @override
  String get signOutTitle => 'INDOdan chiqasizmi?';

  @override
  String get signOutBody => 'Qaytish uchun login va parol kerak bo‘ladi.';

  @override
  String get menu => 'Menyu';

  @override
  String get close => 'Yopish';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta foydalanuvchi',
      zero: 'Foydalanuvchi yo‘q',
    );
    return '$_temp0';
  }

  @override
  String deleteUserBody(String name) {
    return '$name tizimga kira olmaydi. Bu amalni qaytarib bo‘lmaydi.';
  }

  @override
  String get userDeleted => 'Foydalanuvchi o‘chirildi';

  @override
  String get foremanProjectsEmptyTitle => 'Hali obyekt biriktirilmagan';

  @override
  String get foremanProjectsEmptyBody =>
      'Administrator sizni obyektga biriktirgach, u shu yerda ko‘rinadi.';

  @override
  String get noProjectsFound => 'Hech narsa topilmadi';

  @override
  String get noProjectsFoundBody => 'Boshqa so‘z yoki bosqichni tanlang.';

  @override
  String get projectSearchHint => 'Nom yoki manzil';

  @override
  String get statusDesign => 'Dizayn';

  @override
  String get statusApproval => 'Tasdiq';

  @override
  String get statusConstruction => 'Qurilish';

  @override
  String get statusFinishing => 'Pardoz';

  @override
  String get statusReady => 'Tayyor';

  @override
  String get stageLabel => 'Bosqich';

  @override
  String get editProject => 'Obyektni tahrirlash';

  @override
  String get projectNameLabel => 'Obyekt nomi';

  @override
  String get projectNameHint => 'Masalan, Yunusobod Residence';

  @override
  String get addressLabel => 'Manzil';

  @override
  String get descriptionLabel => 'Tavsif';

  @override
  String get optional => 'Ixtiyoriy';

  @override
  String get projectCreated => 'Obyekt yaratildi';

  @override
  String get deleteProject => 'Obyektni o‘chirish';

  @override
  String get deleteProjectTitle => 'Obyekt o‘chirilsinmi?';

  @override
  String get projectDeleted => 'Obyekt o‘chirildi';

  @override
  String get moreActions => 'Boshqa amallar';

  @override
  String get foremenTitle => 'Prorablar';

  @override
  String get noForemenAssigned => 'Prorab biriktirilmagan';

  @override
  String get manage => 'Boshqarish';

  @override
  String get assignForemen => 'Prorablarni biriktirish';

  @override
  String get assignForemenHint =>
      'Biriktirilgan prorablar ushbu obyekt va uning fayllarini ko‘radi.';

  @override
  String get newForeman => 'Yangi prorab';

  @override
  String get noForemenYet => 'Hali prorablar yo‘q';

  @override
  String get noForemenYetBody =>
      'Bu yerda biriktirish uchun prorab hisobini yarating.';

  @override
  String get foremenSaved => 'Prorablar yangilandi';

  @override
  String get filesTitle => 'Fayllar';

  @override
  String get categoryRender => 'Renderlar';

  @override
  String get categoryStructure => 'Konstruktiv';

  @override
  String get categorySchema => 'Sxemalar';

  @override
  String get categoryOther => 'Boshqa';

  @override
  String get categoryLabel => 'Turi';

  @override
  String get noFilesTitle => 'Hali fayl yo‘q';

  @override
  String get noFilesAdminBody =>
      'Renderlar, konstruktiv chizmalar va sxemalarni yuklang.';

  @override
  String get noFilesForemanBody =>
      'Administrator bu yerga hali fayl yuklamagan.';

  @override
  String get uploadFile => 'Fayl yuklash';

  @override
  String get chooseFile => 'Faylni tanlang';

  @override
  String get uploadFormatsHint =>
      'PDF, rasmlar, DWG, 3D modellar, ofis fayllari — 200 MB gacha';

  @override
  String get changeFile => 'Almashtirish';

  @override
  String get fileNameLabel => 'Nomi';

  @override
  String get noteLabel => 'Nima o‘zgardi';

  @override
  String get noteHint => 'Masalan, fasad ranglari yangilandi';

  @override
  String get upload => 'Yuklash';

  @override
  String get fileUploaded => 'Fayl yuklandi';

  @override
  String get fileTooLarge => 'Fayl 200 MB dan katta.';

  @override
  String get uploadNewVersion => 'Yangi versiyani yuklash';

  @override
  String get versionHistory => 'Versiyalar tarixi';

  @override
  String get currentVersion => 'Joriy';

  @override
  String get open => 'Ochish';

  @override
  String get download => 'Yuklab olish';

  @override
  String get cantOpenFile => 'Faylni ochib bo‘lmadi.';

  @override
  String get editFile => 'Faylni tahrirlash';

  @override
  String get deleteFile => 'Faylni o‘chirish';

  @override
  String get deleteFileTitle => 'Fayl o‘chirilsinmi?';

  @override
  String get fileDeleted => 'Fayl o‘chirildi';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta obyekt',
      zero: 'Obyekt yo‘q',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta fayl',
      zero: 'Fayl yo‘q',
    );
    return '$_temp0';
  }

  @override
  String versionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ta versiya',
    );
    return '$_temp0';
  }

  @override
  String saveSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saqlash — $count ta prorab',
      zero: 'Saqlash — prorabsiz',
    );
    return '$_temp0';
  }

  @override
  String uploading(int percent) {
    return 'Yuklanmoqda… $percent%';
  }

  @override
  String versionShort(int version) {
    return 'v$version';
  }

  @override
  String versionUploaded(int version) {
    return '$version-versiya yuklandi';
  }

  @override
  String deleteProjectBody(String name) {
    return '$name va uning barcha fayllari o‘chiriladi. Buni qaytarib bo‘lmaydi.';
  }

  @override
  String deleteFileBody(String name) {
    return '$name va uning barcha versiyalari o‘chiriladi. Buni qaytarib bo‘lmaydi.';
  }
}
