part of '../home_screen.dart';

extension Insights on _HomeScreen {
  List<Widget> calendarPage() {
    final first = DateTime(month.year, month.month);
    final offset = first.weekday - 1;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final byDay = <int, List<RowData>>{};
    final counts = <String, int>{};
    var total = 0;
    for (final e in rows(entries)) {
      final d = DateTime.parse(e['date']);
      if (d.month != month.month || d.year != month.year) continue;
      (byDay[d.day] ??= []).add(e);
      counts.update(nameFor(e), (x) => x + 1, ifAbsent: () => 1);
      total++;
    }
    void shift(int n) =>
        redraw(() => month = DateTime(month.year, month.month + n));
    final stats = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      title('Mood calendar'),
      gap,
      strip(
        MaterialLocalizations.of(context).formatMonthYear(month),
        Row(
          children: [
            IconButton(
              onPressed: () => shift(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              onPressed: () => shift(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
      Row(
        children: [
          for (final w in 'MTWTFSS'.split(''))
            Expanded(child: Center(child: sub(w))),
        ],
      ),
      gap,
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: days + offset,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisExtent: 58,
        ),
        itemBuilder: (_, i) {
          final n = i - offset + 1;
          if (n < 1) return const SizedBox.shrink();
          final d = DateTime(month.year, month.month, n);
          final items = byDay[n] ?? <RowData>[];
          return InkWell(
            onTap: () {
              if (items.isEmpty) {
                checkin(date: d);
                return;
              }
              showModalBottomSheet<void>(
                context: context,
                builder: (ctx) => SafeArea(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(22),
                    children: [
                      strip(
                        dateLabel(iso(d)),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            checkin(date: d);
                          },
                          icon: const Icon(Icons.add),
                        ),
                      ),
                      for (final e in items)
                        ListTile(
                          leading: face(moodFor(e)),
                          title: Text(nameFor(e)),
                          subtitle: Text(e['notes'] ?? ''),
                          onTap: () {
                            Navigator.pop(ctx);
                            checkin(existing: e);
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
            child: Column(
              children: [
                Text(
                  '$n',
                  style: TextStyle(
                    fontWeight: DateUtils.isSameDay(d, DateTime.now())
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                if (items.isNotEmpty) face(moodFor(items.first), 29),
              ],
            ),
          );
        },
      ),
      divider,
      strip(
        '$total check-ins',
        TextButton(onPressed: () => go(5), child: const Text('My journal')),
      ),
      if (total == 0) sub('Tap a date to add a check-in.'),
      for (final s in stats)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Expanded(child: Text(s.key)),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 450),
                  tween: Tween(begin: 0.0, end: s.value / total),
                  builder: (_, x, child) => LinearProgressIndicator(
                    value: x,
                    color: sun,
                    backgroundColor: mist,
                    minHeight: 10,
                  ),
                ),
              ),
              Text('   ${s.value}'),
            ],
          ),
        ),
    ];
  }
}
