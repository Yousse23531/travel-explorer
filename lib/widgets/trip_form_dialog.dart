// ============================================================
// widgets/trip_form_dialog.dart : plan a trip (dates + notes) (PE-01)
// ============================================================
import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/trip.dart';

class TripFormDialog extends StatefulWidget {
  final Country country;

  const TripFormDialog({super.key, required this.country});

  @override
  State<TripFormDialog> createState() => _TripFormDialogState();
}

class _TripFormDialogState extends State<TripFormDialog> {
  final _notesController = TextEditingController();
  DateTimeRange? _range;

  // ---------- Free the controller ----------
  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  // ---------- Pick the travel dates ----------
  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  // ---------- Build the Trip and return it to the caller ----------
  void _save() {
    final range = _range;
    if (range == null) return;
    final trip = Trip(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      countryCode: widget.country.code,
      countryName: widget.country.name,
      start: range.start,
      end: range.end,
      notes: _notesController.text.trim(),
    );
    Navigator.pop(context, trip);
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Plan a trip to ${widget.country.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton.icon(
            onPressed: _pickDates,
            icon: const Icon(Icons.date_range),
            label: Text(_range == null
                ? 'Choose dates'
                : '${Trip.formatDate(_range!.start)} → ${Trip.formatDate(_range!.end)}'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        // Disabled until dates are chosen.
        FilledButton(
          onPressed: _range == null ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
