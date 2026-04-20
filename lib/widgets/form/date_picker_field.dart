import 'package:enjaz_app/widgets/form/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Opens [showDatePicker] and displays formatted date (RTL-safe).
class DatePickerField extends StatefulWidget {
  const DatePickerField({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.onDate,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDate;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<DatePickerField> createState() => _DatePickerFieldState();
}

class _DatePickerFieldState extends State<DatePickerField> {
  late final TextEditingController _ctrl;

  String _format(DateTime d) {
    final loc = Get.locale?.toString() ?? 'en_US';
    return DateFormat.yMMMd(loc).format(d);
  }

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _format(widget.selectedDate));
  }

  @override
  void didUpdateWidget(DatePickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _ctrl.text = _format(widget.selectedDate);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return CustomTextField(
      controller: _ctrl,
      label: widget.label,
      readOnly: true,
      prefixIcon: Icons.event_outlined,
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: widget.selectedDate,
          firstDate: widget.firstDate ?? DateTime(1990),
          lastDate: widget.lastDate ?? DateTime(now.year + 1, 12, 31),
        );
        if (picked != null) {
          _ctrl.text = _format(picked);
          widget.onDate(picked);
        }
      },
    );
  }
}
