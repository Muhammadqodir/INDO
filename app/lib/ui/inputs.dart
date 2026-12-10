import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';
import 'widgets.dart';

/// Formats digits as "1 250 000" while typing.
class MoneyInputFormatter extends TextInputFormatter {
  static final _f = NumberFormat('#,##0', 'ru');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final text = _f.format(int.parse(digits)).replaceAll(' ', ' ');
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

String moneyText(int? v) => v == null ? '' : NumberFormat('#,##0', 'ru').format(v).replaceAll(' ', ' ');

class MoneyField extends StatelessWidget {
  const MoneyField({super.key, required this.controller, this.onChanged, this.autofocus = false, this.big = false});
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool big;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: TextInputType.number,
    inputFormatters: [MoneyInputFormatter()],
    onChanged: onChanged,
    style: big ? const TextStyle(fontSize: 24, fontWeight: FontWeight.w700) : null,
    decoration: InputDecoration(suffixText: context.l.currency),
  );
}

/// Tappable field that opens the date picker.
class DateField extends StatelessWidget {
  const DateField({super.key, required this.value, required this.onChanged, this.clearable = false});
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool clearable;

  @override
  Widget build(BuildContext context) => Pressable(
    radius: 12,
    scale: 0.99,
    onTap: () async {
      final d = await pickDate(context, value);
      if (d != null) onChanged(d);
    },
    child: InputDecorator(
      decoration: InputDecoration(
        suffixIcon: clearable && value != null
            ? IconButton(icon: const Icon(LucideIcons.x, size: 18), onPressed: () => onChanged(null))
            : const Icon(LucideIcons.calendar, size: 18, color: C.muted),
      ),
      child: Text(value == null ? context.l.notSet : context.date(value), style: TextStyle(fontSize: 16, color: value == null ? C.muted2 : C.text)),
    ),
  );
}

/// Picker field: shows [label] and opens a sheet with [options].
class SelectField<T> extends StatelessWidget {
  const SelectField({super.key, required this.value, required this.options, required this.onChanged, this.title});
  final T? value;
  final Map<T?, String> options;
  final ValueChanged<T?> onChanged;
  final String? title;

  @override
  Widget build(BuildContext context) => Pressable(
    radius: 12,
    scale: 0.99,
    onTap: () async {
      final picked = await showAppSheet<(T?,)>(
        context,
        scrollable: true,
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[Text(title!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)), const SizedBox(height: 12)],
            Group(
              children: [
                for (final e in options.entries)
                  RowTile(title: e.value, trailing: e.key == value ? const Icon(LucideIcons.check, size: 20) : null, onTap: () => Navigator.pop(ctx, (e.key,))),
              ],
            ),
          ],
        ),
      );
      if (picked != null) onChanged(picked.$1);
    },
    child: InputDecorator(
      decoration: const InputDecoration(suffixIcon: Icon(LucideIcons.chevronsUpDown, size: 18, color: C.muted)),
      child: Text(options[value] ?? context.l.select, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
    ),
  );
}
