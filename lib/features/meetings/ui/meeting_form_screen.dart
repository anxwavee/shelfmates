import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/core/format.dart';
import 'package:shelfmates/core/ui/error_message.dart';
import 'package:shelfmates/features/books/model/book.dart';
import 'package:shelfmates/features/meetings/model/meeting.dart';
import 'package:shelfmates/features/meetings/model/meeting_validators.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';

class MeetingFormScreen extends StatefulWidget {
  const MeetingFormScreen.create({super.key, required Book this.book})
      : meeting = null;

  const MeetingFormScreen.edit({super.key, required Meeting this.meeting})
      : book = null;

  final Book? book;
  final Meeting? meeting;

  @override
  State<MeetingFormScreen> createState() => _MeetingFormScreenState();
}

class _MeetingFormScreenState extends State<MeetingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _place;
  late final TextEditingController _note;
  late MeetingStatus _status;
  DateTime? _date;

  late final int _bookId;
  late final String _bookTitle;
  late final String? _bookAuthor;

  @override
  void initState() {
    super.initState();
    final meeting = widget.meeting;
    final book = widget.book;
    _place = TextEditingController(text: meeting?.place ?? '');
    _note = TextEditingController(text: meeting?.note ?? '');
    _status = meeting?.status ?? MeetingStatus.planned;
    _date = meeting?.date.toLocal();
    _bookId = meeting?.bookId ?? book?.id ?? 0;
    _bookTitle = meeting?.bookTitle ?? book?.title ?? '';
    _bookAuthor = meeting?.bookAuthor ?? book?.authorNames;
  }

  @override
  void dispose() {
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final initial = _date ?? now.add(const Duration(days: 7));
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final picked =
        DateTime(day.year, day.month, day.day, time.hour, time.minute);
    setState(() => _date = picked);
    field.didChange(picked);
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    final date = _date;
    if (form == null || !form.validate() || date == null) return;
    final note = _note.text.trim();
    final meeting = Meeting(
      id: widget.meeting?.id ?? '',
      bookId: _bookId,
      bookTitle: _bookTitle,
      bookAuthor: _bookAuthor,
      date: date,
      place: _place.text.trim(),
      note: note.isEmpty ? null : note,
      status: _status,
    );
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final error = await context.read<MeetingsNotifier>().save(meeting);
    if (error == null) {
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Meeting saved')));
    } else {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.meeting != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit meeting' : 'New meeting')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(_bookTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (isEdit) ...[
              _StatusPicker(
                value: _status,
                onChanged: (status) => setState(() => _status = status),
              ),
              const SizedBox(height: 16),
            ],
            _DateField(
              date: _date,
              validator: (_) => validateMeetingDate(
                _date,
                status: _status,
                now: DateTime.now(),
              ),
              onPick: _pickDate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _place,
              decoration: const InputDecoration(labelText: 'Place'),
              textInputAction: TextInputAction.next,
              validator: validatePlace,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Which chapters to read, what to bring…',
              ),
              maxLines: 3,
              validator: validateNote,
            ),
            const SizedBox(height: 24),
            _SaveButton(onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class _StatusPicker extends StatelessWidget {
  const _StatusPicker({required this.value, required this.onChanged});

  final MeetingStatus value;
  final ValueChanged<MeetingStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<MeetingStatus>(
      segments: [
        for (final status in MeetingStatus.values)
          ButtonSegment(value: status, label: Text(status.label)),
      ],
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.validator,
    required this.onPick,
  });

  final DateTime? date;
  final FormFieldValidator<DateTime> validator;
  final void Function(FormFieldState<DateTime> field) onPick;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: date,
      validator: validator,
      builder: (field) {
        final value = date;
        return InkWell(
          onTap: () => onPick(field),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Date and time',
              errorText: field.errorText,
              suffixIcon: const Icon(Icons.calendar_month),
            ),
            child: Text(value == null ? 'Tap to pick' : formatDateTime(value)),
          ),
        );
      },
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isSaving = context.select<MeetingsNotifier, bool>((m) => m.isSaving);
    return FilledButton(
      onPressed: isSaving ? null : onPressed,
      child: isSaving
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save'),
    );
  }
}
