import 'package:flutter/material.dart';
import '../models/session.dart';
import '../widgets/session_card.dart';

class SessionsScreen extends StatefulWidget {
  final List<Session> sessions;
  final Set<String> bookmarkedIds;
  final void Function(Session session) onOpenDetail;
  final void Function(Session session) onToggleBookmark;

  const SessionsScreen({
    super.key,
    required this.sessions,
    required this.bookmarkedIds,
    required this.onOpenDetail,
    required this.onToggleBookmark,
  });

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedTrack = 'All';
  String _query = '';
  String? _inputError;

  static final RegExp _validQueryPattern = RegExp(r'^[a-zA-Z0-9\s\-]*$');

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    final trimmed = value.trim();
    if (trimmed.isNotEmpty && !_validQueryPattern.hasMatch(trimmed)) {
      setState(() {
        _inputError = 'Use letters, numbers, or spaces only.';
      });
      return;
    }

    setState(() {
      _inputError = null;
      _query = trimmed.toLowerCase();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
      _inputError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tracks = [
      'All',
      ...{for (final s in widget.sessions) s.track},
    ];

    final filtered = widget.sessions.where((s) {
      final matchesTrack =
          _selectedTrack == 'All' || s.track == _selectedTrack;
      final matchesQuery = _query.isEmpty ||
          s.title.toLowerCase().contains(_query) ||
          s.speaker.toLowerCase().contains(_query) ||
          s.room.toLowerCase().contains(_query);
      return matchesTrack && matchesQuery;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search by title, speaker, or room...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: _clearSearch,
                    )
                  : null,
              errorText: _inputError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: tracks.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final track = tracks[index];
              return ChoiceChip(
                label: Text(track),
                selected: _selectedTrack == track,
                onSelected: (_) => setState(() => _selectedTrack = track),
              );
            },
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off, size: 48),
                        const SizedBox(height: 12),
                        const Text(
                          'No matching sessions found.',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            _clearSearch();
                            setState(() => _selectedTrack = 'All');
                          },
                          child: const Text('Reset filters'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final session = filtered[index];
                    return SessionCard(
                      session: session,
                      isBookmarked: widget.bookmarkedIds.contains(session.id),
                      onTap: () => widget.onOpenDetail(session),
                      onBookmarkToggle: () => widget.onToggleBookmark(session),
                    );
                  },
                ),
        ),
      ],
    );
  }
}