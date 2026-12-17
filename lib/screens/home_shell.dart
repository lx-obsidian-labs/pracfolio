import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../data/app_database.dart';
import '../models/activity_entry.dart';
import '../theme/app_theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late Future<List<ActivityEntry>> _activities;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _activities = AppDatabase.instance.getActivities();
  }

  Future<void> _addActivity() async {
    final entry = await showModalBottomSheet<ActivityEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      builder: (_) => const _AddActivitySheet(),
    );
    if (entry == null) return;
    await AppDatabase.instance.saveActivity(entry);
    if (!mounted) return;
    setState(_refresh);
  }

  Future<void> _deleteActivity(ActivityEntry entry) async {
    await AppDatabase.instance.deleteActivity(entry.id);
    if (!mounted) return;
    setState(_refresh);
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Good work starts here.', 'Your logbook', 'Your progress', 'Settings'];
    return Scaffold(
      appBar: AppBar(
        title: const Text('pracfolio', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.7)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('LX LABS', style: TextStyle(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<ActivityEntry>>(
        future: _activities,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Could not load your logbook.\n${snapshot.error}', textAlign: TextAlign.center));
          }
          final entries = snapshot.data ?? const <ActivityEntry>[];
          return _buildPage(entries, titles[_index]);
        },
      ),
      floatingActionButton: _index < 2
          ? FloatingActionButton.extended(
              onPressed: _addActivity,
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Log activity'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'Logbook'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights_rounded), label: 'Progress'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildPage(List<ActivityEntry> entries, String heading) {
    final totalMinutes = entries.fold<int>(0, (sum, item) => sum + item.durationMinutes);
    if (_index == 3) return const _SettingsPage();
    if (_index == 2) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          Text(heading, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          _MetricCard(label: 'Total practical time', value: _formatDuration(totalMinutes), icon: Icons.schedule_rounded),
          const SizedBox(height: 12),
          _MetricCard(label: 'Activities recorded', value: '${entries.length}', icon: Icons.checklist_rounded),
          const SizedBox(height: 20),
          const Text('Activity categories', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            const _EmptyState(message: 'Your category breakdown will appear after you log your first activity.')
          else
            ..._categoryTotals(entries).entries.map((item) => _CategoryRow(label: item.key, minutes: item.value)),
        ],
      );
    }
    if (_index == 1) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          Text(heading, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('${entries.length} activities in your logbook', style: const TextStyle(color: AppTheme.muted)),
          const SizedBox(height: 18),
          if (entries.isEmpty)
            const _EmptyState(message: 'Your practical journey starts with one entry. Record a task, the time it took and what you learned.')
          else
            ...entries.map((entry) => _ActivityTile(entry: entry, onDelete: () => _deleteActivity(entry))),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Text(heading, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Every task. Every hour. Every proof.', style: TextStyle(color: AppTheme.muted, fontSize: 15)),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: _MetricCard(label: 'Hours logged', value: (totalMinutes / 60).toStringAsFixed(1), icon: Icons.schedule_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _MetricCard(label: 'Activities', value: '${entries.length}', icon: Icons.task_alt_rounded)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            TextButton(onPressed: () => setState(() => _index = 1), child: const Text('View logbook')),
          ],
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          const _EmptyState(message: 'No activities yet. Tap “Log activity” to capture your first practical task.')
        else
          ...entries.take(3).map((entry) => _ActivityTile(entry: entry, onDelete: () => _deleteActivity(entry))),
        const SizedBox(height: 18),
        const _TrustNote(),
      ],
    );
  }

  Map<String, int> _categoryTotals(List<ActivityEntry> entries) {
    final totals = <String, int>{};
    for (final entry in entries) {
      totals.update(entry.category, (value) => value + entry.durationMinutes, ifAbsent: () => entry.durationMinutes);
    }
    return totals;
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    if (hours == 0) return '${remainder}m';
    if (remainder == 0) return '${hours}h';
    return '${hours}h ${remainder}m';
  }
}

class _AddActivitySheet extends StatefulWidget {
  const _AddActivitySheet();

  @override
  State<_AddActivitySheet> createState() => _AddActivitySheetState();
}

