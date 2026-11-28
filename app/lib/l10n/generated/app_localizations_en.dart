// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'INDO';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle =>
      'Enter the login and password you got from the administrator.';

  @override
  String get loginLabel => 'Login';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get networkError => 'Can\'t reach the server. Check your connection.';

  @override
  String get unknownError => 'Something went wrong. Please try again.';

  @override
  String get forbiddenError => 'You don\'t have access to this.';

  @override
  String get retry => 'Try again';

  @override
  String get tabProjects => 'Projects';

  @override
  String get tabPeople => 'People';

  @override
  String get tabMore => 'More';

  @override
  String get projectsTitle => 'Projects';

  @override
  String get projectsEmptySubtitle => 'No projects yet';

  @override
  String get projectsEmptyTitle => 'Add your first project';

  @override
  String get projectsEmptyBody =>
      'Add a name and address, then upload drawings and assign foremen.';

  @override
  String get newProject => 'New project';

  @override
  String get peopleTitle => 'People';

  @override
  String get searchHint => 'Name, login or phone';

  @override
  String get filterAll => 'All';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleForeman => 'Foreman';

  @override
  String get newUser => 'New user';

  @override
  String get editUser => 'Edit user';

  @override
  String get nameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get roleLabel => 'Role';

  @override
  String get passwordNewHint => 'At least 8 characters';

  @override
  String get passwordKeepHint => 'Leave empty to keep the current one';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get activeLabel => 'Can sign in';

  @override
  String get activeHint =>
      'Turn off to block access without deleting the account.';

  @override
  String get inactiveBadge => 'Disabled';

  @override
  String get youBadge => 'You';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteUser => 'Delete user';

  @override
  String get deleteUserTitle => 'Delete this user?';

  @override
  String get saved => 'Saved';

  @override
  String get userCreated => 'User created';

  @override
  String get noUsersFound => 'No one found';

  @override
  String get noUsersFoundBody => 'Try a different search or filter.';

  @override
  String get moreTitle => 'More';

  @override
  String get account => 'Account';

  @override
  String get language => 'Language';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out of INDO?';

  @override
  String get signOutBody =>
      'You will need your login and password to come back.';

  @override
  String get menu => 'Menu';

  @override
  String get close => 'Close';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users',
      one: '1 user',
      zero: 'No users',
    );
    return '$_temp0';
  }

  @override
  String deleteUserBody(String name) {
    return '$name will no longer be able to sign in. This can\'t be undone.';
  }

  @override
  String get userDeleted => 'User deleted';

  @override
  String get foremanProjectsEmptyTitle => 'No projects yet';

  @override
  String get foremanProjectsEmptyBody =>
      'When the administrator assigns you to a project, it will appear here.';

  @override
  String get noProjectsFound => 'Nothing found';

  @override
  String get noProjectsFoundBody => 'Try a different search or stage.';

  @override
  String get projectSearchHint => 'Name or address';

  @override
  String get statusDesign => 'Design';

  @override
  String get statusApproval => 'Permits';

  @override
  String get statusConstruction => 'Build';

  @override
  String get statusFinishing => 'Finish';

  @override
  String get statusReady => 'Ready';

  @override
  String get stageLabel => 'Stage';

  @override
  String get editProject => 'Edit project';

  @override
  String get projectNameLabel => 'Project name';

  @override
  String get projectNameHint => 'e.g. Yunusobod Residence';

  @override
  String get addressLabel => 'Address';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get optional => 'Optional';

  @override
  String get projectCreated => 'Project created';

  @override
  String get deleteProject => 'Delete project';

  @override
  String get deleteProjectTitle => 'Delete this project?';

  @override
  String get projectDeleted => 'Project deleted';

  @override
  String get moreActions => 'More actions';

  @override
  String get foremenTitle => 'Foremen';

  @override
  String get noForemenAssigned => 'No foremen assigned';

  @override
  String get manage => 'Manage';

  @override
  String get assignForemen => 'Assign foremen';

  @override
  String get assignForemenHint =>
      'Assigned foremen see this project and its files.';

  @override
  String get newForeman => 'New foreman';

  @override
  String get noForemenYet => 'No foremen yet';

  @override
  String get noForemenYetBody => 'Create a foreman account to assign it here.';

  @override
  String get foremenSaved => 'Foremen updated';

  @override
  String get filesTitle => 'Files';

  @override
  String get categoryRender => 'Renders';

  @override
  String get categoryStructure => 'Structural';

  @override
  String get categorySchema => 'Schemas';

  @override
  String get categoryOther => 'Other';

  @override
  String get categoryLabel => 'Type';

  @override
  String get noFilesTitle => 'No files yet';

  @override
  String get noFilesAdminBody =>
      'Upload renders, structural drawings and schemas.';

  @override
  String get noFilesForemanBody =>
      'The administrator hasn\'t uploaded files here yet.';

  @override
  String get uploadFile => 'Upload file';

  @override
  String get chooseFile => 'Choose a file';

  @override
  String get uploadFormatsHint =>
      'PDF, images, DWG, 3D models, office files — up to 200 MB';

  @override
  String get changeFile => 'Change';

  @override
  String get fileNameLabel => 'Name';

  @override
  String get noteLabel => 'What changed';

  @override
  String get noteHint => 'e.g. Facade colors updated';

  @override
  String get upload => 'Upload';

  @override
  String get fileUploaded => 'File uploaded';

  @override
  String get fileTooLarge => 'The file is larger than 200 MB.';

  @override
  String get uploadNewVersion => 'Upload new version';

  @override
  String get versionHistory => 'Version history';

  @override
  String get currentVersion => 'Current';

  @override
  String get open => 'Open';

  @override
  String get download => 'Download';

  @override
  String get cantOpenFile => 'Couldn\'t open the file.';

  @override
  String get editFile => 'Edit file';

  @override
  String get deleteFile => 'Delete file';

  @override
  String get deleteFileTitle => 'Delete this file?';

  @override
  String get fileDeleted => 'File deleted';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '1 project',
      zero: 'No projects',
    );
    return '$_temp0';
  }

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
      zero: 'No files',
    );
    return '$_temp0';
  }

  @override
  String versionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versions',
      one: '1 version',
    );
    return '$_temp0';
  }

  @override
  String saveSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save — $count foremen',
      one: 'Save — 1 foreman',
      zero: 'Save — no foremen',
    );
    return '$_temp0';
  }

  @override
  String uploading(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String versionShort(int version) {
    return 'v$version';
  }

  @override
  String versionUploaded(int version) {
    return 'Version $version uploaded';
  }

  @override
  String deleteProjectBody(String name) {
    return '$name and all its files will be deleted. This can\'t be undone.';
  }

  @override
  String deleteFileBody(String name) {
    return '$name and all its versions will be deleted. This can\'t be undone.';
  }
}
