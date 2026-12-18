part of '../home_screen.dart';

extension Today on _HomeScreen {
  List<Widget> homePage() => [
    sub(MaterialLocalizations.of(context).formatFullDate(DateTime.now())),
    gap,
    title('How are you\nfeeling today?', 35),
    const SizedBox(height: 24),
    Row(
      children: [
        for (final e in expressions.take(5))
          Expanded(
            child: InkWell(
              onTap: () {
                final match = rows(moods)
                    .where(
                      (m) => indexOfMood(m['emotion']) == indexOfMood(e.$1),
                    )
                    .firstOrNull;
                if (match == null) {
                  go(6);
                  toast('Add missing expressions to use this mood.');
                } else {
                  checkin(selected: match);
                }
              },
              child: Column(
                children: [
                  FittedBox(child: MoodFace(e.$1, e.$3)),
                  gap,
                  FittedBox(child: sub(e.$1)),
                ],
              ),
            ),
          ),
      ],
    ),
    gap,
    Center(
      child: TextButton(
        onPressed: () => checkin(),
        child: const Text('More feelings  →'),
      ),
    ),
    divider,
    strip(
      'A moment for you',
      TextButton(onPressed: () => go(2), child: const Text('See all')),
    ),
    if (rows(activities).isEmpty)
      button('Add an activity', Icons.add, addActivity),
    ...rows(activities).take(2).map(activityTile),
    divider,
    strip(
      'Mind corner',
      IconButton(onPressed: () => go(3), icon: const Icon(Icons.arrow_forward)),
    ),
    gap,
    if (rows(articles).isEmpty) sub('No articles yet.'),
    ...rows(articles).take(1).map(articleTile),
  ];
}
