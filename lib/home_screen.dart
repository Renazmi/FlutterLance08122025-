import 'package:flutter/material.dart';
import 'activity_heatmap.dart';
import 'models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  final List<CodingSession> sessions;
  final List<DiaryEntry> diaryEntries;

  const HomeScreen({super.key, required this.username, required this.sessions, required this.diaryEntries});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int get totalDays => widget.sessions.map((s) => s.date).toSet().length;
  int get activeDays => widget.sessions.where((s) => s.durationMinutes > 0).map((s) => s.date).toSet().length;
  int get currentStreak {
    if (widget.sessions.isEmpty) return 0;
    final dates = widget.sessions.map((s) => DateTime.parse(s.date)).toSet().toList()..sort((a, b) => b.compareTo(a));
    int streak = 1;
    for (int i = 1; i < dates.length; i++) {
      if (dates[i - 1].difference(dates[i]).inDays == 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
  String get hoursCodedFormatted {
    int totalSeconds = widget.sessions.fold(0, (sum, s) => sum + (s.durationMinutes * 60));
    // Add seconds from each session if available
    for (final s in widget.sessions) {
      if (s is CodingSession && s.duration != null) {
        final match = RegExp(r'(\d+)h (\d+)m (\d+)s').firstMatch(s.duration);
        if (match != null) {
          totalSeconds += int.parse(match.group(1)!) * 3600 + int.parse(match.group(2)!) * 60 + int.parse(match.group(3)!);
        }
      }
    }
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = totalSeconds % 60;
    return '	${hours}h ${minutes}m ${seconds}s';
  }
  int get diaryCount => widget.diaryEntries.length;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Coding Analytics',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: _showResetConfirmation,
                icon: const Icon(Icons.refresh, color: Colors.redAccent),
                tooltip: 'Reset Progress',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildStatCard('Total Days', totalDays.toString(), Icons.calendar_today, Colors.blueAccent)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Diary Count', diaryCount.toString(), Icons.book, Colors.greenAccent)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatCard('Streak Days', ' $currentStreak', Icons.local_fire_department, Colors.orangeAccent)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Hours Coded', hoursCodedFormatted, Icons.timer, Colors.purpleAccent)),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Activity Heatmap',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ActivityHeatmap(sessions: widget.sessions),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Reset Progress', style: TextStyle(color: Colors.redAccent)),
        content: const Text(
          'Are you sure you want to reset all your coding progress? This action cannot be undone.',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('coding_${widget.username}');
              setState(() {
                widget.sessions.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Progress reset successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
} 