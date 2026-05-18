import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/log_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/history_card.dart';
import 'note_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Box<LogEntry> _logsBox;

  @override
  void initState() {
    super.initState();
    _logsBox = Hive.box<LogEntry>('logs');
  }

  // Simple streak calculation: Count consecutive days with at least one log
  int _calculateStreak(List<LogEntry> logs) {
    if (logs.isEmpty) return 0;
    
    // Sort by date descending
    final sortedLogs = List<LogEntry>.from(logs)..sort((a, b) => b.date.compareTo(a.date));
    
    // Get unique dates (just year, month, day)
    final uniqueDates = sortedLogs.map((e) => DateTime(e.date.year, e.date.month, e.date.day)).toSet().toList();
    
    int streak = 0;
    DateTime currentDate = DateTime.now();
    currentDate = DateTime(currentDate.year, currentDate.month, currentDate.day);

    for (int i = 0; i < uniqueDates.length; i++) {
      // If the first date is not today or yesterday, streak is broken
      if (i == 0 && uniqueDates[i].difference(currentDate).inDays.abs() > 1) {
        break;
      }
      
      // Check if consecutive
      if (i == 0 || uniqueDates[i-1].difference(uniqueDates[i]).inDays == 1) {
        streak++;
      } else {
        break;
      }
    }
    
    return streak;
  }

  // Calculate this week's progress (logs in the last 7 days vs a goal of 3)
  int _calculateWeeklyProgress(List<LogEntry> logs) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    
    return logs.where((e) => e.date.isAfter(weekAgo)).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.school, color: AppTheme.primary, size: 28),
            const SizedBox(width: 8),
            Text(
              'Dashboard',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.primary,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          )
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _logsBox.listenable(),
        builder: (context, Box<LogEntry> box, _) {
          final logs = box.values.toList();
          final streak = _calculateStreak(logs);
          final weeklyCount = _calculateWeeklyProgress(logs);
          final weeklyGoal = 3; // Static goal for MVP
          final double progress = (weeklyCount / weeklyGoal).clamp(0.0, 1.0);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Welcome back, Learner!', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text('Here is your progress overview.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary)),
                const SizedBox(height: 32),
                
                // Top Cards Row
                Row(
                  children: [
                    // Streak Card
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.surfaceContainerHigh.withOpacity(0.5)),
                          boxShadow: [
                            BoxShadow(color: AppTheme.primary.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(12)),
                                  child: const Icon(Icons.local_fire_department, color: Color(0xFFFF9800), size: 24),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text('$streak', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 36)),
                            const SizedBox(height: 4),
                            Text('Day Streak', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Goal Card
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.surfaceContainerHigh.withOpacity(0.5)),
                          boxShadow: [
                            BoxShadow(color: AppTheme.primary.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: AppTheme.surfaceContainer, borderRadius: BorderRadius.circular(12)),
                                  child: const Icon(Icons.track_changes, color: AppTheme.primary, size: 24),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text('$weeklyCount/$weeklyGoal', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 36)),
                            const SizedBox(height: 4),
                            Text('Weekly Goal', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary)),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: progress,
                              backgroundColor: AppTheme.surfaceContainer,
                              color: AppTheme.secondary,
                              borderRadius: BorderRadius.circular(4),
                              minHeight: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Recent Activity
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Activity', style: Theme.of(context).textTheme.headlineMedium),
                    TextButton(
                      onPressed: () {
                        // Normally this would switch tabs, but let's just let the user use bottom nav
                      },
                      child: Text('See All', style: TextStyle(color: AppTheme.secondary)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                if (logs.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(Icons.history, size: 48, color: AppTheme.outline.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('No recent activity', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                  )
                else
                  ...(logs.toList()..sort((a, b) => b.date.compareTo(a.date))).take(3).map((log) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: HistoryCard(
                      entry: log,
                      onTap: () async {
                        await Navigator.push<LogEntry>(
                          context,
                          MaterialPageRoute(builder: (context) => NoteScreen(entry: log)),
                        );
                      },
                    ),
                  )),
              ],
            ),
          );
        },
      ),
    );
  }
}
