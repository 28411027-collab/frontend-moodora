part of '../home_screen.dart';

extension Reading on _HomeScreen {
  Widget articleTile(RowData a) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      tileColor: mist,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(12),
      leading: const CircleAvatar(
        backgroundColor: sun,
        child: Icon(Icons.auto_stories_outlined, color: ink),
      ),
      title: Text(a['title']),
      subtitle: Text(a['category'] ?? 'Read'),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ArticleDetailScreen(a)),
      ),
    ),
  );
  List<Widget> articlePage() => [
    title('Mind corner'),
    gap,
    Wrap(
      spacing: 6,
      children: [
        for (final c in <String?>{
          null,
          ...rows(articles).map((a) => a['category'] as String?),
        })
          ChoiceChip(
            label: Text(c ?? 'All'),
            selected: c == category,
            onSelected: (_) => redraw(() => category = c),
          ),
      ],
    ),
    gap,
    if (rows(articles).isEmpty) sub('No articles yet.'),
    for (final a in rows(articles))
      if (category == null || category == a['category']) articleTile(a),
  ];
}
