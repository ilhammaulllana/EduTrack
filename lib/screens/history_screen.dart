import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/log_entry.dart';
import '../widgets/history_card.dart';
import '../theme/app_theme.dart';
import 'note_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Box<LogEntry> _logsBox;

  @override
  void initState() {
    super.initState();
    _logsBox = Hive.box<LogEntry>('logs');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, color: AppTheme.primary, size: 28),
            const SizedBox(width: 8),
            Text(
              'EduTrack',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.primary,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          )
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _logsBox.listenable(),
        builder: (context, Box<LogEntry> box, _) {
          if (box.isEmpty) {
            return _buildEmptyState(context);
          }
          
          final logs = box.values.toList()..sort((a, b) => b.date.compareTo(a.date));

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            children: [
              Text('Your Journey', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 24),
              ...logs.map((log) => Dismissible(
                key: Key(log.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade400,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  _logsBox.delete(log.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Catatan berhasil dihapus')),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: HistoryCard(
                    entry: log,
                    onTap: () async {
                      await Navigator.push<LogEntry>(
                        context,
                        MaterialPageRoute(builder: (context) => NoteScreen(entry: log)),
                      );
                    },
                  ),
                ),
              )).toList(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school_outlined,
            size: 64,
            color: AppTheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Log Your Learning',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Capture today\'s insights to maintain your momentum.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NoteScreen()),
              );
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Learning'),
          ),
        ],
      ),
    );
  }
}
