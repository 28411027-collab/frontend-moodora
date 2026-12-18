part of '../home_screen.dart';

extension CheckIn on _HomeScreen {
  void checkin({RowData? existing, RowData? selected, DateTime? date}) {
    final options = rows(moods);
    if (options.isEmpty) {
      go(6);
      return;
    }
    var choice =
        selected ??
        (existing == null ? null : moodFor(existing)) ??
        options.first;
    var day =
        date ??
        (existing == null ? DateTime.now() : DateTime.parse(existing['date']));
    double level = (existing?['intensity'] as num?)?.toDouble() ?? 3;
    final v = <String, dynamic>{'notes': existing?['notes'] ?? ''};
    editor(
      existing == null ? 'Check in' : 'Edit check-in',
      (change) => [
        Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: MoodFace(
              choice['emotion'],
              choice['emoji'],
              key: ValueKey(choice['id']),
              size: 78,
            ),
          ),
        ),
        Center(child: title(moodLabel(choice['emotion']), 22)),
        gap,
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final m in options)
              IconButton(
                tooltip: moodLabel(m['emotion']),
                onPressed: () => change(() => choice = m),
                icon: face(m, 31),
                style: IconButton.styleFrom(
                  backgroundColor: m == choice ? mist : null,
                ),
              ),
          ],
        ),
        gap,
        Text('Intensity   ${level.round()} / 5'),
        Slider(
          value: level,
          min: 1,
          max: 5,
          divisions: 4,
          onChanged: (x) => change(() => level = x),
        ),
        TextButton.icon(
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: day,
              firstDate: DateTime(1),
              lastDate: DateTime(9999),
            );
            if (d != null && mounted) change(() => day = d);
          },
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(dateLabel(iso(day))),
        ),
        field(v, 'notes', 'Add a note', optional: true, lines: 3),
      ],
      () async {
        await api.save(entries, {
          ...v,
          'date': iso(day),
          'intensity': level.round(),
          'mood_id': choice['id'],
        }, existing?['id']);
      },
      message: 'Check-in saved',
    );
  }
}
