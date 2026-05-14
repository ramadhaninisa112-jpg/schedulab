import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../utils/greeting.dart';
import '../widgets/app_logo.dart';
import '../widgets/empty_state.dart';
import '../widgets/schedule_card.dart';
import 'add_edit_schedule_screen.dart';
import 'notification_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final todaySchedules = provider.todaysSchedules();
        return Scaffold(
          appBar: AppBar(
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLogo(size: 34),
                SizedBox(width: 10),
                Text('Schedulab'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Riwayat notifikasi',
                icon: const Icon(Icons.notifications_rounded),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    NotificationHistoryScreen.routeName,
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                  children: [
                    _GreetingCard(
                      greeting: indonesianGreeting(_now),
                      name: provider.profile.name,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Jadwal Hari Ini',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (todaySchedules.isEmpty)
                      const SizedBox(
                        height: 280,
                        child: EmptyState(
                          icon: Icons.event_available_rounded,
                          title: 'Tidak ada jadwal hari ini',
                          message:
                              'Tambahkan jadwal kuliah agar tampil di sini.',
                        ),
                      )
                    else
                      ...todaySchedules.map(
                        (schedule) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: ScheduleCard(
                            schedule: schedule,
                            onEdit: () {
                              Navigator.pushNamed(
                                context,
                                AddEditScheduleScreen.routeName,
                                arguments: schedule,
                              );
                            },
                            onDelete: () =>
                                provider.deleteSchedule(schedule.id),
                          ),
                        ),
                      ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.pushNamed(context, AddEditScheduleScreen.routeName);
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambahkan Jadwal'),
          ),
        );
      },
    );
  }
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.greeting, required this.name});

  final String greeting;
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final displayName = name.trim().isEmpty ? 'Mahasiswa' : name.trim();
    return Card(
      color: colors.primary,
      shadowColor: colors.primary.withValues(alpha: 0.25),
      elevation: 3,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$displayName, semoga kuliahmu lancar hari ini.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimary.withValues(alpha: 0.86),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white.withValues(alpha: 0.95),
              child: Icon(Icons.school_rounded, color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
