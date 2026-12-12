import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/format.dart';
import 'package:shelfmates/core/ui/confirm_dialog.dart';
import 'package:shelfmates/core/ui/error_message.dart';
import 'package:shelfmates/core/ui/state_views.dart';
import 'package:shelfmates/features/meetings/model/meeting.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';
import 'package:shelfmates/features/meetings/ui/meeting_form_screen.dart';

class MeetingDetailScreen extends StatelessWidget {
  const MeetingDetailScreen({super.key, required this.meetingId});

  final String meetingId;

  Future<void> _delete(BuildContext context, Meeting meeting) async {
    final meetings = context.read<MeetingsNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await confirmAction(
      context,
      title: 'Delete this meeting?',
      message: '"${meeting.bookTitle}" on ${formatDateTime(meeting.date)} '
          'will be removed for everyone.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    final error = await meetings.delete(meeting.id);
    if (error == null || error is NotFoundException) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content:
              Text(error == null ? 'Meeting deleted' : errorMessage(error)),
        ),
      );
    } else {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final meeting = context.select<MeetingsNotifier, Meeting?>(
      (m) => m.byId(meetingId),
    );
    final isDeleting = context.select<MeetingsNotifier, bool>(
      (m) => m.deleting.contains(meetingId),
    );
    if (meeting == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: const NotFoundException(),
          onRetry: () => context.read<MeetingsNotifier>().load(),
          onBack: () => Navigator.pop(context),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meeting'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: isDeleting
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            MeetingFormScreen.edit(meeting: meeting),
                      ),
                    ),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: isDeleting ? null : () => _delete(context, meeting),
          ),
        ],
      ),
      body: _MeetingInfo(meeting: meeting, isDeleting: isDeleting),
    );
  }
}

class _MeetingInfo extends StatelessWidget {
  const _MeetingInfo({required this.meeting, required this.isDeleting});

  final Meeting meeting;
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final note = meeting.note;
    final author = meeting.bookAuthor;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isDeleting) const LinearProgressIndicator(),
        Text(meeting.bookTitle, style: text.headlineSmall),
        if (author != null) Text(author, style: text.titleMedium),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.event),
          title: Text(formatDateTime(meeting.date)),
          subtitle: Text(meeting.status.label),
        ),
        ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(meeting.place),
        ),
        if (note != null && note.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.notes),
            title: Text(note),
          ),
      ],
    );
  }
}
