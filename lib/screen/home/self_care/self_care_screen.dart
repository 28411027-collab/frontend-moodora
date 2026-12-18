part of '../home_screen.dart';

extension Care on _HomeScreen {
  void addActivity() {
    final v = <String, dynamic>{};
    editor(
      'Add activity',
      (_) => [
        const Text('Activities are shared with all users.'),
        field(v, 'activity_title', 'Activity name', max: 150),
        field(v, 'category', 'Category', max: 50),
        field(v, 'duration', 'Duration in minutes'),
        field(
          v,
          'description',
          'Description (optional)',
          optional: true,
          lines: 3,
        ),
        field(v, 'image', 'HTTPS image URL (optional)', optional: true),
      ],
      () async {
        if (v['image'] != '' && !validImage(v['image']))
          throw ApiError(400, 'Enter a valid HTTPS image URL.');
        await api.save(activities, v);
      },
    );
  }

  Widget activityTile(RowData a) {
    final done = rows(history)
        .where(
          (h) =>
              h['activity_id'] == a['id'] &&
              h['status'] == 'completed' &&
              DateUtils.isSameDay(
                DateTime.tryParse(h['completed_date'] ?? '')?.toLocal(),
                DateTime.now(),
              ),
        )
        .firstOrNull;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        backgroundColor: Color(0xffdfedce),
        child: Icon(Icons.spa_outlined, color: ink),
      ),
      title: Text(a['activity_title']),
      subtitle: Text("${a['category']} · ${a['duration']} min"),
      onTap: () => detail("$activities/${a['id']}", (r) {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            scrollable: true,
            title: Text(r['activity_title']),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validImage(r['image']))
                  Image.network(r['image'], errorBuilder: (_, e, s) => gap),
                Text(r['description'] ?? r['category']),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }),
      trailing: IconButton(
        tooltip: done == null ? 'Mark complete' : 'Undo completion',
        onPressed: () {
          if (done != null) {
            erase("$history/${done['id']}", 'Undo this completion?');
            return;
          }
          run(() async {
            await api.save(history, {
              'activity_id': a['id'],
              'status': 'completed',
            });
          }, success: 'Activity completed');
        },
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: Icon(
            done == null ? Icons.circle_outlined : Icons.check_circle,
            key: ValueKey(done != null),
            color: done == null ? muted : Colors.green,
          ),
        ),
      ),
    );
  }

  List<Widget> carePage() => [
    title('Self-care'),
    gap,
    strip(
      'Today',
      IconButton(
        tooltip: 'Add activity',
        icon: const Icon(Icons.add),
        onPressed: addActivity,
      ),
    ),
    if (rows(activities).isEmpty) sub('Add an activity to get started.'),
    ...rows(activities).map(activityTile),
    divider,
    strip('History'),
    if (rows(history).isEmpty) sub('Completed activities will appear here.'),
    for (final h in rows(history))
      ListTile(
        title: Text(h['activity']?['activity_title'] ?? 'Activity'),
        subtitle: Text(
          h['completed_date'] == null ? '' : dateLabel(h['completed_date']),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () =>
              erase("$history/${h['id']}", 'Remove this history record?'),
        ),
      ),
  ];
}
