import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_constants.dart';
import '../models/schedule.dart';
import '../providers/app_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/schedule_card.dart';
import 'add_edit_schedule_screen.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  String _query = '';
  String _selectedDay = AppConstants.days.first;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final isSearching = _query.trim().isNotEmpty;
        final visibleSchedules = provider.searchSchedules(_query).where((
          schedule,
        ) {
          return isSearching || schedule.day == _selectedDay;
        }).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Jadwal')),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Cari mata kuliah, dosen, ruangan...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AddEditScheduleScreen.routeName,
                        );
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tambahkan Jadwal'),
                    ),
                    const SizedBox(height: 14),
                    _DaySelector(
                      selectedDay: _selectedDay,
                      onSelected: (day) => setState(() => _selectedDay = day),
                    ),
                    const SizedBox(height: 20),
                    if (visibleSchedules.isEmpty)
                      SizedBox(
                        height: 360,
                        child: EmptyState(
                          icon: Icons.calendar_month_rounded,
                          title: isSearching
                              ? 'Jadwal tidak ditemukan'
                              : 'Belum ada jadwal $_selectedDay',
                          message: isSearching
                              ? 'Coba kata kunci mata kuliah, dosen, ruangan, hari, atau jam lain.'
                              : 'Jadwal yang kamu tambahkan akan muncul di sini.',
                        ),
                      )
                    else if (isSearching)
                      for (final day in AppConstants.days)
                        _DayGroup(
                          day: day,
                          schedules: visibleSchedules
                              .where((schedule) => schedule.day == day)
                              .toList(),
                        )
                    else
                      _DayGroup(day: _selectedDay, schedules: visibleSchedules),
                  ],
                ),
        );
      },
    );
  }
}

class _DaySelector extends StatelessWidget {
  const _DaySelector({required this.selectedDay, required this.onSelected});

  final String selectedDay;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: AppConstants.days.map((day) {
          final selected = day == selectedDay;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelected(day),
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: selected ? colors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? colors.primary
                        : colors.outline.withValues(alpha: 0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      const Icon(Icons.check_rounded, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      day,
                      style: TextStyle(
                        color: selected
                            ? colors.onPrimary
                            : Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({required this.day, required this.schedules});

  final String day;
  final List<Schedule> schedules;

  @override
  Widget build(BuildContext context) {
    if (schedules.isEmpty) {
      return const SizedBox.shrink();
    }

    final provider = context.read<AppProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          child: Text(
            day,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        ...schedules.map(
          (schedule) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: ScheduleCard(
              schedule: schedule,
              showDay: true,
              onEdit: () {
                Navigator.pushNamed(
                  context,
                  AddEditScheduleScreen.routeName,
                  arguments: schedule,
                );
              },
              onDelete: () => provider.deleteSchedule(schedule.id),
            ),
          ),
        ),
      ],
    );
  }
}
