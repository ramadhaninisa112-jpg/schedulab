import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/app_constants.dart';
import '../models/profile.dart';
import '../providers/app_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/app_logo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Pengaturan')),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    _ProfileCard(
                      profile: provider.profile,
                      onTap: () => _openProfileEditor(context, provider),
                    ),
                    const SizedBox(height: 18),
                    const _SectionTitle(title: 'Notifikasi'),
                    _RoundedCard(
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Reminder Notification'),
                        subtitle: const Text('30 menit sebelum kelas dimulai'),
                        value: provider.notificationsEnabled,
                        onChanged: provider.setNotificationsEnabled,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _SectionTitle(title: 'Tema Aplikasi'),
                    _RoundedCard(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: AppConstants.themeOptions.entries.map((
                          entry,
                        ) {
                          final palette = AppTheme.palettes[entry.key]!;
                          final selected = provider.themeKey == entry.key;
                          return ChoiceChip(
                            label: Text(entry.value),
                            selected: selected,
                            avatar: CircleAvatar(
                              backgroundColor: palette.primary,
                            ),
                            onSelected: (_) => provider.setTheme(entry.key),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _SectionTitle(title: 'Data Jadwal'),
                    _RoundedCard(
                      child: Builder(
                        builder: (context) {
                          final colors = Theme.of(context).colorScheme;
                          return FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                            ),
                            onPressed: () => _confirmDelete(context, provider),
                            icon: const Icon(Icons.delete_sweep_rounded),
                            label: const Text('Hapus Semua Jadwal'),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _SectionTitle(title: 'Tentang Aplikasi'),
                    const _AboutAppCard(),
                  ],
                ),
        );
      },
    );
  }

  Future<void> _openProfileEditor(
    BuildContext context,
    AppProvider provider,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ProfileEditorSheet(
        profile: provider.profile,
        onSave: provider.saveProfile,
      ),
    );

    if (saved == true) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Profile berhasil disimpan')),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua jadwal?'),
        content: const Text(
          'Semua jadwal kuliah akan dihapus dari JSON lokal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.clearSchedules();
    }
  }
}

class _ProfileEditorSheet extends StatefulWidget {
  const _ProfileEditorSheet({required this.profile, required this.onSave});

  final StudentProfile profile;
  final Future<void> Function(StudentProfile profile) onSave;

  @override
  State<_ProfileEditorSheet> createState() => _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends State<_ProfileEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _nimController;
  late final TextEditingController _majorController;
  late final TextEditingController _semesterController;
  String _photoPath = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _nimController = TextEditingController(text: widget.profile.nim);
    _majorController = TextEditingController(text: widget.profile.major);
    _semesterController = TextEditingController(text: widget.profile.semester);
    _photoPath = widget.profile.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _majorController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Edit Profile',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: _pickPhoto,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        _ProfileAvatar(photoPath: _photoPath, radius: 42),
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          child: Icon(
                            Icons.camera_alt_rounded,
                            size: 17,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    prefixIcon: Icon(Icons.badge_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nimController,
                  decoration: const InputDecoration(
                    labelText: 'NIM',
                    prefixIcon: Icon(Icons.numbers_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _majorController,
                  decoration: const InputDecoration(
                    labelText: 'Jurusan',
                    prefixIcon: Icon(Icons.apartment_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _semesterController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Semester',
                    prefixIcon: Icon(Icons.school_rounded),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: const Text('Simpan Profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await widget.onSave(
      StudentProfile(
        name: _nameController.text.trim(),
        nim: _nimController.text.trim(),
        major: _majorController.text.trim(),
        semester: _semesterController.text.trim(),
        photoPath: _photoPath,
      ),
    );
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (image == null || !mounted) {
      return;
    }

    setState(() => _photoPath = image.path);
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.onTap});

  final StudentProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final name = profile.name.trim().isEmpty ? 'Nama Mahasiswa' : profile.name;
    final nim = profile.nim.trim().isEmpty ? 'NIM belum diisi' : profile.nim;
    final major = profile.major.trim().isEmpty
        ? 'Jurusan belum diisi'
        : profile.major;
    final semester = profile.semester.trim().isEmpty
        ? 'Semester belum diisi'
        : 'Semester ${profile.semester}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  _ProfileAvatar(photoPath: profile.photoPath, radius: 28),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      Icons.edit_rounded,
                      color: colors.onPrimary,
                      size: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(nim),
                    const SizedBox(height: 3),
                    Text('$major • $semester'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.photoPath, required this.radius});

  final String photoPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final file = photoPath.trim().isEmpty ? null : File(photoPath);
    final hasPhoto = file != null && file.existsSync();

    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primary,
      backgroundImage: hasPhoto ? FileImage(file) : null,
      child: hasPhoto
          ? null
          : Icon(Icons.person_rounded, color: colors.onPrimary, size: radius),
    );
  }
}

class _AboutAppCard extends StatelessWidget {
  const _AboutAppCard();

  @override
  Widget build(BuildContext context) {
    return const _RoundedCard(
      child: Column(
        children: [
          _AboutRow(
            logo: AppLogo(size: 44),
            title: 'Schedulab',
            subtitle: 'Aplikasi manajemen jadwal kuliah',
          ),
          Divider(height: 26),
          _AboutRow(
            icon: Icons.info_rounded,
            title: 'Versi Aplikasi',
            trailing: '1.0.0',
          ),
          Divider(height: 26),
          _AboutRow(
            icon: Icons.person_rounded,
            title: 'Dibuat oleh',
            subtitle: 'Nisa Aulia Ramadhani',
          ),
        ],
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    this.icon,
    this.logo,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final IconData? icon;
  final Widget? logo;
  final String title;
  final String? subtitle;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        logo ??
            CircleAvatar(
              radius: 22,
              backgroundColor: colors.primary.withValues(alpha: 0.18),
              child: Icon(icon, color: colors.primary),
            ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _RoundedCard extends StatelessWidget {
  const _RoundedCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }
}
