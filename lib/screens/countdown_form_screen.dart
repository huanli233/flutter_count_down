import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../models/countdown_item.dart';
import '../providers/countdown_provider.dart';
import '../widgets/color_constants.dart';

class CountdownFormScreen extends ConsumerStatefulWidget {
  final CountdownItem? countdown;

  const CountdownFormScreen({super.key, this.countdown});

  @override
  ConsumerState<CountdownFormScreen> createState() =>
      _CountdownFormScreenState();
}

class _CountdownFormScreenState extends ConsumerState<CountdownFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _remarksController;
  late TextEditingController _categoryController;
  late TextEditingController _ringDurationController;
  late DateTime _selectedDate;
  late bool _isAllDay;
  late Recurrence _selectedRecurrence;
  late int _selectedColorIndex;
  late Color? _customColor;
  late bool _showRing;

  bool get _isEditing => widget.countdown != null;

  @override
  void initState() {
    super.initState();
    final c = widget.countdown;
    _titleController = TextEditingController(text: c?.title ?? '');
    _remarksController = TextEditingController(text: c?.remarks ?? '');
    _categoryController = TextEditingController(text: c?.category ?? '');
    _selectedDate = c?.date ?? DateTime.now();
    _isAllDay = c?.isAllDay ?? false;
    _selectedRecurrence = c?.recurrence ?? Recurrence.none;
    _selectedColorIndex = c?.colorIndex ?? 0;
    _customColor =
        c?.customColorValue != null ? Color(c!.customColorValue!) : null;
    _showRing = c?.showRing ?? false;
    _ringDurationController =
        TextEditingController(text: c?.ringDurationDays.toString() ?? '7');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _remarksController.dispose();
    _categoryController.dispose();
    _ringDurationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      if (!mounted) return;
      if (!_isAllDay) {
        final TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_selectedDate),
        );
        if (pickedTime != null) {
          setState(() {
            _selectedDate = DateTime(
              pickedDate.year,
              pickedDate.month,
              pickedDate.day,
              pickedTime.hour,
              pickedTime.minute,
            );
          });
        }
      } else {
        setState(() {
          _selectedDate =
              DateTime(pickedDate.year, pickedDate.month, pickedDate.day);
        });
      }
    }
  }

  void _pickCustomColor() {
    final localizations = AppLocalizations.of(context)!;
    Color pickerColor = _customColor ?? Theme.of(context).colorScheme.primary;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(localizations.pickAColor),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: pickerColor,
              onColorChanged: (color) => pickerColor = color,
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(localizations.cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(localizations.select),
              onPressed: () {
                setState(() {
                  _customColor = pickerColor;
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final notifier = ref.read(countdownListProvider.notifier);
      if (_isEditing) {
        final updatedItem = widget.countdown!.copyWith(
          title: _titleController.text,
          remarks: _remarksController.text,
          date: _selectedDate,
          isAllDay: _isAllDay,
          recurrence: _selectedRecurrence,
          category: _categoryController.text.trim(),
          colorIndex: _selectedColorIndex,
          customColorValue: _customColor?.value,
          showRing: _showRing,
          ringDurationDays: int.tryParse(_ringDurationController.text) ?? 7,
        );
        notifier.updateCountdown(updatedItem);
      } else {
        final newItem = CountdownItem(
          id: const Uuid().v4(),
          title: _titleController.text,
          remarks: _remarksController.text,
          date: _selectedDate,
          colorIndex: _selectedColorIndex,
          isAllDay: _isAllDay,
          recurrence: _selectedRecurrence,
          category: _categoryController.text.trim(),
          customColorValue: _customColor?.value,
          showRing: _showRing,
          ringDurationDays: int.tryParse(_ringDurationController.text) ?? 7,
          sortOrder: ref.read(countdownListProvider).length,
        );
        notifier.addCountdown(newItem);
      }
      Navigator.of(context).pop();
    }
  }

  String _getRecurrenceText(
      Recurrence recurrence, AppLocalizations localizations) {
    switch (recurrence) {
      case Recurrence.none:
        return localizations.doesNotRepeat;
      case Recurrence.weekly:
        return localizations.repeatsWeekly;
      case Recurrence.monthly:
        return localizations.repeatsMonthly;
      case Recurrence.yearly:
        return localizations.repeatsYearly;
      default:
        // Fallback, though ideally this case is never hit.
        return recurrence.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title:
            Text(_isEditing ? localizations.editEvent : localizations.addEvent),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _submitForm,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: localizations.title,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return localizations.pleaseEnterTitle;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _remarksController,
              decoration: InputDecoration(
                labelText: localizations.remarksOptional,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _categoryController,
              decoration: InputDecoration(
                labelText: localizations.categoryOptional,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(localizations.date),
              subtitle: Text(
                  DateFormat.yMMMd(Localizations.localeOf(context).toString())
                      .add_jm()
                      .format(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(localizations.allDay),
              value: _isAllDay,
              onChanged: (value) {
                setState(() {
                  _isAllDay = value;
                  if (_isAllDay) {
                    _selectedDate = DateTime(_selectedDate.year,
                        _selectedDate.month, _selectedDate.day);
                  }
                });
              },
            ),
            DropdownButtonFormField<Recurrence>(
              value: _selectedRecurrence,
              decoration: InputDecoration(
                labelText: localizations.recurrence,
                border: const OutlineInputBorder(),
              ),
              items: Recurrence.values.map((Recurrence recurrence) {
                return DropdownMenuItem<Recurrence>(
                  value: recurrence,
                  child: Text(_getRecurrenceText(recurrence, localizations)),
                );
              }).toList(),
              onChanged: (Recurrence? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedRecurrence = newValue;
                  });
                }
              },
            ),
            const SizedBox(height: 24),
            Text(localizations.color,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: [
                ...List.generate(gradientColors.length, (index) {
                  bool isSelected =
                      _customColor == null && index == _selectedColorIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _customColor = null;
                        _selectedColorIndex = index;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: gradientColors[index]),
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 3)
                            : null,
                      ),
                    ),
                  );
                }),
                GestureDetector(
                  onTap: _pickCustomColor,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: _customColor != null
                          ? LinearGradient(colors: [
                              _customColor!,
                              Color.lerp(_customColor!, Colors.black, 0.3)!
                            ])
                          : null,
                      shape: BoxShape.circle,
                      border: _customColor != null
                          ? Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3)
                          : Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: _customColor == null
                        ? Icon(
                            Icons.colorize,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          )
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(localizations.showProgressRing),
              value: _showRing,
              onChanged: (value) {
                setState(() {
                  _showRing = value;
                });
              },
            ),
            if (_showRing)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: TextFormField(
                  controller: _ringDurationController,
                  decoration: InputDecoration(
                    labelText: localizations.ringDurationDays,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localizations.pleaseEnterDuration;
                    }
                    if (int.tryParse(value) == null || int.parse(value) <= 0) {
                      return localizations.pleaseEnterValidPositiveNumber;
                    }
                    return null;
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
