import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';

class DiaryScreen extends StatefulWidget {
  final List<DiaryEntry> diaryEntries;
  final void Function(DiaryEntry) onEntryAdded;
  final String? username;

  const DiaryScreen({super.key, required this.diaryEntries, required this.onEntryAdded, this.username});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final TextEditingController _diaryController = TextEditingController();
  String? _uid;

  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser?.uid;
  }

  Future<void> _addDiaryEntry(DiaryEntry entry) async {
    if (_uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(_uid).collection('diary').add(entry.toJson());
    widget.onEntryAdded(entry);
  }

  Future<void> _deleteDiaryEntry(int index) async {
    if (_uid == null) return;
    final snapshot = await FirebaseFirestore.instance.collection('users').doc(_uid).collection('diary').get();
    if (snapshot.docs.length > index) {
      await snapshot.docs[index].reference.delete();
      setState(() {
        widget.diaryEntries.removeAt(index);
      });
    }
  }

  void _showAddEntryDialog() {
    final TextEditingController _titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('New Diary Entry', style: TextStyle(color: Colors.tealAccent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Title',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _diaryController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'What\'s on your mind?',
                labelStyle: TextStyle(color: Colors.white70),
              ),
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_diaryController.text.isNotEmpty && _titleController.text.isNotEmpty) {
                final entry = DiaryEntry(
                  title: _titleController.text,
                  content: _diaryController.text,
                  date: DateTime.now().toString().split(' ')[0],
                );
                await _addDiaryEntry(entry);
                _diaryController.clear();
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent),
            child: const Text('Save', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _deleteEntry(int index) {

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text('Delete Entry', style: TextStyle(color: Colors.redAccent)),
        content: const Text('Are you sure you want to delete this diary entry? This action cannot be undone.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteDiaryEntry(index);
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Diary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: _showAddEntryDialog,
                    icon: const Icon(Icons.add, color: Colors.tealAccent, size: 28),
                  ),
                  IconButton(
                    onPressed: () async {
                      if (_uid == null) return;
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: const Color(0xFF1A1A1A),
                          title: const Text('Delete All Entries', style: TextStyle(color: Colors.redAccent)),
                          content: const Text('Are you sure you want to delete all diary entries? This action cannot be undone.', style: TextStyle(color: Colors.white70)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                              child: const Text('Delete All', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                      if (confirm != true) return;
                      final snapshot = await FirebaseFirestore.instance.collection('users').doc(_uid).collection('diary').get();
                      for (var doc in snapshot.docs) {
                        await doc.reference.delete();
                      }
                      setState(() {
                        widget.diaryEntries.clear();
                      });
                    },
                    icon: const Icon(Icons.delete_sweep, color: Colors.redAccent, size: 28),
                    tooltip: 'Clear All',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: widget.diaryEntries.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.book_outlined,
                          size: 64,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No diary entries yet',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap + to add your first entry',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: widget.diaryEntries.length,
                    itemBuilder: (context, index) {
                      final entry = widget.diaryEntries[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.tealAccent.withOpacity(0.2)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            entry.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              Text(
                                entry.content,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                entry.date,
                                style: TextStyle(
                                  color: Colors.tealAccent.withOpacity(0.7),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => _deleteEntry(index),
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