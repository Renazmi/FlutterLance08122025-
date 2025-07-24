import 'package:flutter/material.dart';
import 'models.dart';

class ActivityHeatmap extends StatefulWidget {
  final List<CodingSession> sessions;
  const ActivityHeatmap({super.key, required this.sessions});

  @override
  State<ActivityHeatmap> createState() => _ActivityHeatmapState();
}

class _ActivityHeatmapState extends State<ActivityHeatmap> {
  late DateTime _windowEnd;

  @override
  void initState() {
    super.initState();
    _windowEnd = DateTime.now();
  }

  void _moveWindow(int days) {
    setState(() {
      _windowEnd = _windowEnd.add(Duration(days: days));
    });
  }

  @override
  Widget build(BuildContext context) {
    final activityMap = <String, int>{};
    for (final s in widget.sessions) {
      activityMap[s.date] = (activityMap[s.date] ?? 0) + 1;
    }
    final end = DateTime(_windowEnd.year, _windowEnd.month, _windowEnd.day);
    final start = end.subtract(const Duration(days: 48));
    final days = List.generate(49, (i) => start.add(Duration(days: i)));
    int maxActivity = activityMap.values.isEmpty ? 1 : activityMap.values.reduce((a, b) => a > b ? a : b);
    final List<Color> colorScale = [
      const Color(0xFF2D2D2D),
      const Color(0xFF9BE9A8),
      const Color(0xFF40C463),
      const Color(0xFF30A14E),
      const Color(0xFF216E39),
      const Color(0xFF144620),
    ];
    final dayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final weekLabels = List.generate(7, (i) {
      final weekStart = start.add(Duration(days: i * 7));
      return '${weekStart.month}/${weekStart.day}';
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_left, color: Colors.greenAccent, size: 20),
              onPressed: () => _moveWindow(-49),
              tooltip: 'Previous 7 weeks',
            ),
            const SizedBox(width: 8),
            ...weekLabels.map((w) => Expanded(
              child: Text(w, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10), textAlign: TextAlign.center),
            )),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.arrow_right, color: Colors.greenAccent, size: 20),
              onPressed: () => _moveWindow(49),
              tooltip: 'Next 7 weeks',
            ),
          ],
        ),
        SizedBox(
          height: 112,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: List.generate(7, (i) => SizedBox(
                  height: 16,
                  width: 28,
                  child: Text(dayLabels[i], style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10), textAlign: TextAlign.right),
                )),
              ),
              Expanded(
                child: Row(
                  children: List.generate(7, (week) => Expanded(
                    child: Column(
                      children: List.generate(7, (day) {
                        final idx = week * 7 + day;
                        if (idx >= days.length) return const SizedBox.shrink();
                        final date = days[idx];
                        final dateStr = date.toString().split(' ')[0];
                        final activity = activityMap[dateStr] ?? 0;
                        Color color;
                        if (activity == 0) {
                          color = colorScale[0];
                        } else if (activity >= 5) {
                          color = colorScale[5];
                        } else {
                          color = colorScale[activity];
                        }
                        return Tooltip(
                          message: '$dateStr\nSessions: $activity',
                          child: Container(
                            margin: const EdgeInsets.all(1),
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        );
                      }),
                    ),
                  )),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
} 