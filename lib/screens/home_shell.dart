import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/mock_sessions.dart';
import '../models/session.dart';
import 'agenda_screens.dart';
import 'session_detail_screen.dart';
import 'session_screens.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const String _storageKey = 'bookmarked_session_ids';

  int _currentIndex = 0;
  Set<String> _bookmarkedIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_storageKey) ?? [];
    final validIds = mockSessions.map((s) => s.id).toSet();

    if (mounted) {
      setState(() {
        _bookmarkedIds = saved.where(validIds.contains).toSet();
        _isLoading = false;
      });
    }
  }

  Future<void> _saveBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, _bookmarkedIds.toList());
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<bool> _toggleBookmark(Session session) async {
    final isCurrentlyBookmarked = _bookmarkedIds.contains(session.id);

    if (isCurrentlyBookmarked) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Remove bookmark?'),
          content: Text(
            'Remove "${session.title}" from your personal agenda?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove'),
            ),
          ],
        ),
      );

      if (confirmed != true) {
        _showFeedback('Removal cancelled.');
        return true;
      }

      setState(() => _bookmarkedIds.remove(session.id));
      await _saveBookmarks();
      _showFeedback('Removed from My Agenda.');
      return false;
    } else {
      setState(() => _bookmarkedIds.add(session.id));
      await _saveBookmarks();
      _showFeedback('Added to My Agenda.');
      return true;
    }
  }

  Future<void> _clearAllBookmarks() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear personal agenda?'),
        content: const Text(
          'This will remove all bookmarked sessions from your agenda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      _showFeedback('Clear agenda cancelled.');
      return;
    }

    setState(() => _bookmarkedIds.clear());
    await _saveBookmarks();
    _showFeedback('Personal agenda cleared.');
  }

  void _openDetail(Session session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SessionDetailScreen(
          session: session,
          isBookmarked: _bookmarkedIds.contains(session.id),
          onToggleBookmark: _toggleBookmark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkedSessions = mockSessions
        .where((s) => _bookmarkedIds.contains(s.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? 'Event Sessions' : 'My Agenda'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _currentIndex == 0
              ? SessionsScreen(
                  sessions: mockSessions,
                  bookmarkedIds: _bookmarkedIds,
                  onOpenDetail: _openDetail,
                  onToggleBookmark: _toggleBookmark,
                )
              : AgendaScreen(
                  bookmarkedSessions: bookmarkedSessions,
                  onOpenDetail: _openDetail,
                  onRemoveBookmark: _toggleBookmark,
                  onClearAll: _clearAllBookmarks,
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'All Sessions',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _bookmarkedIds.isNotEmpty,
              label: Text('${_bookmarkedIds.length}'),
              child: const Icon(Icons.bookmark_outline),
            ),
            selectedIcon: Badge(
              isLabelVisible: _bookmarkedIds.isNotEmpty,
              label: Text('${_bookmarkedIds.length}'),
              child: const Icon(Icons.bookmark),
            ),
            label: 'My Agenda',
          ),
        ],
      ),
    );
  }
}