class _AddActivitySheetState extends State<_AddActivitySheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _hours = TextEditingController(text: '1');
  final _minutes = TextEditingController(text: '0');
  String _category = 'Technical';
  DateTime _date = DateTime.now();
  bool _saving = false;

  static const _categories = ['Technical', 'Administration', 'Customer service', 'Safety', 'Workshop', 'Other'];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final duration = (int.parse(_hours.text) * 60) + int.parse(_minutes.text);
    if (duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a duration greater than zero.')),
      );
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final entry = ActivityEntry(
      id: const Uuid().v4(),
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      activityDate: _date,
      durationMinutes: duration,
      status: 'Draft',
      createdAt: now,
    );
    if (mounted) Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)))),
              const SizedBox(height: 18),
              const Text('Log a practical activity', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              TextFormField(controller: _title, decoration: const InputDecoration(labelText: 'What did you work on?'), textCapitalization: TextCapitalization.sentences, validator: (value) => value == null || value.trim().isEmpty ? 'Enter an activity title' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _description, decoration: const InputDecoration(labelText: 'What did you do? (optional)'), maxLines: 3, textCapitalization: TextCapitalization.sentences),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) => setState(() => _category = value ?? _category),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final selected = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime.now());
                  if (selected != null) setState(() => _date = selected);
                },
                icon: const Icon(Icons.calendar_today_rounded),
                label: Text(DateFormat.yMMMMd().format(_date)),
              ),
              const SizedBox(height: 12),
              const Text('Time spent', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextFormField(controller: _hours, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hours'), validator: _validateNumber)),
                  const SizedBox(width: 10),
                  Expanded(child: TextFormField(controller: _minutes, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Minutes (0–59)'), validator: (value) { final error = _validateNumber(value); if (error != null) return error; final number = int.parse(value!); return number > 59 ? 'Use 0–59' : null; })),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: FilledButton(onPressed: _saving ? null : _submit, child: const Text('Save activity'))),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    final number = int.tryParse(value);
    if (number == null || number < 0) return 'Enter a valid number';
    return null;
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: AppTheme.accent),
            const SizedBox(height: 14),
            Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
          ]),
        ),
      );
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.entry, required this.onDelete});
  final ActivityEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: AppTheme.accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.work_outline_rounded, color: AppTheme.accent)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(entry.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text('${entry.category} · ${DateFormat.yMMMd().format(entry.activityDate)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
              Text('${(entry.durationMinutes / 60).toStringAsFixed(1)} hours · ${entry.status}', style: const TextStyle(color: AppTheme.accent, fontSize: 12)),
            ])),
            IconButton(onPressed: () async {
              final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
                title: const Text('Delete activity?'),
                content: Text('“${entry.title}” will be removed from this device.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                  FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                ],
              ));
              if (confirmed == true) onDelete();
            }, icon: const Icon(Icons.delete_outline_rounded), tooltip: 'Delete activity'),
          ]),
        ),
      );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.label, required this.minutes});
  final String label;
  final int minutes;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('${(minutes / 60).toStringAsFixed(1)} h', style: const TextStyle(color: AppTheme.muted)),
        ]),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(children: [
            const Icon(Icons.auto_awesome_outlined, size: 30, color: AppTheme.accent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted, height: 1.45)),
          ]),
        ),
      );
}

class _TrustNote extends StatelessWidget {
  const _TrustNote();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF262630))),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lock_outline_rounded, color: AppTheme.accent, size: 18),
          SizedBox(width: 10),
          Expanded(child: Text('Your entries are stored on this device. Pracfolio does not independently verify training or supervisor confirmations.', style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.4))),
        ]),
      );
}

class _SettingsPage extends StatelessWidget {
  const _SettingsPage();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          const _TrustNote(),
          const SizedBox(height: 16),
          const Card(child: ListTile(leading: Icon(Icons.person_outline_rounded), title: Text('Learner profile'), subtitle: Text('Profile editing is scheduled for the next implementation step.'))),
          const Card(child: ListTile(leading: Icon(Icons.file_download_outlined), title: Text('Export portfolio'), subtitle: Text('PDF and backup export are scheduled for the next implementation step.'))),
          const Card(child: ListTile(leading: Icon(Icons.delete_outline_rounded), title: Text('Local data'), subtitle: Text('A full data reset control will be added with confirmation and backup guidance.'))),
          const SizedBox(height: 18),
          const Center(child: Text('Pracfolio · by LX Obsidian Labs', style: TextStyle(color: AppTheme.muted, fontSize: 12))),
        ],
      );
}
