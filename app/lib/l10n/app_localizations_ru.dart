// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class LRu extends L {
  LRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'INDO';

  @override
  String get login => 'Логин';

  @override
  String get password => 'Пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get welcomeTitle => 'Добро пожаловать в INDO';

  @override
  String get welcomeText => 'Следите за стройкой дома с телефона: файлы, платежи, этапы и камера в прямом эфире.';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get forgotPasswordHint => 'Пароль сбрасывает ваш менеджер. Напишите или позвоните ему.';

  @override
  String get loginHint => 'Логин и пароль выдаёт ваш менеджер.';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get cancel => 'Отмена';

  @override
  String get cancelShort => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get saved => 'Сохранено';

  @override
  String get close => 'Закрыть';

  @override
  String get retry => 'Повторить';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Изменить';

  @override
  String get add => 'Добавить';

  @override
  String get all => 'Все';

  @override
  String get search => 'Поиск';

  @override
  String get errorGeneric => 'Что-то пошло не так.';

  @override
  String get networkError => 'Нет связи с сервером. Проверьте интернет.';

  @override
  String get nothingYet => 'Пока ничего нет';

  @override
  String confirmDelete(Object name) {
    return 'Удалить «$name»?';
  }

  @override
  String get cannotUndo => 'Это нельзя отменить.';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabFiles => 'Файлы';

  @override
  String get tabFinance => 'Финансы';

  @override
  String get tabStages => 'Этапы';

  @override
  String get tabCamera => 'Камера';

  @override
  String get tabProjects => 'Проекты';

  @override
  String get tabCameras => 'Камеры';

  @override
  String get tabPeople => 'Люди';

  @override
  String get tabProfile => 'Профиль';

  @override
  String goodMorning(Object name) {
    return 'Доброе утро, $name';
  }

  @override
  String goodDay(Object name) {
    return 'Добрый день, $name';
  }

  @override
  String goodEvening(Object name) {
    return 'Добрый вечер, $name';
  }

  @override
  String get project => 'Проект';

  @override
  String get yourProjects => 'Ваши проекты';

  @override
  String get newProjectByManager => 'Новый проект добавляет менеджер';

  @override
  String get constructionProgress => 'Ход строительства';

  @override
  String stageOf(Object n, Object total) {
    return 'Этап $n из $total';
  }

  @override
  String handoverOn(Object date) {
    return 'сдача $date';
  }

  @override
  String get nextPayment => 'Следующий платёж';

  @override
  String inDays(Object n) {
    return 'через $n дн.';
  }

  @override
  String get today => 'Сегодня';

  @override
  String overdueDays(Object n) {
    return 'просрочен на $n дн.';
  }

  @override
  String get paidLower => 'оплачено';

  @override
  String estimateShort(Object amount) {
    return 'смета $amount';
  }

  @override
  String get liveCamera => 'Камера';

  @override
  String get live => 'ЭФИР';

  @override
  String get latestNews => 'Последняя новость';

  @override
  String get newFiles => 'Новые файлы';

  @override
  String get roleManager => 'Менеджер';

  @override
  String get roleClient => 'Клиент';

  @override
  String get noProjects => 'Вам ещё не назначен проект.';

  @override
  String get notifications => 'Уведомления';

  @override
  String get markAllRead => 'Прочитано';

  @override
  String get thisWeek => 'На этой неделе';

  @override
  String get earlier => 'Ранее';

  @override
  String get noNotifications => 'Уведомлений нет';

  @override
  String filesCount(Object n) {
    return 'Файлов: $n';
  }

  @override
  String get catRender => 'Рендеры';

  @override
  String get catPlan => 'Планы';

  @override
  String get catSize => 'Размеры';

  @override
  String get catDoc => 'Документы';

  @override
  String get catRenderOne => 'Рендер';

  @override
  String get catPlanOne => 'План';

  @override
  String get catSizeOne => 'Размеры';

  @override
  String get catDocOne => 'Документ';

  @override
  String get newBadge => 'Новое';

  @override
  String get download => 'Скачать';

  @override
  String versionHistory(Object n) {
    return 'История версий · $n';
  }

  @override
  String get current => 'Текущая';

  @override
  String get oldVersion => 'Старая версия';

  @override
  String get currentSuffix => 'текущая';

  @override
  String get pinchToZoom => 'Разведите пальцы, чтобы увеличить';

  @override
  String get noPreview => 'Этот файл нельзя открыть в приложении — скачайте его.';

  @override
  String get paidLabel => 'Оплачено';

  @override
  String estimateOfPct(Object amount, Object pct) {
    return 'Смета $amount · $pct%';
  }

  @override
  String get toPay => 'К оплате';

  @override
  String get spent => 'Потрачено';

  @override
  String get cashBalance => 'Остаток кассы';

  @override
  String get cashBalanceHint => 'оплачено − потрачено';

  @override
  String get tabPayments => 'Платежи';

  @override
  String get tabExpenses => 'Расходы';

  @override
  String get tabEstimate => 'Смета';

  @override
  String get planned => 'Запланировано';

  @override
  String paidCount(Object n) {
    return 'Оплачено · $n';
  }

  @override
  String daysLeft(Object n) {
    return 'осталось $n дн.';
  }

  @override
  String get methodBank => 'Банковский перевод';

  @override
  String get methodCash => 'Наличные';

  @override
  String get methodCard => 'Карта';

  @override
  String get estimateStage => 'Этап сметы';

  @override
  String get qtyTimesPrice => 'Кол-во × цена';

  @override
  String get receiptPhoto => 'Фото чека';

  @override
  String get tapToOpen => 'Нажмите, чтобы открыть';

  @override
  String get typeMaterial => 'Материал';

  @override
  String get typeLabor => 'Оплата труда';

  @override
  String get typeEquipment => 'Техника';

  @override
  String get typeTransport => 'Транспорт';

  @override
  String get typeOther => 'Другое';

  @override
  String get noExpenses => 'Расходов пока нет';

  @override
  String get noPayments => 'График платежей пуст';

  @override
  String estimateVersion(Object n) {
    return 'Смета (v$n)';
  }

  @override
  String leftAmount(Object amount) {
    return 'остаток $amount';
  }

  @override
  String spentAmount(Object amount) {
    return 'расход $amount';
  }

  @override
  String get currency => 'сум';

  @override
  String get unitMln => 'млн';

  @override
  String get unitMlrd => 'млрд';

  @override
  String records(Object n) {
    return 'Записей: $n';
  }

  @override
  String get loadMore => 'Загрузить ещё';

  @override
  String get overallReadiness => 'общая\nготовность';

  @override
  String get onSchedule => 'По плану';

  @override
  String get behindSchedule => 'Отстаёт от плана';

  @override
  String startedOn(Object date) {
    return 'Начало $date';
  }

  @override
  String handoverDateLabel(Object date) {
    return 'Сдача $date';
  }

  @override
  String get statusDone => 'Завершён';

  @override
  String statusInProgress(Object p) {
    return 'В работе · $p%';
  }

  @override
  String get statusWaiting => 'Ожидает';

  @override
  String get news => 'Новости';

  @override
  String authorManager(Object name) {
    return '$name, менеджер';
  }

  @override
  String get noNews => 'Новостей пока нет';

  @override
  String camerasOnSite(Object n) {
    return 'Камеры на объекте · $n';
  }

  @override
  String get online => 'Онлайн';

  @override
  String get offline => 'Офлайн';

  @override
  String offlineTitle(Object name) {
    return '$name — офлайн';
  }

  @override
  String offlineHint(Object date) {
    return 'Последняя связь $date. Менеджер в курсе.';
  }

  @override
  String get takePhoto => 'Снимок';

  @override
  String get quality => 'Качество';

  @override
  String get fullscreen => 'Во весь экран';

  @override
  String get dailyPhotos => 'Ежедневные снимки';

  @override
  String get dailyPhotosHint => 'Каждый день в 12:00 делается снимок, хранится 30 дней.';

  @override
  String get nextCamera => 'Следующая камера';

  @override
  String get noCameras => 'Камеры ещё не подключены';

  @override
  String get webSnapshotMode => 'В браузере вместо эфира — снимок каждые 15 секунд. Видео — в мобильном приложении.';

  @override
  String get connecting => 'Подключение…';

  @override
  String get videoFailed => 'Не удалось открыть видео';

  @override
  String get snapshotSaved => 'Снимок сделан';

  @override
  String get pendingPayments => 'Ожидаемые платежи';

  @override
  String thisMonthCount(Object n) {
    return '$n в этом месяце';
  }

  @override
  String get totalEstimate => 'Сумма смет';

  @override
  String projectsCount(Object n) {
    return 'Проектов: $n';
  }

  @override
  String get onlineLower => 'онлайн';

  @override
  String get searchProjects => 'Проект или клиент';

  @override
  String filterActive(Object n) {
    return 'Активные · $n';
  }

  @override
  String filterAll(Object n) {
    return 'Все · $n';
  }

  @override
  String filterDone(Object n) {
    return 'Завершённые · $n';
  }

  @override
  String get statusDesign => 'Проектирование';

  @override
  String get statusConstruction => 'Строится';

  @override
  String get statusPaused => 'Приостановлен';

  @override
  String get statusCompleted => 'Завершён';

  @override
  String get typeHouse => 'Частный дом';

  @override
  String get typeApartment => 'Квартира';

  @override
  String get typeOffice => 'Офис';

  @override
  String paidPct(Object pct) {
    return 'Оплачено $pct%';
  }

  @override
  String get progress => 'Прогресс';

  @override
  String get quickExpense => 'Расход';

  @override
  String get quickPayment => 'Платёж';

  @override
  String get quickNews => 'Новость';

  @override
  String get quickFile => 'Файл';

  @override
  String get quickExpenseHint => 'с фото чека';

  @override
  String get quickPaymentHint => 'принять от клиента';

  @override
  String get quickNewsHint => 'фото и прогресс';

  @override
  String get quickFileHint => 'или новая версия';

  @override
  String get connectCamera => 'Подключить камеру';

  @override
  String get connectCameraHint => 'Серийный номер и код';

  @override
  String get newProject => 'Новый проект';

  @override
  String get newProjectHint => 'Клиента и смету можно добавить позже';

  @override
  String get stagesAndProgress => 'Этапы и прогресс';

  @override
  String get financeAndEstimate => 'Финансы и смета';

  @override
  String filesSummary(Object n, Object h) {
    return '$n · скрыто от клиента: $h';
  }

  @override
  String camerasSummary(Object n, Object o) {
    return '$n · офлайн: $o';
  }

  @override
  String get clients => 'Клиенты';

  @override
  String get projectSettings => 'Настройки проекта';

  @override
  String get projectSettingsHint => 'Название, адрес, даты, клиенты';

  @override
  String get stageUpdateHint => 'Нажмите на этап, чтобы обновить процент и написать клиенту.';

  @override
  String get overallProgressHint => 'общий прогресс · среднее по этапам';

  @override
  String get stage => 'Этап';

  @override
  String get messageToClient => 'Сообщение клиенту';

  @override
  String get photo => 'Фото';

  @override
  String get notifyClient => 'Уведомить клиента';

  @override
  String get notifyClientHint => 'Клиент получит уведомление в приложении';

  @override
  String get addStage => 'Добавить этап';

  @override
  String get editStage => 'Изменить этап';

  @override
  String get stageName => 'Название этапа';

  @override
  String get startDate => 'Дата начала';

  @override
  String get endDate => 'Дата окончания';

  @override
  String get description => 'Описание';

  @override
  String get postUpdate => 'Написать новость';

  @override
  String get receivePayment => 'Принять платёж';

  @override
  String get expenseScan => 'Расход · фото чека';

  @override
  String get hiddenFromClient => 'скрыт от клиента';

  @override
  String get hasReceipt => 'есть чек';

  @override
  String get addLine => 'Строка';

  @override
  String saveAsVersion(Object n) {
    return 'Сохранить как v$n';
  }

  @override
  String get estimateVersionHint => 'При изменении смета сохраняется новой версией и видна клиенту.';

  @override
  String get unsavedChanges => 'Есть несохранённые изменения';

  @override
  String get lineName => 'Название';

  @override
  String get unit => 'Ед.';

  @override
  String get quantity => 'Количество';

  @override
  String get price => 'Цена';

  @override
  String get amountSum => 'Сумма, сум';

  @override
  String get addPaymentRow => 'Добавить платёж в график';

  @override
  String get scheduledPayment => 'Платёж по графику';

  @override
  String get paymentTitle => 'Название (например, 5-й платёж)';

  @override
  String get date => 'Дата';

  @override
  String get dueDate => 'Срок оплаты';

  @override
  String get paymentMethod => 'Способ оплаты';

  @override
  String get note => 'Комментарий';

  @override
  String get attachReceipt => 'Прикрепить квитанцию';

  @override
  String get savePayment => 'Сохранить платёж';

  @override
  String get afterSavePaid => 'После сохранения оплачено';

  @override
  String get remains => 'Останется';

  @override
  String get newExpense => 'Новый расход';

  @override
  String get editExpense => 'Изменить расход';

  @override
  String get takeReceiptPhoto => 'Сфотографируйте чек';

  @override
  String get takeReceiptPhotoHint => 'Фото прикрепится к расходу';

  @override
  String get receiptAttached => 'Чек прикреплён';

  @override
  String get calcFromQty => 'Считается из кол-ва × цены';

  @override
  String get estimateLine => 'Строка сметы';

  @override
  String get noLine => 'Без строки сметы';

  @override
  String get supplier => 'Поставщик';

  @override
  String get type => 'Тип';

  @override
  String get showToClient => 'Показывать клиенту';

  @override
  String get showToClientHint => 'Будет виден в истории расходов с чеком';

  @override
  String get saveExpense => 'Сохранить расход';

  @override
  String get uploadFile => 'Загрузить файл';

  @override
  String get fromCamera => 'Снять камерой';

  @override
  String get fromCameraHint => 'Объект или чертёж на бумаге';

  @override
  String get fromGallery => 'Из галереи';

  @override
  String get fromGalleryHint => 'Рендеры и фото';

  @override
  String get fromFiles => 'Из файлов';

  @override
  String get fromFilesHint => 'PDF, DWG, XLSX';

  @override
  String get newVersionOf => 'Новая версия существующего файла';

  @override
  String get newVersionHint => 'Старые версии остаются в истории';

  @override
  String get newVersion => 'Новая версия';

  @override
  String get hide => 'Скрыть';

  @override
  String get unhide => 'Показать клиенту';

  @override
  String get hidden => 'Скрыт';

  @override
  String get title => 'Название';

  @override
  String get category => 'Категория';

  @override
  String get changeNote => 'Что изменилось';

  @override
  String get changeNoteHint => 'Клиент увидит этот комментарий в истории версий';

  @override
  String get notifyNewVersion => 'Сообщить клиенту';

  @override
  String get hideFromClient => 'Скрыть от клиента';

  @override
  String uploadAsVersion(Object n) {
    return 'Загрузить как v$n';
  }

  @override
  String get upload => 'Загрузить';

  @override
  String get chooseFile => 'Выберите файл';

  @override
  String get filesHint => 'Удерживайте строку: новая версия или скрыть.';

  @override
  String uploading(Object pct) {
    return 'Загрузка… $pct%';
  }

  @override
  String get ezvizConnected => 'EZVIZ подключён';

  @override
  String get ezvizNotConnected => 'EZVIZ не подключён — введите ключи';

  @override
  String get ezvizKeys => 'Ключи EZVIZ';

  @override
  String get ezvizKeysHint => 'Только для менеджеров';

  @override
  String get ezvizKeysText => 'AppKey и AppSecret из EZVIZ Open Platform. Сервер проверит их и сохранит зашифрованными.';

  @override
  String get region => 'Регион';

  @override
  String get regionAuto => 'Автоматически';

  @override
  String get disconnect => 'Отключить';

  @override
  String get addCamera => 'Добавить камеру';

  @override
  String get addCameraHint => 'Камера должна быть подключена к Wi-Fi через приложение EZVIZ. Серийный номер и 6-буквенный код — на наклейке снизу.';

  @override
  String get serial => 'Серийный номер';

  @override
  String get verifyCode => 'Код верификации';

  @override
  String get cameraName => 'Название';

  @override
  String get cameraNameHint => 'Название, которое видит клиент';

  @override
  String get checkAndAdd => 'Проверить и добавить';

  @override
  String get unassigned => 'Не привязаны';

  @override
  String get assign => 'Привязать';

  @override
  String filterOffline(Object n) {
    return 'Офлайн · $n';
  }

  @override
  String filterUnassigned(Object n) {
    return 'Не привязаны · $n';
  }

  @override
  String get noProject => 'Без проекта';

  @override
  String get unlink => 'Отвязать от проекта';

  @override
  String get removeCamera => 'Удалить камеру';

  @override
  String get rename => 'Переименовать';

  @override
  String tabClientsN(Object n) {
    return 'Клиенты · $n';
  }

  @override
  String tabManagersN(Object n) {
    return 'Менеджеры · $n';
  }

  @override
  String get searchPeople => 'Имя или телефон';

  @override
  String get peopleHint => 'Логин и временный пароль вы передаёте клиенту сами.';

  @override
  String get addUser => 'Добавить пользователя';

  @override
  String get editUser => 'Пользователь';

  @override
  String get role => 'Роль';

  @override
  String get roleClientHint => 'Видит только свои проекты';

  @override
  String get roleManagerHint => 'Управляет всем';

  @override
  String get fullName => 'Полное имя';

  @override
  String get phone => 'Телефон';

  @override
  String get tempPassword => 'Временный пароль';

  @override
  String get generate => 'Создать';

  @override
  String get tempPasswordHint => 'Минимум 8 символов. При первом входе попросим сменить.';

  @override
  String get projects => 'Проекты';

  @override
  String get you => 'Вы';

  @override
  String get allProjects => 'Все проекты';

  @override
  String get deactivated => 'Отключён';

  @override
  String get deactivate => 'Отключить аккаунт';

  @override
  String get activate => 'Включить аккаунт';

  @override
  String get resetPassword => 'Сбросить пароль';

  @override
  String get call => 'Позвонить';

  @override
  String lastLogin(Object date) {
    return 'Последний вход $date';
  }

  @override
  String get neverSignedIn => 'Ещё не входил';

  @override
  String passwordReset(Object password) {
    return 'Новый временный пароль: $password';
  }

  @override
  String get language => 'Язык';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get currentPassword => 'Текущий пароль';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get repeatPassword => 'Повторите пароль';

  @override
  String get passwordsDontMatch => 'Пароли не совпадают';

  @override
  String get passwordTooShort => 'Минимум 8 символов';

  @override
  String get mustChangeTitle => 'Установите новый пароль';

  @override
  String get mustChangeText => 'Вы вошли с временным паролем. Чтобы продолжить, задайте свой пароль.';

  @override
  String get passwordChanged => 'Пароль изменён';

  @override
  String get help => 'Помощь';

  @override
  String get helpHint => 'Напишите в Telegram';

  @override
  String get logout => 'Выйти';

  @override
  String appVersion(Object v) {
    return 'INDO $v';
  }

  @override
  String get account => 'Аккаунт';

  @override
  String get appSection => 'Приложение';

  @override
  String loginLabel(Object role, Object login) {
    return '$role · логин: $login';
  }

  @override
  String get projectName => 'Название проекта';

  @override
  String get objectType => 'Тип объекта';

  @override
  String get address => 'Адрес';

  @override
  String get area => 'Площадь, м²';

  @override
  String get status => 'Статус';

  @override
  String get startsOn => 'Дата начала';

  @override
  String get handoverDate => 'Дата сдачи';

  @override
  String get access => 'Доступ';

  @override
  String get accessHint => 'Клиенты видят только свои проекты: файлы, финансы, этапы, камеры.';

  @override
  String get deleteProject => 'Удалить проект';

  @override
  String get deleteProjectHint => 'Все файлы, финансы и этапы будут удалены безвозвратно.';

  @override
  String get createProject => 'Создать проект';

  @override
  String get selectProject => 'Выберите проект';

  @override
  String get responsibleManager => 'Ответственный менеджер';

  @override
  String get notSet => 'Не задано';

  @override
  String get select => 'Выбрать';

  @override
  String m2(Object n) {
    return '$n м²';
  }

  @override
  String get versionsLabel => 'Версии';

  @override
  String get estimateVersionsTitle => 'Версии сметы';

  @override
  String get noEstimate => 'Смета ещё не заполнена';

  @override
  String stagePlanSpent(Object spent, Object plan) {
    return '$spent / $plan сум';
  }

  @override
  String get downloadReceipt => 'Открыть чек';

  @override
  String get markPaid => 'Отметить оплату';

  @override
  String get editPayment => 'Изменить платёж';

  @override
  String get required => 'Обязательное поле';

  @override
  String get invalidNumber => 'Введите число';

  @override
  String get sending => 'Отправка…';

  @override
  String get photos => 'Фото';

  @override
  String get cameraLabel => 'Камера';

  @override
  String get done => 'Готово';

  @override
  String get copy => 'Копировать';

  @override
  String get ezvizSaveKeys => 'Проверить и сохранить';

  @override
  String ezvizSource(Object source) {
    return 'Источник: $source';
  }

  @override
  String get liveView => 'Смотреть';

  @override
  String get pickProjectFirst => 'Сначала выберите проект';

  @override
  String get quickAddTitle => 'Быстро добавить';
}
