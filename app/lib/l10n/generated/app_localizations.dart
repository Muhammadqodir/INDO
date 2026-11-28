import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'INDO'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the login and password you got from the administrator.'**
  String get loginSubtitle;

  /// No description provided for @loginLabel.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get networkError;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unknownError;

  /// No description provided for @forbiddenError.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get forbiddenError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @tabProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get tabProjects;

  /// No description provided for @tabPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get tabPeople;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @projectsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get projectsEmptySubtitle;

  /// No description provided for @projectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first project'**
  String get projectsEmptyTitle;

  /// No description provided for @projectsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a name and address, then upload drawings and assign foremen.'**
  String get projectsEmptyBody;

  /// No description provided for @newProject.
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get newProject;

  /// No description provided for @peopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, login or phone'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleForeman.
  ///
  /// In en, this message translates to:
  /// **'Foreman'**
  String get roleForeman;

  /// No description provided for @newUser.
  ///
  /// In en, this message translates to:
  /// **'New user'**
  String get newUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get editUser;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @passwordNewHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordNewHint;

  /// No description provided for @passwordKeepHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current one'**
  String get passwordKeepHint;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'Can sign in'**
  String get activeLabel;

  /// No description provided for @activeHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to block access without deleting the account.'**
  String get activeHint;

  /// No description provided for @inactiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get inactiveBadge;

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete user'**
  String get deleteUser;

  /// No description provided for @deleteUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this user?'**
  String get deleteUserTitle;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @userCreated.
  ///
  /// In en, this message translates to:
  /// **'User created'**
  String get userCreated;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No one found'**
  String get noUsersFound;

  /// No description provided for @noUsersFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or filter.'**
  String get noUsersFoundBody;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of INDO?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your login and password to come back.'**
  String get signOutBody;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No users} =1{1 user} other{{count} users}}'**
  String peopleCount(int count);

  /// No description provided for @deleteUserBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to sign in. This can\'t be undone.'**
  String deleteUserBody(String name);

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted'**
  String get userDeleted;

  /// No description provided for @foremanProjectsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get foremanProjectsEmptyTitle;

  /// No description provided for @foremanProjectsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When the administrator assigns you to a project, it will appear here.'**
  String get foremanProjectsEmptyBody;

  /// No description provided for @noProjectsFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get noProjectsFound;

  /// No description provided for @noProjectsFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or stage.'**
  String get noProjectsFoundBody;

  /// No description provided for @projectSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name or address'**
  String get projectSearchHint;

  /// No description provided for @statusDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get statusDesign;

  /// No description provided for @statusApproval.
  ///
  /// In en, this message translates to:
  /// **'Permits'**
  String get statusApproval;

  /// No description provided for @statusConstruction.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get statusConstruction;

  /// No description provided for @statusFinishing.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get statusFinishing;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @stageLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get stageLabel;

  /// No description provided for @editProject.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get editProject;

  /// No description provided for @projectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectNameLabel;

  /// No description provided for @projectNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Yunusobod Residence'**
  String get projectNameHint;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @projectCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created'**
  String get projectCreated;

  /// No description provided for @deleteProject.
  ///
  /// In en, this message translates to:
  /// **'Delete project'**
  String get deleteProject;

  /// No description provided for @deleteProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this project?'**
  String get deleteProjectTitle;

  /// No description provided for @projectDeleted.
  ///
  /// In en, this message translates to:
  /// **'Project deleted'**
  String get projectDeleted;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @foremenTitle.
  ///
  /// In en, this message translates to:
  /// **'Foremen'**
  String get foremenTitle;

  /// No description provided for @noForemenAssigned.
  ///
  /// In en, this message translates to:
  /// **'No foremen assigned'**
  String get noForemenAssigned;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @assignForemen.
  ///
  /// In en, this message translates to:
  /// **'Assign foremen'**
  String get assignForemen;

  /// No description provided for @assignForemenHint.
  ///
  /// In en, this message translates to:
  /// **'Assigned foremen see this project and its files.'**
  String get assignForemenHint;

  /// No description provided for @newForeman.
  ///
  /// In en, this message translates to:
  /// **'New foreman'**
  String get newForeman;

  /// No description provided for @noForemenYet.
  ///
  /// In en, this message translates to:
  /// **'No foremen yet'**
  String get noForemenYet;

  /// No description provided for @noForemenYetBody.
  ///
  /// In en, this message translates to:
  /// **'Create a foreman account to assign it here.'**
  String get noForemenYetBody;

  /// No description provided for @foremenSaved.
  ///
  /// In en, this message translates to:
  /// **'Foremen updated'**
  String get foremenSaved;

  /// No description provided for @filesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesTitle;

  /// No description provided for @categoryRender.
  ///
  /// In en, this message translates to:
  /// **'Renders'**
  String get categoryRender;

  /// No description provided for @categoryStructure.
  ///
  /// In en, this message translates to:
  /// **'Structural'**
  String get categoryStructure;

  /// No description provided for @categorySchema.
  ///
  /// In en, this message translates to:
  /// **'Schemas'**
  String get categorySchema;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get categoryLabel;

  /// No description provided for @noFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get noFilesTitle;

  /// No description provided for @noFilesAdminBody.
  ///
  /// In en, this message translates to:
  /// **'Upload renders, structural drawings and schemas.'**
  String get noFilesAdminBody;

  /// No description provided for @noFilesForemanBody.
  ///
  /// In en, this message translates to:
  /// **'The administrator hasn\'t uploaded files here yet.'**
  String get noFilesForemanBody;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get uploadFile;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get chooseFile;

  /// No description provided for @uploadFormatsHint.
  ///
  /// In en, this message translates to:
  /// **'PDF, images, DWG, 3D models, office files — up to 200 MB'**
  String get uploadFormatsHint;

  /// No description provided for @changeFile.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeFile;

  /// No description provided for @fileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fileNameLabel;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get noteLabel;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Facade colors updated'**
  String get noteHint;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @fileUploaded.
  ///
  /// In en, this message translates to:
  /// **'File uploaded'**
  String get fileUploaded;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 200 MB.'**
  String get fileTooLarge;

  /// No description provided for @uploadNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Upload new version'**
  String get uploadNewVersion;

  /// No description provided for @versionHistory.
  ///
  /// In en, this message translates to:
  /// **'Version history'**
  String get versionHistory;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentVersion;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @cantOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file.'**
  String get cantOpenFile;

  /// No description provided for @editFile.
  ///
  /// In en, this message translates to:
  /// **'Edit file'**
  String get editFile;

  /// No description provided for @deleteFile.
  ///
  /// In en, this message translates to:
  /// **'Delete file'**
  String get deleteFile;

  /// No description provided for @deleteFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this file?'**
  String get deleteFileTitle;

  /// No description provided for @fileDeleted.
  ///
  /// In en, this message translates to:
  /// **'File deleted'**
  String get fileDeleted;

  /// No description provided for @projectsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No projects} =1{1 project} other{{count} projects}}'**
  String projectsCount(int count);

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No files} =1{1 file} other{{count} files}}'**
  String filesCount(int count);

  /// No description provided for @versionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 version} other{{count} versions}}'**
  String versionsCount(int count);

  /// No description provided for @saveSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Save — no foremen} =1{Save — 1 foreman} other{Save — {count} foremen}}'**
  String saveSelected(int count);

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading… {percent}%'**
  String uploading(int percent);

  /// No description provided for @versionShort.
  ///
  /// In en, this message translates to:
  /// **'v{version}'**
  String versionShort(int version);

  /// No description provided for @versionUploaded.
  ///
  /// In en, this message translates to:
  /// **'Version {version} uploaded'**
  String versionUploaded(int version);

  /// No description provided for @deleteProjectBody.
  ///
  /// In en, this message translates to:
  /// **'{name} and all its files will be deleted. This can\'t be undone.'**
  String deleteProjectBody(String name);

  /// No description provided for @deleteFileBody.
  ///
  /// In en, this message translates to:
  /// **'{name} and all its versions will be deleted. This can\'t be undone.'**
  String deleteFileBody(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
