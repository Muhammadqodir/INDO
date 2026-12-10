import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// Money and dates the way the design shows them.
extension Fmt on BuildContext {
  L get l => L.of(this);

  /// 1850000000 → "1 850 000 000"
  String money(num v) => NumberFormat('#,##0', 'ru').format(v).replaceAll(' ', ' ');

  /// 1850000000 → "1 850 000 000 so‘m"
  String moneyU(num v) => '${money(v)} ${l.currency}';

  /// 1850000000 → "1,85 mlrd"; 22500000 → "22,5 mln"
  String short(num v) {
    final a = v.abs();
    if (a >= 1e9) return '${_dec(v / 1e9, 2)} ${l.unitMlrd}';
    if (a >= 1e6) return '${_dec(v / 1e6, 1)} ${l.unitMln}';
    return money(v);
  }

  String _dec(num v, int digits) {
    final s = v.toStringAsFixed(digits).replaceAll(RegExp(r'\.?0+$'), '');
    return s.replaceAll('.', ',');
  }

  /// 15.12.2026
  String date(DateTime? d) => d == null ? '—' : DateFormat('dd.MM.yyyy').format(d);

  /// 15.12
  String dayMonth(DateTime? d) => d == null ? '—' : DateFormat('dd.MM').format(d);

  /// 15.12.2026, 09:12
  String dateTime(DateTime? d) => d == null ? '—' : DateFormat('dd.MM.yyyy, HH:mm').format(d);

  /// 09:12 today, otherwise the date.
  String timeOrDate(DateTime? d) {
    if (d == null) return '—';
    final now = DateTime.now();
    final sameDay = d.year == now.year && d.month == now.month && d.day == now.day;
    return sameDay ? DateFormat('HH:mm').format(d) : date(d);
  }
}

int daysUntil(DateTime d) {
  final now = DateTime.now();
  return DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
}

/// 320.0 → "320", 6.2 → "6,2"
String qty(double? v) {
  if (v == null) return '';
  final s = v.toStringAsFixed(3).replaceAll(RegExp(r'\.?0+$'), '');
  return s.replaceAll('.', ',');
}

/// Date for the API: 2026-12-15.
String apiDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// "1 250 000" → 1250000
int? parseMoney(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), ''));

/// "6,2" → 6.2
double? parseQty(String s) => double.tryParse(s.replaceAll(' ', '').replaceAll(',', '.'));
