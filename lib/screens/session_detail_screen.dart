import 'package:flutter/material.dart';
import '../models/session.dart';

class SessionDetailScreen extends StatelessWidget {
  final Session session;
  final bool isBookmarked;
  final Future<bool> Function(Session session) onToggleBookmark;

  const SessionDetailScreen({
    super.key,
    required this.session,
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return StatefulBuilder(
      builder: (context, setLocalState) {
        bool bookmarked = isBookmarked;

        return _SessionDetailBody(
          session: session,
          initialBookmarked: bookmarked,
          onToggleBookmark: onToggleBookmark,
          colors: colors,
        );
      },
    );
  }
}

class _SessionDetailBody extends StatefulWidget {
  final Session session;
  final bool initialBookmarked;
  final Future<bool> Function(Session session) onToggleBookmark;
  final ColorScheme colors;

  const _SessionDetailBody({
    required this.session,
    required this.initialBookmarked,
    required this.onToggleBookmark,
    required this.colors,
  });

  @override
  State<_SessionDetailBody> createState() => _SessionDetailBodyState();
}

class _SessionDetailBodyState extends State<_SessionDetailBody> {
  late bool _bookmarked;

  @override
  void initState() {
    super.initState();
    _bookmarked = widget.initialBookmarked;
  }

  Future<void> _handleToggle() async {
    final updatedState = await widget.onToggleBookmark(widget.session);
    if (mounted) {
      setState(() => _bookmarked = updatedState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(s.track)),
            const SizedBox(height: 12),
            Text(
              s.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _InfoRow(icon: Icons.person_outline, label: s.speaker),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.access_time, label: s.timeSlot),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.location_on_outlined, label: s.room),
            const Divider(height: 32),
            Text(
              'About this session',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              s.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _handleToggle,
                icon: Icon(
                  _bookmarked ? Icons.bookmark_remove : Icons.bookmark_add,
                ),
                label: Text(
                  _bookmarked ? 'Remove from My Agenda' : 'Bookmark Session',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
      ],
    );
  }
}