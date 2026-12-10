// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'INDO';

  @override
  String get login => 'Login';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get welcomeTitle => 'Welcome to INDO';

  @override
  String get welcomeText => 'Follow your home’s construction from your phone: files, payments, stages and a live camera.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordHint => 'Your manager resets passwords. Message or call them.';

  @override
  String get loginHint => 'Your manager gives you the login and password.';

  @override
  String get showPassword => 'Show password';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelShort => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Try again';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get all => 'All';

  @override
  String get search => 'Search';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get networkError => 'Cannot reach the server. Check your connection.';

  @override
  String get nothingYet => 'Nothing here yet';

  @override
  String confirmDelete(Object name) {
    return 'Delete “$name”?';
  }

  @override
  String get cannotUndo => 'This cannot be undone.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabFiles => 'Files';

  @override
  String get tabFinance => 'Finance';

  @override
  String get tabStages => 'Stages';

  @override
  String get tabCamera => 'Camera';

  @override
  String get tabProjects => 'Projects';

  @override
  String get tabCameras => 'Cameras';

  @override
  String get tabPeople => 'People';

  @override
  String get tabProfile => 'Profile';

  @override
  String goodMorning(Object name) {
    return 'Good morning, $name';
  }

  @override
  String goodDay(Object name) {
    return 'Good afternoon, $name';
  }

  @override
  String goodEvening(Object name) {
    return 'Good evening, $name';
  }

  @override
  String get project => 'Project';

  @override
  String get yourProjects => 'Your projects';

  @override
  String get newProjectByManager => 'New projects are added by your manager';

  @override
  String get constructionProgress => 'Construction progress';

  @override
  String stageOf(Object n, Object total) {
    return 'Stage $n of $total';
  }

  @override
  String handoverOn(Object date) {
    return 'handover $date';
  }

  @override
  String get nextPayment => 'Next payment';

  @override
  String inDays(Object n) {
    return 'in $n days';
  }

  @override
  String get today => 'Today';

  @override
  String overdueDays(Object n) {
    return '$n days overdue';
  }

  @override
  String get paidLower => 'paid';

  @override
  String estimateShort(Object amount) {
    return 'estimate $amount';
  }

  @override
  String get liveCamera => 'Live camera';

  @override
  String get live => 'LIVE';

  @override
  String get latestNews => 'Latest update';

  @override
  String get newFiles => 'New files';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleClient => 'Client';

  @override
  String get noProjects => 'No project has been assigned to you yet.';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark read';

  @override
  String get thisWeek => 'This week';

  @override
  String get earlier => 'Earlier';

  @override
  String get noNotifications => 'No notifications';

  @override
  String filesCount(Object n) {
    return '$n files';
  }

  @override
  String get catRender => 'Renders';

  @override
  String get catPlan => 'Plans';

  @override
  String get catSize => 'Dimensions';

  @override
  String get catDoc => 'Documents';

  @override
  String get catRenderOne => 'Render';

  @override
  String get catPlanOne => 'Plan';

  @override
  String get catSizeOne => 'Dimensions';

  @override
  String get catDocOne => 'Document';

  @override
  String get newBadge => 'New';

  @override
  String get download => 'Download';

  @override
  String versionHistory(Object n) {
    return 'Version history · $n';
  }

  @override
  String get current => 'Current';

  @override
  String get oldVersion => 'Old version';

  @override
  String get currentSuffix => 'current';

  @override
  String get pinchToZoom => 'Pinch to zoom';

  @override
  String get noPreview => 'This file can’t be previewed — download it.';

  @override
  String get paidLabel => 'Paid';

  @override
  String estimateOfPct(Object amount, Object pct) {
    return 'Estimate $amount · $pct%';
  }

  @override
  String get toPay => 'To pay';

  @override
  String get spent => 'Spent';

  @override
  String get cashBalance => 'Cash balance';

  @override
  String get cashBalanceHint => 'paid − spent';

  @override
  String get tabPayments => 'Payments';

  @override
  String get tabExpenses => 'Expenses';

  @override
  String get tabEstimate => 'Estimate';

  @override
  String get planned => 'Planned';

  @override
  String paidCount(Object n) {
    return 'Paid · $n';
  }

  @override
  String daysLeft(Object n) {
    return '$n days left';
  }

  @override
  String get methodBank => 'Bank transfer';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodCard => 'Card';

  @override
  String get estimateStage => 'Estimate stage';

  @override
  String get qtyTimesPrice => 'Qty × price';

  @override
  String get receiptPhoto => 'Receipt photo';

  @override
  String get tapToOpen => 'Tap to open';

  @override
  String get typeMaterial => 'Material';

  @override
  String get typeLabor => 'Labor';

  @override
  String get typeEquipment => 'Equipment';

  @override
  String get typeTransport => 'Transport';

  @override
  String get typeOther => 'Other';

  @override
  String get noExpenses => 'No expenses yet';

  @override
  String get noPayments => 'The payment schedule is empty';

  @override
  String estimateVersion(Object n) {
    return 'Estimate (v$n)';
  }

  @override
  String leftAmount(Object amount) {
    return 'left $amount';
  }

  @override
  String spentAmount(Object amount) {
    return 'spent $amount';
  }

  @override
  String get currency => 'UZS';

  @override
  String get unitMln => 'M';

  @override
  String get unitMlrd => 'B';

  @override
  String records(Object n) {
    return '$n records';
  }

  @override
  String get loadMore => 'Load more';

  @override
  String get overallReadiness => 'overall\nprogress';

  @override
  String get onSchedule => 'On schedule';

  @override
  String get behindSchedule => 'Behind schedule';

  @override
  String startedOn(Object date) {
    return 'Started $date';
  }

  @override
  String handoverDateLabel(Object date) {
    return 'Handover $date';
  }

  @override
  String get statusDone => 'Done';

  @override
  String statusInProgress(Object p) {
    return 'In progress · $p%';
  }

  @override
  String get statusWaiting => 'Not started';

  @override
  String get news => 'Updates';

  @override
  String authorManager(Object name) {
    return '$name, manager';
  }

  @override
  String get noNews => 'No updates yet';

  @override
  String camerasOnSite(Object n) {
    return 'Cameras on site · $n';
  }

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String offlineTitle(Object name) {
    return '$name is offline';
  }

  @override
  String offlineHint(Object date) {
    return 'Last seen $date. Your manager knows.';
  }

  @override
  String get takePhoto => 'Snapshot';

  @override
  String get quality => 'Quality';

  @override
  String get fullscreen => 'Full screen';

  @override
  String get dailyPhotos => 'Daily photos';

  @override
  String get dailyPhotosHint => 'A picture is taken every day at 12:00 and kept for 30 days.';

  @override
  String get nextCamera => 'Next camera';

  @override
  String get noCameras => 'No cameras connected yet';

  @override
  String get webSnapshotMode => 'In the browser you get a new picture every 15 seconds. Live video is in the mobile app.';

  @override
  String get connecting => 'Connecting…';

  @override
  String get videoFailed => 'Could not open the video';

  @override
  String get snapshotSaved => 'Snapshot taken';

  @override
  String get pendingPayments => 'Expected payments';

  @override
  String thisMonthCount(Object n) {
    return '$n this month';
  }

  @override
  String get totalEstimate => 'Total estimates';

  @override
  String projectsCount(Object n) {
    return '$n projects';
  }

  @override
  String get onlineLower => 'online';

  @override
  String get searchProjects => 'Project or client';

  @override
  String filterActive(Object n) {
    return 'Active · $n';
  }

  @override
  String filterAll(Object n) {
    return 'All · $n';
  }

  @override
  String filterDone(Object n) {
    return 'Completed · $n';
  }

  @override
  String get statusDesign => 'Design';

  @override
  String get statusConstruction => 'Under construction';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get typeHouse => 'House';

  @override
  String get typeApartment => 'Apartment';

  @override
  String get typeOffice => 'Office';

  @override
  String paidPct(Object pct) {
    return 'Paid $pct%';
  }

  @override
  String get progress => 'Progress';

  @override
  String get quickExpense => 'Expense';

  @override
  String get quickPayment => 'Payment';

  @override
  String get quickNews => 'Update';

  @override
  String get quickFile => 'File';

  @override
  String get quickExpenseHint => 'with a receipt photo';

  @override
  String get quickPaymentHint => 'received from the client';

  @override
  String get quickNewsHint => 'photos and progress';

  @override
  String get quickFileHint => 'or a new version';

  @override
  String get connectCamera => 'Connect a camera';

  @override
  String get connectCameraHint => 'Serial number and code';

  @override
  String get newProject => 'New project';

  @override
  String get newProjectHint => 'Client and estimate can be added later';

  @override
  String get stagesAndProgress => 'Stages and progress';

  @override
  String get financeAndEstimate => 'Finance and estimate';

  @override
  String filesSummary(Object n, Object h) {
    return '$n · $h hidden from the client';
  }

  @override
  String camerasSummary(Object n, Object o) {
    return '$n · $o offline';
  }

  @override
  String get clients => 'Clients';

  @override
  String get projectSettings => 'Project settings';

  @override
  String get projectSettingsHint => 'Name, address, dates, clients';

  @override
  String get stageUpdateHint => 'Tap a stage to update its progress and write to the client.';

  @override
  String get overallProgressHint => 'overall progress · average of stages';

  @override
  String get stage => 'Stage';

  @override
  String get messageToClient => 'Message to the client';

  @override
  String get photo => 'Photo';

  @override
  String get notifyClient => 'Notify the client';

  @override
  String get notifyClientHint => 'The client gets a notification in the app';

  @override
  String get addStage => 'Add stage';

  @override
  String get editStage => 'Edit stage';

  @override
  String get stageName => 'Stage name';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get description => 'Description';

  @override
  String get postUpdate => 'Post an update';

  @override
  String get receivePayment => 'Receive payment';

  @override
  String get expenseScan => 'Expense · receipt photo';

  @override
  String get hiddenFromClient => 'hidden from the client';

  @override
  String get hasReceipt => 'receipt';

  @override
  String get addLine => 'Line';

  @override
  String saveAsVersion(Object n) {
    return 'Save as v$n';
  }

  @override
  String get estimateVersionHint => 'Each change is saved as a new version the client can see.';

  @override
  String get unsavedChanges => 'Unsaved changes';

  @override
  String get lineName => 'Name';

  @override
  String get unit => 'Unit';

  @override
  String get quantity => 'Quantity';

  @override
  String get price => 'Price';

  @override
  String get amountSum => 'Amount, UZS';

  @override
  String get addPaymentRow => 'Add a scheduled payment';

  @override
  String get scheduledPayment => 'Scheduled payment';

  @override
  String get paymentTitle => 'Title (e.g. 5th payment)';

  @override
  String get date => 'Date';

  @override
  String get dueDate => 'Due date';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get note => 'Note';

  @override
  String get attachReceipt => 'Attach a receipt';

  @override
  String get savePayment => 'Save payment';

  @override
  String get afterSavePaid => 'Paid after saving';

  @override
  String get remains => 'Remaining';

  @override
  String get newExpense => 'New expense';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get takeReceiptPhoto => 'Photograph the receipt';

  @override
  String get takeReceiptPhotoHint => 'The photo is attached to the expense';

  @override
  String get receiptAttached => 'Receipt attached';

  @override
  String get calcFromQty => 'Calculated from qty × price';

  @override
  String get estimateLine => 'Estimate line';

  @override
  String get noLine => 'No estimate line';

  @override
  String get supplier => 'Supplier';

  @override
  String get type => 'Type';

  @override
  String get showToClient => 'Show to the client';

  @override
  String get showToClientHint => 'Appears in the spending history with the receipt';

  @override
  String get saveExpense => 'Save expense';

  @override
  String get uploadFile => 'Upload a file';

  @override
  String get fromCamera => 'Take a photo';

  @override
  String get fromCameraHint => 'The site or a paper drawing';

  @override
  String get fromGallery => 'From the gallery';

  @override
  String get fromGalleryHint => 'Renders and photos';

  @override
  String get fromFiles => 'From files';

  @override
  String get fromFilesHint => 'PDF, DWG, XLSX';

  @override
  String get newVersionOf => 'New version of an existing file';

  @override
  String get newVersionHint => 'Older versions stay in the history';

  @override
  String get newVersion => 'New version';

  @override
  String get hide => 'Hide';

  @override
  String get unhide => 'Show to client';

  @override
  String get hidden => 'Hidden';

  @override
  String get title => 'Title';

  @override
  String get category => 'Category';

  @override
  String get changeNote => 'What changed';

  @override
  String get changeNoteHint => 'The client sees this note in the version history';

  @override
  String get notifyNewVersion => 'Notify the client';

  @override
  String get hideFromClient => 'Hide from the client';

  @override
  String uploadAsVersion(Object n) {
    return 'Upload as v$n';
  }

  @override
  String get upload => 'Upload';

  @override
  String get chooseFile => 'Choose a file';

  @override
  String get filesHint => 'Long-press a row: new version or hide.';

  @override
  String uploading(Object pct) {
    return 'Uploading… $pct%';
  }

  @override
  String get ezvizConnected => 'EZVIZ connected';

  @override
  String get ezvizNotConnected => 'EZVIZ not connected — enter the keys';

  @override
  String get ezvizKeys => 'EZVIZ keys';

  @override
  String get ezvizKeysHint => 'Managers only';

  @override
  String get ezvizKeysText => 'The AppKey and AppSecret from the EZVIZ Open Platform. The server checks them and stores them encrypted.';

  @override
  String get region => 'Region';

  @override
  String get regionAuto => 'Automatic';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get addCamera => 'Add a camera';

  @override
  String get addCameraHint => 'The camera must be on Wi-Fi through the EZVIZ app. The serial number and 6-letter code are on the label underneath.';

  @override
  String get serial => 'Serial number';

  @override
  String get verifyCode => 'Verification code';

  @override
  String get cameraName => 'Name';

  @override
  String get cameraNameHint => 'The name the client sees';

  @override
  String get checkAndAdd => 'Check and add';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get assign => 'Assign';

  @override
  String filterOffline(Object n) {
    return 'Offline · $n';
  }

  @override
  String filterUnassigned(Object n) {
    return 'Unassigned · $n';
  }

  @override
  String get noProject => 'No project';

  @override
  String get unlink => 'Unlink from project';

  @override
  String get removeCamera => 'Remove camera';

  @override
  String get rename => 'Rename';

  @override
  String tabClientsN(Object n) {
    return 'Clients · $n';
  }

  @override
  String tabManagersN(Object n) {
    return 'Managers · $n';
  }

  @override
  String get searchPeople => 'Name or phone';

  @override
  String get peopleHint => 'You hand the login and temporary password to the client yourself.';

  @override
  String get addUser => 'Add a user';

  @override
  String get editUser => 'User';

  @override
  String get role => 'Role';

  @override
  String get roleClientHint => 'Sees only their projects';

  @override
  String get roleManagerHint => 'Manages everything';

  @override
  String get fullName => 'Full name';

  @override
  String get phone => 'Phone';

  @override
  String get tempPassword => 'Temporary password';

  @override
  String get generate => 'Generate';

  @override
  String get tempPasswordHint => 'At least 8 characters. They must change it at first sign-in.';

  @override
  String get projects => 'Projects';

  @override
  String get you => 'You';

  @override
  String get allProjects => 'All projects';

  @override
  String get deactivated => 'Disabled';

  @override
  String get deactivate => 'Disable account';

  @override
  String get activate => 'Enable account';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get call => 'Call';

  @override
  String lastLogin(Object date) {
    return 'Last sign-in $date';
  }

  @override
  String get neverSignedIn => 'Never signed in';

  @override
  String passwordReset(Object password) {
    return 'New temporary password: $password';
  }

  @override
  String get language => 'Language';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get repeatPassword => 'Repeat the password';

  @override
  String get passwordsDontMatch => 'Passwords don’t match';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get mustChangeTitle => 'Set a new password';

  @override
  String get mustChangeText => 'You signed in with a temporary password. Set your own to continue.';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get help => 'Help';

  @override
  String get helpHint => 'Message us on Telegram';

  @override
  String get logout => 'Sign out';

  @override
  String appVersion(Object v) {
    return 'INDO $v';
  }

  @override
  String get account => 'Account';

  @override
  String get appSection => 'App';

  @override
  String loginLabel(Object role, Object login) {
    return '$role · login: $login';
  }

  @override
  String get projectName => 'Project name';

  @override
  String get objectType => 'Property type';

  @override
  String get address => 'Address';

  @override
  String get area => 'Area, m²';

  @override
  String get status => 'Status';

  @override
  String get startsOn => 'Start date';

  @override
  String get handoverDate => 'Handover date';

  @override
  String get access => 'Access';

  @override
  String get accessHint => 'Clients only see their own projects: files, finance, stages, cameras.';

  @override
  String get deleteProject => 'Delete project';

  @override
  String get deleteProjectHint => 'All files, finance and stages are deleted for good. This cannot be undone.';

  @override
  String get createProject => 'Create project';

  @override
  String get selectProject => 'Choose a project';

  @override
  String get responsibleManager => 'Responsible manager';

  @override
  String get notSet => 'Not set';

  @override
  String get select => 'Choose';

  @override
  String m2(Object n) {
    return '$n m²';
  }

  @override
  String get versionsLabel => 'Versions';

  @override
  String get estimateVersionsTitle => 'Estimate versions';

  @override
  String get noEstimate => 'No estimate yet';

  @override
  String stagePlanSpent(Object spent, Object plan) {
    return '$spent / $plan UZS';
  }

  @override
  String get downloadReceipt => 'Open receipt';

  @override
  String get markPaid => 'Record payment';

  @override
  String get editPayment => 'Edit payment';

  @override
  String get required => 'Required';

  @override
  String get invalidNumber => 'Enter a number';

  @override
  String get sending => 'Sending…';

  @override
  String get photos => 'Photos';

  @override
  String get cameraLabel => 'Camera';

  @override
  String get done => 'Done';

  @override
  String get copy => 'Copy';

  @override
  String get ezvizSaveKeys => 'Check and save';

  @override
  String ezvizSource(Object source) {
    return 'Source: $source';
  }

  @override
  String get liveView => 'Watch live';

  @override
  String get pickProjectFirst => 'Choose a project first';

  @override
  String get quickAddTitle => 'Quick add';
}
