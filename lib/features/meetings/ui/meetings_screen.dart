import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/format.dart';
import 'package:shelfmates/core/state/load_status.dart';
import 'package:shelfmates/core/ui/state_views.dart';
import 'package:shelfmates/features/meetings/model/meeting.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';
import 'package:shelfmates/features/meetings/ui/meeting_detail_screen.dart';

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key, required this.onFindBook});

  final VoidCallback onFindBook;

  void _newMeeting(BuildContext context) {
    onFindBook();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Pick a book, then tap "Schedule meeting".')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meetings = context.watch<MeetingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Club meetings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newMeeting(context),
        icon: const Icon(Icons.add),
        label: const Text('New meeting'),
      ),
      body: switch (meetings.status) {
        LoadStatus.loading => const LoadingView(),
        LoadStatus.error => ErrorView(
            error: meetings.error ?? const NoConnectionException(),
            onRetry: meetings.load,
          ),
        LoadStatus.empty => EmptyView(
            icon: Icons.event_available,
            message:
                'No meetings yet.\nPick a book and schedule the first one.',
            actionLabel: 'Find a book',
            onAction: onFindBook,
          ),
        LoadStatus.data => RefreshIndicator(
            onRefresh: meetings.load,
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: meetings.items.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) =>
                  MeetingTile(meeting: meetings.items[index]),
            ),
          ),
      },
    );
  }
}

class MeetingTile extends StatelessWidget {
  const MeetingTile({super.key, required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _DateBadge(date: meeting.date),
      title: Text(
        meeting.bookTitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text('${formatTime(meeting.date)} · ${meeting.place}'),
      trailing: meeting.status == MeetingStatus.planned
          ? null
          : Chip(label: Text(meeting.status.label)),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => MeetingDetailScreen(meetingId: meeting.id),
        ),
      ),
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${date.toLocal().day}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colors.onSecondaryContainer,
            ),
          ),
          Text(
            monthShort(date),
            style: TextStyle(color: colors.onSecondaryContainer),
          ),
        ],
      ),
    );
  }
}
