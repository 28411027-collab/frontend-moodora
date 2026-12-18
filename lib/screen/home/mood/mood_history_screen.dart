part of '../home_screen.dart';

extension Journal on _HomeScreen {
  Widget entryTile(RowData e) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: face(moodFor(e)),
    title: Text(nameFor(e)),
    subtitle: Text("${dateLabel(e['date'])} · ${e['intensity']}/5"),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => detail("$entries/${e['id']}", (r) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(nameFor(r)),
          content: Text(
            "${dateLabel(r['date'])} · ${r['intensity']}/5\n\n${r['notes'] ?? ''}",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                erase("$entries/${r['id']}", 'Delete this check-in?');
              },
              child: const Text('Delete'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                checkin(existing: r);
              },
              child: const Text('Edit'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }),
  );
  List<Widget> historyPage() => [
    title('Your journal'),
    gap,
    if (rows(entries).isEmpty) sub('Your check-ins will appear here.'),
    ...rows(entries).map(entryTile),
  ];
}
