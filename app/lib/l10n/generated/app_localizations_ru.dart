// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'INDO';

  @override
  String get loginTitle => 'Вход в систему';

  @override
  String get loginSubtitle =>
      'Введите логин и пароль, выданные администратором.';

  @override
  String get loginLabel => 'Логин';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get fieldRequired => 'Заполните поле';

  @override
  String get networkError => 'Нет связи с сервером. Проверьте интернет.';

  @override
  String get unknownError => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get forbiddenError => 'У вас нет доступа.';

  @override
  String get retry => 'Повторить';

  @override
  String get tabProjects => 'Объекты';

  @override
  String get tabPeople => 'Люди';

  @override
  String get tabMore => 'Ещё';

  @override
  String get projectsTitle => 'Объекты';

  @override
  String get projectsEmptySubtitle => 'Объектов пока нет';

  @override
  String get projectsEmptyTitle => 'Добавьте первый объект';

  @override
  String get projectsEmptyBody =>
      'Укажите название и адрес, затем загрузите чертежи и назначьте прорабов.';

  @override
  String get newProject => 'Новый объект';

  @override
  String get peopleTitle => 'Люди';

  @override
  String get searchHint => 'Имя, логин или телефон';

  @override
  String get filterAll => 'Все';

  @override
  String get roleAdmin => 'Администратор';

  @override
  String get roleForeman => 'Прораб';

  @override
  String get newUser => 'Новый пользователь';

  @override
  String get editUser => 'Редактирование';

  @override
  String get nameLabel => 'Имя и фамилия';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get roleLabel => 'Роль';

  @override
  String get passwordNewHint => 'Минимум 8 символов';

  @override
  String get passwordKeepHint => 'Оставьте пустым, чтобы не менять';

  @override
  String get newPasswordLabel => 'Новый пароль';

  @override
  String get activeLabel => 'Может входить';

  @override
  String get activeHint =>
      'Выключите, чтобы закрыть доступ, не удаляя аккаунт.';

  @override
  String get inactiveBadge => 'Отключён';

  @override
  String get youBadge => 'Вы';

  @override
  String get save => 'Сохранить';

  @override
  String get create => 'Создать';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteUser => 'Удалить пользователя';

  @override
  String get deleteUserTitle => 'Удалить пользователя?';

  @override
  String get saved => 'Сохранено';

  @override
  String get userCreated => 'Пользователь создан';

  @override
  String get noUsersFound => 'Никого не найдено';

  @override
  String get noUsersFoundBody => 'Измените поиск или фильтр.';

  @override
  String get moreTitle => 'Ещё';

  @override
  String get account => 'Аккаунт';

  @override
  String get language => 'Язык';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutTitle => 'Выйти из INDO?';

  @override
  String get signOutBody => 'Чтобы вернуться, понадобятся логин и пароль.';

  @override
  String get menu => 'Меню';

  @override
  String get close => 'Закрыть';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пользователей',
      few: '$count пользователя',
      one: '$count пользователь',
      zero: 'Нет пользователей',
    );
    return '$_temp0';
  }

  @override
  String deleteUserBody(String name) {
    return '$name больше не сможет войти. Действие нельзя отменить.';
  }

  @override
  String get userDeleted => 'Пользователь удалён';

  @override
  String get foremanProjectsEmptyTitle => 'Объектов пока нет';

  @override
  String get foremanProjectsEmptyBody =>
      'Когда администратор назначит вас на объект, он появится здесь.';

  @override
  String get noProjectsFound => 'Ничего не найдено';

  @override
  String get noProjectsFoundBody => 'Попробуйте другой запрос или этап.';

  @override
  String get projectSearchHint => 'Название или адрес';

  @override
  String get statusDesign => 'Проект';

  @override
  String get statusApproval => 'Разрешения';

  @override
  String get statusConstruction => 'Стройка';

  @override
  String get statusFinishing => 'Отделка';

  @override
  String get statusReady => 'Готово';

  @override
  String get stageLabel => 'Этап';

  @override
  String get editProject => 'Редактировать объект';

  @override
  String get projectNameLabel => 'Название объекта';

  @override
  String get projectNameHint => 'Например, ЖК Юнусабад';

  @override
  String get addressLabel => 'Адрес';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get optional => 'Необязательно';

  @override
  String get projectCreated => 'Объект создан';

  @override
  String get deleteProject => 'Удалить объект';

  @override
  String get deleteProjectTitle => 'Удалить объект?';

  @override
  String get projectDeleted => 'Объект удалён';

  @override
  String get moreActions => 'Ещё';

  @override
  String get foremenTitle => 'Прорабы';

  @override
  String get noForemenAssigned => 'Прорабы не назначены';

  @override
  String get manage => 'Изменить';

  @override
  String get assignForemen => 'Назначить прорабов';

  @override
  String get assignForemenHint =>
      'Назначенные прорабы видят этот объект и его файлы.';

  @override
  String get newForeman => 'Новый прораб';

  @override
  String get noForemenYet => 'Прорабов пока нет';

  @override
  String get noForemenYetBody =>
      'Создайте аккаунт прораба, чтобы назначить его.';

  @override
  String get foremenSaved => 'Прорабы обновлены';

  @override
  String get filesTitle => 'Файлы';

  @override
  String get categoryRender => 'Рендеры';

  @override
  String get categoryStructure => 'Конструктив';

  @override
  String get categorySchema => 'Схемы';

  @override
  String get categoryOther => 'Прочее';

  @override
  String get categoryLabel => 'Тип';

  @override
  String get noFilesTitle => 'Файлов пока нет';

  @override
  String get noFilesAdminBody => 'Загрузите рендеры, конструктив и схемы.';

  @override
  String get noFilesForemanBody => 'Администратор ещё не загрузил сюда файлы.';

  @override
  String get uploadFile => 'Загрузить файл';

  @override
  String get chooseFile => 'Выберите файл';

  @override
  String get uploadFormatsHint =>
      'PDF, изображения, DWG, 3D-модели, офисные файлы — до 200 МБ';

  @override
  String get changeFile => 'Заменить';

  @override
  String get fileNameLabel => 'Название';

  @override
  String get noteLabel => 'Что изменилось';

  @override
  String get noteHint => 'Например, обновлены цвета фасада';

  @override
  String get upload => 'Загрузить';

  @override
  String get fileUploaded => 'Файл загружен';

  @override
  String get fileTooLarge => 'Файл больше 200 МБ.';

  @override
  String get uploadNewVersion => 'Загрузить новую версию';

  @override
  String get versionHistory => 'История версий';

  @override
  String get currentVersion => 'Текущая';

  @override
  String get open => 'Открыть';

  @override
  String get download => 'Скачать';

  @override
  String get cantOpenFile => 'Не удалось открыть файл.';

  @override
  String get editFile => 'Редактировать файл';

  @override
  String get deleteFile => 'Удалить файл';

  @override
  String get deleteFileTitle => 'Удалить файл?';

  @override
  String get fileDeleted => 'Файл удалён';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count объектов',
      few: '$count объекта',
      one: '$count объект',
      zero: 'Нет объектов',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлов',
      few: '$count файла',
      one: '$count файл',
      zero: 'Нет файлов',
    );
    return '$_temp0';
  }

  @override
  String versionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count версий',
      few: '$count версии',
      one: '$count версия',
    );
    return '$_temp0';
  }

  @override
  String saveSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранить — $count прорабов',
      few: 'Сохранить — $count прораба',
      one: 'Сохранить — $count прораб',
      zero: 'Сохранить — без прорабов',
    );
    return '$_temp0';
  }

  @override
  String uploading(int percent) {
    return 'Загрузка… $percent%';
  }

  @override
  String versionShort(int version) {
    return 'v$version';
  }

  @override
  String versionUploaded(int version) {
    return 'Версия $version загружена';
  }

  @override
  String deleteProjectBody(String name) {
    return 'Объект «$name» и все его файлы будут удалены. Это нельзя отменить.';
  }

  @override
  String deleteFileBody(String name) {
    return 'Файл «$name» и все его версии будут удалены. Это нельзя отменить.';
  }
}
