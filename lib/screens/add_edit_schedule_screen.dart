import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_constants.dart';
import '../models/schedule.dart';
import '../providers/app_provider.dart';

class AddEditScheduleScreen extends StatefulWidget {
  const AddEditScheduleScreen({super.key});

  static const routeName = '/schedule-form';

  @override
  State<AddEditScheduleScreen> createState() => _AddEditScheduleScreenState();
}

class _AddEditScheduleScreenState extends State<AddEditScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _courseController = TextEditingController();
  final _lecturerController = TextEditingController();
  final _roomController = TextEditingController();

  Schedule? _editing;
  String _day = AppConstants.days.first;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }

    final argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is Schedule) {
      _editing = argument;
      _courseController.text = argument.courseName;
      _lecturerController.text = argument.lecturer;
      _roomController.text = argument.room;
      _day = argument.day;
      final times = _parseTimeRange(argument.time);
      _startTime = times.$1;
      _endTime = times.$2;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _courseController.dispose();
    _lecturerController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Jadwal' : 'Tambah Jadwal')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _courseController,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah',
                  prefixIcon: Icon(Icons.menu_book_rounded),
                ),
                validator: _required,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _day,
                decoration: const InputDecoration(
                  labelText: 'Hari',
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
                items: AppConstants.days
                    .map(
                      (day) => DropdownMenuItem(value: day, child: Text(day)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _day = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              FormField<String>(
                validator: (_) {
                  if (_startTime == null || _endTime == null) {
                    return 'Pilih jam mulai dan selesai';
                  }
                  final startMinutes = _toMinutes(_startTime!);
                  final endMinutes = _toMinutes(_endTime!);
                  return endMinutes > startMinutes
                      ? null
                      : 'Jam selesai harus setelah jam mulai';
                },
                builder: (field) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _TimePickerTile(
                              label: 'Jam Mulai',
                              value: _formatTime(_startTime),
                              onTap: () =>
                                  _pickTime(isStart: true, field: field),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TimePickerTile(
                              label: 'Jam Selesai',
                              value: _formatTime(_endTime),
                              onTap: () =>
                                  _pickTime(isStart: false, field: field),
                            ),
                          ),
                        ],
                      ),
                      if (field.hasError) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Reminder otomatis muncul 30 menit sebelum kelas dimulai.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _lecturerController,
                decoration: const InputDecoration(
                  labelText: 'Nama Dosen',
                  prefixIcon: Icon(Icons.person_rounded),
                ),
                validator: _required,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(
                  labelText: 'Ruangan',
                  prefixIcon: Icon(Icons.meeting_room_rounded),
                ),
                validator: _required,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _save, child: const Text('Save')),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Wajib diisi' : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final schedule = Schedule(
      id: _editing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      courseName: _courseController.text.trim(),
      day: _day,
      time: '${_formatTime(_startTime)} - ${_formatTime(_endTime)}',
      lecturer: _lecturerController.text.trim(),
      room: _roomController.text.trim(),
    );

    await context.read<AppProvider>().saveSchedule(schedule);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _pickTime({
    required bool isStart,
    required FormFieldState<String> field,
  }) async {
    final initialTime = isStart
        ? _startTime ?? const TimeOfDay(hour: 8, minute: 0)
        : _endTime ?? const TimeOfDay(hour: 10, minute: 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked == null) {
      return;
    }

    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
    field.didChange('${_formatTime(_startTime)} - ${_formatTime(_endTime)}');
    field.validate();
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) {
      return '--:--';
    }
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  int _toMinutes(TimeOfDay time) => (time.hour * 60) + time.minute;

  (TimeOfDay?, TimeOfDay?) _parseTimeRange(String value) {
    final matches = RegExp(r'(\d{1,2}):(\d{2})').allMatches(value).toList();
    if (matches.length < 2) {
      return (null, null);
    }

    TimeOfDay parse(RegExpMatch match) {
      return TimeOfDay(
        hour: int.parse(match.group(1)!),
        minute: int.parse(match.group(2)!),
      );
    }

    return (parse(matches[0]), parse(matches[1]));
  }
}

class _TimePickerTile extends StatelessWidget {
  const _TimePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outline.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    color: colors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: Colors.black54),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
