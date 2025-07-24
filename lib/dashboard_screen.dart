import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'diary_screen.dart';
import 'weather_screen.dart';
import 'coding_tracker_screen.dart';
import 'login_screen.dart';
import 'models.dart';

class DashboardScreen extends StatefulWidget {
  final String username;
  final String email;
  const DashboardScreen({super.key, required this.username, required this.email});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  List<DiaryEntry> _diaryEntries = [];
  List<CodingSession> _sessions = [];
  String? _uid;

  @override
  void initState() {
    super.initState();
    _initUserAndLoad();
  }

  Future<void> _initUserAndLoad() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() { _uid = user.uid; });
      await _loadDiaryEntries();
      await _loadCodingSessions();
    }
  }

  Future<void> _loadDiaryEntries() async {
    if (_uid == null) return;
    final snapshot = await FirebaseFirestore.instance.collection('users').doc(_uid).collection('diary').get();
    setState(() {
      _diaryEntries = snapshot.docs.map((doc) => DiaryEntry.fromJson(doc.data())).toList();
    });
  }

  Future<void> _saveDiaryEntries() async {
    if (_uid == null) return;
    final ref = FirebaseFirestore.instance.collection('users').doc(_uid).collection('diary');
    // Clear and re-add all
    final batch = FirebaseFirestore.instance.batch();
    final docs = await ref.get();
    for (var doc in docs.docs) {
      batch.delete(doc.reference);
    }
    for (var entry in _diaryEntries) {
      batch.set(ref.doc(), entry.toJson());
    }
    await batch.commit();
  }

  Future<void> _loadCodingSessions() async {
    if (_uid == null) return;
    final snapshot = await FirebaseFirestore.instance.collection('users').doc(_uid).collection('coding_sessions').get();
    setState(() {
      _sessions = snapshot.docs.map((doc) => CodingSession.fromJson(doc.data())).toList();
    });
  }

  Future<void> _saveCodingSessions() async {
    if (_uid == null) return;
    final ref = FirebaseFirestore.instance.collection('users').doc(_uid).collection('coding_sessions');
    // Clear and re-add all
    final batch = FirebaseFirestore.instance.batch();
    final docs = await ref.get();
    for (var doc in docs.docs) {
      batch.delete(doc.reference);
    }
    for (var session in _sessions) {
      batch.set(ref.doc(), session.toJson());
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      HomeScreen(username: widget.username, sessions: _sessions, diaryEntries: _diaryEntries),
      DiaryScreen(diaryEntries: _diaryEntries, onEntryAdded: (entry) async {
        setState(() {
          _diaryEntries.add(entry);
        });
        await _saveDiaryEntries();
        await _loadDiaryEntries();
      }, username: widget.username),
      const WeatherScreen(),
      CodingTrackerScreen(
        username: widget.username,
        sessions: _sessions,
        onSessionAdded: (session) async {
          setState(() {
            _sessions.add(session);
          });
          await _saveCodingSessions();
          await _loadCodingSessions();
        },
      ),
    ];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0A0A), Color(0xFF1A1A1A), Color(0xFF0A0A0A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.6,
                          child: Text(
                            widget.username.contains('@') ? widget.email : widget.username,
                            style: const TextStyle(
                              color: Colors.tealAccent,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.tealAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.tealAccent,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          onPressed: () => _showLogoutConfirmation(),
                          icon: const Icon(Icons.logout, color: Colors.redAccent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(child: _screens[_selectedIndex]),
              // Bottom Navigation
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: _selectedIndex,
                  onTap: (index) => setState(() => _selectedIndex = index),
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  selectedItemColor: Colors.tealAccent,
                  unselectedItemColor: Colors.white.withOpacity(0.5),
                  elevation: 0,
                  items: const [
                    BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analytics'),
                    BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Diary'),
                    BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Weather'),
                    BottomNavigationBarItem(icon: Icon(Icons.code), label: 'Coding'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
} 