import 'package:flutter/material.dart';
import 'models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
// Keep Firebase imports but comment them out - DISCONNECTED FROM FIREBASE
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

class CodingTrackerScreen extends StatefulWidget {
  final String username;
  final List<CodingSession> sessions;
  final void Function(CodingSession) onSessionAdded;
  
  const CodingTrackerScreen({super.key, required this.username, required this.sessions, required this.onSessionAdded});

  @override
  State<CodingTrackerScreen> createState() => _CodingTrackerScreenState();
}

class _CodingTrackerScreenState extends State<CodingTrackerScreen> with TickerProviderStateMixin {
  final TextEditingController _notesController = TextEditingController();
  bool _isTracking = false;
  DateTime? _startTime;
  int _timerSeconds = 0;
  late final AnimationController _timerController;
  TechStack _selectedTechStack = TechStack.python;
  String? _uid;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _timerController.addListener(() {
      if (_isTracking && _startTime != null) {
        setState(() {
          _timerSeconds = DateTime.now().difference(_startTime!).inSeconds;
        });
      }
    });
    // Firebase disconnected - use local storage instead
    _uid = widget.username;
  }

  Future<void> _addCodingSession(CodingSession session) async {
    // Firebase disconnected - use local storage
    final prefs = await SharedPreferences.getInstance();
    final sessionsData = prefs.getString('coding_sessions') ?? '[]';
    final List<dynamic> sessionsJson = json.decode(sessionsData);
    sessionsJson.add(session.toJson());
    await prefs.setString('coding_sessions', json.encode(sessionsJson));
    widget.onSessionAdded(session);
  }

  Future<void> _deleteCodingSession(int index) async {
    // Firebase disconnected - use local storage
    final prefs = await SharedPreferences.getInstance();
    final sessionsData = prefs.getString('coding_sessions') ?? '[]';
    final List<dynamic> sessionsJson = json.decode(sessionsData);
    if (sessionsJson.length > index) {
      sessionsJson.removeAt(index);
      await prefs.setString('coding_sessions', json.encode(sessionsJson));
      setState(() {
        widget.sessions.removeAt(index);
      });
    }
  }

  void _toggleTracking() async {
    if (_isTracking) {
      // Stop session
      final duration = _getDuration(_startTime!);
      final minutes = DateTime.now().difference(_startTime!).inMinutes;
      String? noteTitle;
      String? noteContent;
      TechStack? chosenTechStack = _selectedTechStack;
      await showDialog(
        context: context,
        builder: (context) {
          final TextEditingController _titleController = TextEditingController();
          final TextEditingController _notesController = TextEditingController();
          TechStack tempStack = _selectedTechStack;
          return AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            title: const Text('What did you learn today?', style: TextStyle(color: Colors.tealAccent)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Note Title',
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Reflection/Notes',
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TechStack>(
                    value: tempStack,
                    dropdownColor: const Color(0xFF1A1A1A),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Tech Stack',
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                    items: TechStack.values.map((stack) => DropdownMenuItem(
                      value: stack,
                      child: Row(
                        children: [
                          Icon(techStackIcons[stack], color: Colors.tealAccent, size: 18),
                          const SizedBox(width: 8),
                          Text(techStackNames[stack]!),
                        ],
                      ),
                    )).toList(),
                    onChanged: (val) {
                      tempStack = val!;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
              ),
              ElevatedButton(
                onPressed: () {
                  noteTitle = _titleController.text;
                  noteContent = _notesController.text;
                  chosenTechStack = tempStack;
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent),
                child: const Text('Save', style: TextStyle(color: Colors.black)),
              ),
            ],
          );
        },
      );
      if (noteTitle != null && noteContent != null && noteTitle!.isNotEmpty && noteContent!.isNotEmpty) {
        final session = CodingSession(
          duration: duration,
          durationMinutes: minutes,
          notes: noteContent!,
          noteTitle: noteTitle!,
          date: DateTime.now().toString().split(' ')[0],
          techStack: chosenTechStack ?? TechStack.other,
        );
        await _addCodingSession(session);
        _notesController.clear();
      }
      setState(() {
        _isTracking = false;
        _startTime = null;
        _timerSeconds = 0;
      });
    } else {
      setState(() {
        _isTracking = true;
        _startTime = DateTime.now();
        _timerSeconds = 0;
      });
      _timerController.repeat();
    }
  }

  String _getDuration(DateTime startTime) {
    final duration = DateTime.now().difference(startTime);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    return '${hours}h ${minutes}m ${seconds}s';
  }

  void _deleteSession(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Delete Session', style: TextStyle(color: Colors.redAccent)),
        content: const Text('Are you sure you want to delete this coding session? This action cannot be undone.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteCodingSession(index);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Coding Tracker',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          // Tracking Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isTracking 
                  ? [Colors.greenAccent.withOpacity(0.2), Colors.greenAccent.withOpacity(0.1)]
                  : [Colors.orangeAccent.withOpacity(0.2), Colors.orangeAccent.withOpacity(0.1)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isTracking ? Colors.greenAccent.withOpacity(0.3) : Colors.orangeAccent.withOpacity(0.3),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _isTracking ? Icons.play_circle_filled : Icons.play_circle_outline,
                  size: 48,
                  color: _isTracking ? Colors.greenAccent : Colors.orangeAccent,
                ),
                const SizedBox(height: 16),
                Text(
                  _isTracking ? 'Currently Coding' : 'Start Coding Session',
                  style: TextStyle(
                    color: _isTracking ? Colors.greenAccent : Colors.orangeAccent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_isTracking && _startTime != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _getDuration(_startTime!),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _toggleTracking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isTracking ? Colors.redAccent : Colors.greenAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isTracking ? 'Stop Session' : 'Start Session',
                      style: TextStyle(
                        color: _isTracking ? Colors.white : Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Sessions List
          Expanded(
            child: widget.sessions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.code,
                          size: 64,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No coding sessions yet',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start your first coding session',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: widget.sessions.length,
                    itemBuilder: (context, index) {
                      final session = widget.sessions[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.tealAccent.withOpacity(0.2)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(techStackIcons[session.techStack], color: Colors.tealAccent, size: 24),
                              const SizedBox(width: 4),
                            ],
                          ),
                          title: Text(
                            session.noteTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              if (session.notes.isNotEmpty) ...[
                                Text(
                                  session.notes,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                              ],
                              Row(
                                children: [
                                  Icon(
                                    Icons.timer,
                                    size: 16,
                                    color: Colors.tealAccent.withOpacity(0.7),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    session.duration,
                                    style: TextStyle(
                                      color: Colors.tealAccent.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Colors.tealAccent.withOpacity(0.7),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    session.date,
                                    style: TextStyle(
                                      color: Colors.tealAccent.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            onPressed: () => _deleteSession(index),
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
} 