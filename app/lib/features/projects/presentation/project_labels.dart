import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/ui/widgets/app_badge.dart';
import '../domain/project.dart';
import '../domain/project_file.dart';

extension ProjectStatusLabel on ProjectStatus {
  String label(AppLocalizations l10n) => switch (this) {
    ProjectStatus.design => l10n.statusDesign,
    ProjectStatus.approval => l10n.statusApproval,
    ProjectStatus.construction => l10n.statusConstruction,
    ProjectStatus.finishing => l10n.statusFinishing,
    ProjectStatus.ready => l10n.statusReady,
  };

  AppBadgeVariant get badge => switch (this) {
    ProjectStatus.ready => AppBadgeVariant.primary,
    ProjectStatus.construction ||
    ProjectStatus.finishing => AppBadgeVariant.warning,
    _ => AppBadgeVariant.neutral,
  };
}

extension FileCategoryLabel on FileCategory {
  String label(AppLocalizations l10n) => switch (this) {
    FileCategory.render => l10n.categoryRender,
    FileCategory.structure => l10n.categoryStructure,
    FileCategory.schema => l10n.categorySchema,
    FileCategory.other => l10n.categoryOther,
  };

  IconData get icon => switch (this) {
    FileCategory.render => LucideIcons.image,
    FileCategory.structure => LucideIcons.building2,
    FileCategory.schema => LucideIcons.cable,
    FileCategory.other => LucideIcons.folder,
  };
}

/// Icon for a file by its extension.
IconData fileIconFor(String extension) => switch (extension.toLowerCase()) {
  'jpg' ||
  'jpeg' ||
  'png' ||
  'webp' ||
  'gif' ||
  'heic' ||
  'tif' ||
  'tiff' => LucideIcons.fileImage,
  'pdf' || 'doc' || 'docx' || 'txt' => LucideIcons.fileText,
  'xls' || 'xlsx' || 'csv' => LucideIcons.fileSpreadsheet,
  'zip' || 'rar' || '7z' => LucideIcons.fileArchive,
  'mp4' || 'mov' => LucideIcons.fileVideo,
  'dwg' || 'dxf' || 'dwf' => LucideIcons.draftingCompass,
  'skp' ||
  'rvt' ||
  'rfa' ||
  'ifc' ||
  'pln' ||
  '3ds' ||
  'max' ||
  'obj' ||
  'fbx' => LucideIcons.box,
  _ => LucideIcons.file,
};

String formatBytes(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final digits = unit == 0 || value >= 100 ? 0 : 1;
  return '${value.toStringAsFixed(digits)} ${units[unit]}';
}

String formatDate(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.yMMMd(locale).format(date.toLocal());
}

String formatDateTime(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.yMMMd(locale).add_Hm().format(date.toLocal());
}
