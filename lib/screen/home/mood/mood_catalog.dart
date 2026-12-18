part of '../home_screen.dart';

extension Catalog on _HomeScreen {
  void editMood([RowData? row]) {
    final v = <String, dynamic>{
      if (row != null)
        for (final k in ['emotion', 'description', 'emoji']) k: row[k],
    };
    editor(
      row == null ? 'Add mood' : 'Edit mood',
      (_) => [
        const Text('This catalog is shared with every user.'),
        field(v, 'emotion', 'Emotion', max: 50),
        field(v, 'emoji', 'Emoji', max: 20),
        field(
          v,
          'description',
          'Description (optional)',
          optional: true,
          lines: 2,
        ),
      ],
      () async {
        await api.save(moods, v, row?['id']);
      },
    );
  }

  void addFaces() => editor(
    'Add missing expressions?',
    (_) => [
      const Text(
        'Add the missing moods from the 16 presets to the shared catalog. Existing moods stay unchanged.',
      ),
    ],
    () async {
      final current = await api.list(moods);
      for (final e in expressions) {
        if (!current.any(
          (m) => indexOfMood(m['emotion']) == indexOfMood(e.$1),
        )) {
          await api.save(moods, {
            'emotion': e.$1,
            'emoji': e.$3,
            'description': e.$1,
          });
        }
      }
    },
    label: 'Add',
  );
  Future<void> detail(String path, void Function(RowData) show) async {
    RowData? result;
    await run(() async {
      result = await api.one(path);
    }, reload: false);
    if (mounted && result != null) show(result!);
  }

  List<Widget> catalogPage() => [
    strip(
      'Shared moods',
      IconButton(onPressed: () => editMood(), icon: const Icon(Icons.add)),
    ),
    gap,
    button('Add missing expressions', Icons.auto_awesome, addFaces),
    for (final m in rows(moods))
      ListTile(
        leading: face(m),
        title: Text(moodLabel(m['emotion'])),
        subtitle: Text(m['description'] ?? ''),
        onTap: () => detail("$moods/${m['id']}", editMood),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () => erase(
            "$moods/${m['id']}",
            'Remove this mood for all users? This may affect linked entries.',
          ),
        ),
      ),
  ];
  Widget face(RowData? m, [double size = 38]) => MoodFace(
    m?['emotion'] ?? '',
    m?['emoji'] ?? '•',
    size: size,
    animate: false,
  );
}
