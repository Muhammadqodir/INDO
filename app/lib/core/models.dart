import 'json.dart';

export 'json.dart';

enum Role { manager, client }

class User {
  User(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get name => json['name'] ?? '';
  String get login => json['login'] ?? '';
  String? get phone => json['phone'];
  Role get role => json['role'] == 'manager' ? Role.manager : Role.client;
  bool get isManager => role == Role.manager;
  bool get isActive => json['is_active'] ?? true;
  bool get mustChangePassword => json['must_change_password'] ?? false;
  DateTime? get lastLoginAt => asDate(json['last_login_at']);
  List<({int id, String name})> get projects => asList(json['projects']).map((p) => (id: asInt(p['id']), name: '${p['name']}')).toList();
  String get initials => initialsOf(name);
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  return (parts.first[0] + (parts.length > 1 ? parts[1][0] : '')).toUpperCase();
}

class Person {
  Person(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get name => json['name'] ?? '';
  String? get login => json['login'];
  String? get phone => json['phone'];
}

class StageRef {
  StageRef(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get name => json['name'] ?? '';
  int get progress => asInt(json['progress']);
  int get number => asInt(json['number']);
}

/// Project as listed (and the base of the detail).
class Project {
  Project(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get name => json['name'] ?? '';
  String get type => json['type'] ?? 'house';
  String get status => json['status'] ?? 'design';
  String? get address => json['address'];
  double? get area => asDouble(json['area']);
  String? get description => json['description'];
  DateTime? get startsOn => asDate(json['starts_on']);
  DateTime? get handoverOn => asDate(json['handover_on']);
  Person? get manager => json['manager'] == null ? null : Person(asMap(json['manager']));
  List<Person> get clients => asList(json['clients']).map(Person.new).toList();
  int get progress => asInt(json['progress']);
  int get stagesCount => asInt(json['stages_count']);
  int get stagesDone => asInt(json['stages_done']);
  StageRef? get currentStage => json['current_stage'] == null ? null : StageRef(asMap(json['current_stage']));
  int get estimateTotal => asInt(json['estimate_total']);
  int get paid => asInt(json['paid']);
  int get paidPercent => asInt(json['paid_percent']);
}

class Finance {
  Finance(this.json);
  final Json json;
  int get estimateTotal => asInt(json['estimate_total']);
  int get estimateVersion => asInt(json['estimate_version']);
  int get paid => asInt(json['paid']);
  int get due => asInt(json['due']);
  int get spent => asInt(json['spent']);
  int? get cashBalance => asIntOrNull(json['cash_balance']);
  int get paidPercent => asInt(json['paid_percent']);
  int get paidCount => asInt(json['paid_count']);
  Payment? get nextPayment => json['next_payment'] == null ? null : Payment(asMap(json['next_payment']));
}

class ProjectCamera {
  ProjectCamera(this.json);
  final Json json;
  String get serial => json['serial'] ?? '';
  String get name => json['name'] ?? serial;
  int get channel => asInt(json['channel'] ?? 1);
  bool? get isOnline => json['is_online'];
  DateTime? get statusChangedAt => asDate(json['status_changed_at']);
  String? get latestSnapshotUrl => json['latest_snapshot_url'];
}

class ProjectDetail extends Project {
  ProjectDetail(super.json);
  Finance get finance => Finance(asMap(json['finance']));
  ProjectUpdate? get latestUpdate => json['latest_update'] == null ? null : ProjectUpdate(asMap(json['latest_update']));
  List<FileItem> get recentFiles => asList(json['recent_files']).map(FileItem.new).toList();
  List<ProjectCamera> get cameras => asList(json['cameras']).map(ProjectCamera.new).toList();
  int get filesCount => asInt(asMap(json['counts'])['files']);
  int get hiddenFiles => asInt(asMap(json['counts'])['hidden_files']);
  int get expensesCount => asInt(asMap(json['counts'])['expenses']);
}

class Stage {
  Stage(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get name => json['name'] ?? '';
  String? get description => json['description'];
  DateTime? get startsOn => asDate(json['starts_on']);
  DateTime? get endsOn => asDate(json['ends_on']);
  int get progress => asInt(json['progress']);
}

class ProjectUpdate {
  ProjectUpdate(this.json);
  final Json json;
  int get id => asInt(json['id']);
  int? get stageId => asIntOrNull(json['stage_id']);
  String? get stageName => json['stage_name'];
  String? get body => json['body'];
  int? get progressFrom => asIntOrNull(json['progress_from']);
  int? get progressTo => asIntOrNull(json['progress_to']);
  Person? get author => json['author'] == null ? null : Person(asMap(json['author']));
  List<String> get photos => asList(json['photos']).map((p) => '${p['url']}').toList();
  DateTime? get createdAt => asDate(json['created_at']);
}

class FileVersion {
  FileVersion(this.json);
  final Json json;
  int get id => asInt(json['id']);
  int get number => asInt(json['number']);
  String get originalName => json['original_name'] ?? '';
  String? get mime => json['mime'];
  int get size => asInt(json['size']);
  String? get note => json['note'];
  bool get isImage => json['is_image'] ?? false;
  bool get isSvg => mime == 'image/svg+xml';
  String get url => json['url'] ?? '';
  String get downloadUrl => json['download_url'] ?? url;
  String? get uploadedBy => json['uploaded_by'];
  DateTime? get createdAt => asDate(json['created_at']);
  String get extension {
    final dot = originalName.lastIndexOf('.');
    return dot < 0 ? '' : originalName.substring(dot + 1).toUpperCase();
  }
}

class FileItem {
  FileItem(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get category => json['category'] ?? 'doc';
  String get title => json['title'] ?? '';
  bool get isHidden => json['is_hidden'] ?? false;
  FileVersion? get current => json['current'] == null ? null : FileVersion(asMap(json['current']));
  int get versionsCount => asInt(json['versions_count']);
  List<FileVersion> get versions => asList(json['versions']).map(FileVersion.new).toList();
  DateTime? get updatedAt => asDate(json['updated_at']);
}

class Payment {
  Payment(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get title => json['title'] ?? '';
  DateTime? get dueOn => asDate(json['due_on']);
  int get amount => asInt(json['amount']);
  bool get isPaid => json['status'] == 'paid';
  DateTime? get paidOn => asDate(json['paid_on']);
  int? get paidAmount => asIntOrNull(json['paid_amount']);
  String? get method => json['method'];
  String? get note => json['note'];
  String? get receiptUrl => json['receipt_url'];
  DateTime? get remindedAt => asDate(json['reminded_at']);
}

class Expense {
  Expense(this.json);
  final Json json;
  int get id => asInt(json['id']);
  int? get stageId => asIntOrNull(json['stage_id']);
  String? get stageName => json['stage_name'];
  int? get lineId => asIntOrNull(json['estimate_line_id']);
  String? get lineName => json['line_name'];
  String get title => json['title'] ?? '';
  String get type => json['type'] ?? 'other';
  double? get quantity => asDouble(json['quantity']);
  String? get unit => json['unit'];
  int? get unitPrice => asIntOrNull(json['unit_price']);
  int get amount => asInt(json['amount']);
  DateTime? get spentOn => asDate(json['spent_on']);
  String? get supplier => json['supplier'];
  String? get receiptUrl => json['receipt_url'];
  bool get visibleToClient => json['visible_to_client'] ?? true;
}

class EstimateLine {
  EstimateLine(this.json);
  final Json json;
  int? get id => asIntOrNull(json['id']);
  String get name => json['name'] ?? '';
  String get type => json['type'] ?? 'material';
  String? get unit => json['unit'];
  double get quantity => asDouble(json['quantity']) ?? 0;
  int get unitPrice => asInt(json['unit_price']);
  int get amount => asInt(json['amount']);
  int get spent => asInt(json['spent']);
}

class EstimateStage {
  EstimateStage(this.json);
  final Json json;
  int get id => asInt(json['id']);
  String get name => json['name'] ?? '';
  int get plan => asInt(json['plan']);
  int get spent => asInt(json['spent']);
  List<EstimateLine> get lines => asList(json['lines']).map(EstimateLine.new).toList();
}

class Estimate {
  Estimate(this.json);
  final Json json;
  int get version => asInt(json['version']);
  int get total => asInt(json['total']);
  int get spent => asInt(json['spent']);
  List<EstimateStage> get stages => asList(json['stages']).map(EstimateStage.new).toList();
}

class AppNotification {
  AppNotification(this.json);
  final Json json;
  String get id => json['id'] ?? '';
  String get kind => json['kind'] ?? '';
  int? get projectId => asIntOrNull(json['project_id']);
  String get title => json['title'] ?? '';
  String get body => json['body'] ?? '';
  String? get screen => asMap(json['link'])['screen'];
  int? get linkId => asIntOrNull(asMap(json['link'])['id']);
  bool get isRead => json['read_at'] != null;
  DateTime? get createdAt => asDate(json['created_at']);
}

class Dashboard {
  Dashboard(this.json);
  final Json json;
  int get projectsActive => asInt(json['projects_active']);
  int get projectsTotal => asInt(json['projects_total']);
  int get pendingPayments => asInt(json['pending_payments']);
  int get pendingThisMonth => asInt(json['pending_this_month']);
  int get estimateTotal => asInt(json['estimate_total']);
  int get camerasTotal => asInt(json['cameras_total']);
  int get camerasOnline => asInt(json['cameras_online']);
}

/// A camera from the EZVIZ account (manager view) with its INDO link.
class EzvizCamera {
  EzvizCamera(this.json);
  final Json json;
  String get serial => '${json['deviceSerial'] ?? ''}'.toUpperCase();
  String get name => (json['indo_name'] as String?) ?? (json['deviceName'] as String?) ?? serial;
  bool get isOnline => asInt(json['status']) == 1;
  String? get model => json['model'] ?? json['deviceType'];
  int? get projectId => asIntOrNull(json['project_id']);
  String? get projectName => json['project_name'];
}
