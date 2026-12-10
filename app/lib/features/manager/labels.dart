import 'package:flutter/widgets.dart';

import '../../core/format.dart';
import '../../ui/widgets.dart';

String projectTypeLabel(BuildContext c, String type) => switch (type) {
  'apartment' => c.l.typeApartment,
  'office' => c.l.typeOffice,
  _ => c.l.typeHouse,
};

String projectStatusLabel(BuildContext c, String status) => switch (status) {
  'construction' => c.l.statusConstruction,
  'paused' => c.l.statusPaused,
  'completed' => c.l.statusCompleted,
  _ => c.l.statusDesign,
};

Tone projectStatusTone(String status) => switch (status) {
  'construction' => Tone.blue,
  'paused' => Tone.orange,
  'completed' => Tone.green,
  _ => Tone.neutral,
};

String costTypeLabel(BuildContext c, String type) => switch (type) {
  'material' => c.l.typeMaterial,
  'labor' => c.l.typeLabor,
  'equipment' => c.l.typeEquipment,
  'transport' => c.l.typeTransport,
  _ => c.l.typeOther,
};

IconData costTypeIcon(String type) => switch (type) {
  'material' => LucideIcons.layers,
  'labor' => LucideIcons.user,
  'equipment' => LucideIcons.settings,
  'transport' => LucideIcons.truck,
  _ => LucideIcons.receipt,
};

String methodLabel(BuildContext c, String? m) => switch (m) {
  'bank' => c.l.methodBank,
  'cash' => c.l.methodCash,
  'card' => c.l.methodCard,
  _ => '—',
};

String categoryLabel(BuildContext c, String cat, {bool plural = true}) => switch (cat) {
  'render' => plural ? c.l.catRender : c.l.catRenderOne,
  'plan' => plural ? c.l.catPlan : c.l.catPlanOne,
  'size' => plural ? c.l.catSize : c.l.catSizeOne,
  _ => plural ? c.l.catDoc : c.l.catDocOne,
};

IconData categoryIcon(String cat) => switch (cat) {
  'render' => LucideIcons.image,
  'plan' => LucideIcons.map,
  'size' => LucideIcons.ruler,
  _ => LucideIcons.fileText,
};

const fileCategories = ['render', 'plan', 'size', 'doc'];
const costTypes = ['material', 'labor', 'equipment', 'transport', 'other'];
