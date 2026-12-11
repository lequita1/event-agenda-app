import 'package:flutter/material.dart';
import '../models/session.dart';
import '../widgets/session_card.dart';

class AgendaScreen extends StatelessWidget {
  final List<Session> bookmarkedSessions;
  final void Function(Session session) onOpenDetail;
  final void Function(Session session) onRemoveBookmark;
  final VoidCallback onClearAll;

  const AgendaScreen({
    super.key,
    required this.bookmarkedSessions,
    required this.onOpenDetail,
    required this.onRemoveBookmark,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    if (bookmarkedSessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.event_note_outlined,
                size: 56,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              const Text(
                'Your personal agenda is empty',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Bookmark sessions from the All Sessions tab to build your schedule.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${bookmarkedSessions.length} bookmarked session${bookmarkedSessions.length == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              TextButton.icon(
                onPressed: onClearAll,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Clear all'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: bookmarkedSessions.length,
            itemBuilder: (context, index) {
              final session = bookmarkedSessions[index];
              return SessionCard(
                session: session,
                isBookmarked: true,
                onTap: () => onOpenDetail(session),
                onBookmarkToggle: () => onRemoveBookmark(session),
              );
            },
          ),
        ),
      ],
    );
  }
}