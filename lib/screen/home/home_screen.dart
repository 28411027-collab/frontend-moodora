// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_theme.dart';
import '../../service/api_client.dart';
import '../../service/token_storage.dart';
import '../../widgets/layout.dart';
import '../../widgets/mood_face.dart';
part 'mind_corner/article_detail_screen.dart';
part 'mood/mood_checkin_screen.dart';
part '../auth/login_screen.dart';
part '../auth/register_screen.dart';
part '../../widgets/forms.dart';
part 'profile/profile_screen.dart';
part 'profile/update_profile_screen.dart';
part 'self_care/self_care_screen.dart';
part 'mood/mood_home_screen.dart';
part 'mood/mood_history_screen.dart';
part 'mood/mood_insights_screen.dart';
part 'mood/mood_catalog.dart';
part 'mind_corner/mind_corner_screen.dart';

const moods = '/moods',
    entries = '/catatan-mood',
    activities = '/self-care-activities',
    history = '/self-care-histories',
    articles = '/articles',
    profile = '/profile';

class HomeScreen extends StatefulWidget {
  final Api? client;
  const HomeScreen({super.key, this.client});
  @override
  State<HomeScreen> createState() => _HomeScreen();
}

class _HomeScreen extends State<HomeScreen> {
  late final Api api = widget.client ?? Api();
  String? category;
  int tab = 0;
  DateTime month = DateTime.now();
  String avatar = '';
  List<RowData> rows(String path) => data[path] ?? [];
  RowData? moodFor(RowData entry) =>
      rows(moods).where((m) => m['id'] == entry['mood_id']).firstOrNull;
  String nameFor(RowData entry) =>
      moodLabel(moodFor(entry)?['emotion'] ?? 'Unknown');
  void redraw(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  void go(int page) => redraw(() {
    tab = page;
  });

  bool busy = true, signup = false;
  String? problem;
  RowData? user;
  final data = <String, List<RowData>>{};
  final errors = <String, String>{};
  var authForm = GlobalKey<FormState>();
  final auth = <String, dynamic>{};
  @override
  void initState() {
    super.initState();
    boot();
  }

  @override
  void dispose() {
    api.client.close();
    super.dispose();
  }

  Future<void> boot() async {
    try {
      problem = null;

      api.token = await TokenStorage.ambil();
      if (api.token != null) await load();
    } catch (e) {
      problem = explain(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String explain(Object e) => e is ApiError
      ? englishError(e)
      : e is FormatException || e is TypeError
      ? 'Unexpected server response.'
      : 'Could not connect. Check the API address, network and device storage.';
  void toast(String text) {
    if (mounted)
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> logout() async {
    api.token = null;
    user = null;
    avatar = '';
    category = null;
    month = DateTime.now();
    data.clear();
    errors.clear();
    auth.clear();
    problem = null;
    tab = 0;
    signup = false;
    authForm = GlobalKey<FormState>();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    try {
      await TokenStorage.hapus();
    } catch (_) {
      toast('Unable to clear session. Clear app storage.');
    }
    if (mounted) setState(() {});
  }

  Future<void> load() async {
    problem = null;
    try {
      user = await api.one(profile);
      final prefs = await SharedPreferences.getInstance();
      avatar = prefs.getString('avatar.${user!["id"]}') ?? '';
      await Future.wait(
        [moods, entries, activities, history, articles].map((path) async {
          try {
            final rows = await api.list(path);
            if (path == entries)
              rows.sort((a, b) {
                final byDate = (b['date'] as String).compareTo(a['date']);
                return byDate == 0
                    ? (b['id'] as int).compareTo(a['id'])
                    : byDate;
              });
            data[path] = rows;
            if (path == articles && !rows.any((r) => r["category"] == category))
              category = null;
            errors.remove(path);
          } catch (e) {
            if (e is ApiError && e.status == 401) rethrow;
            data.remove(path);
            errors[path] = explain(e);
          }
        }),
      );
    } catch (e) {
      if (e is ApiError && [401, 404].contains(e.status)) {
        await logout();
        toast('Session expired. Sign in again.');
      } else {
        problem = explain(e);
      }
    }
  }

  Future<void> run(
    Future<void> Function() action, {
    String? success,
    bool reload = true,
  }) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
      if (success != null) toast(success);
      if (reload && api.token != null) await load();
    } catch (e) {
      if (e is ApiError && e.status == 401 && api.token != null) {
        await logout();
      }
      toast(explain(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> refresh() => run(() async {});
  Widget intro(String a, String b) => Column(
    children: [
      const SizedBox(height: 40),
      const MoodFace('Happy', '😊', size: 86),
      gap,
      title(a, 28),
      gap,
      sub(b),
    ],
  );
  Widget header() => Row(
    children: [
      TextButton(
        onPressed: () => go(0),
        child: Row(
          children: [
            title('moodora', 24),
            const SizedBox(width: 3),
            const CircleAvatar(radius: 5, backgroundColor: sun),
          ],
        ),
      ),
      const Spacer(),
      if (user != null)
        IconButton(
          tooltip: 'Profile',
          onPressed: () => go(4),
          icon: CircleAvatar(
            radius: 20,
            backgroundColor: mist,
            child: Text(
              avatar.isEmpty
                  ? (user!['nama'] as String).characters
                        .take(1)
                        .toString()
                        .toUpperCase()
                  : avatar,
              style: const TextStyle(color: ink),
            ),
          ),
        ),
    ],
  );
  Widget navigation() {
    const icons = [
      Icons.home_outlined,
      Icons.calendar_today_outlined,
      Icons.add,
      Icons.spa_outlined,
      Icons.menu_book_outlined,
    ];
    const labels = ['Home', 'Calendar', 'Check in', 'Self-care', 'Articles'];
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Row(
            children: [
              for (var i = 0; i < 5; i++)
                if (i == 2)
                  IconButton.filled(
                    tooltip: 'Check in',
                    style: IconButton.styleFrom(
                      backgroundColor: sun,
                      foregroundColor: ink,
                      minimumSize: const Size.square(51),
                    ),
                    onPressed: () => checkin(),
                    icon: const Icon(Icons.add, size: 30),
                  )
                else
                  Expanded(
                    child: InkWell(
                      onTap: () => go(i < 2 ? i : i - 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icons[i],
                              color: tab == (i < 2 ? i : i - 1) ? ink : muted,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              labels[i],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: tab == (i < 2 ? i : i - 1)
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = user != null;
    final content = problem != null
        ? <Widget>[
            title('Cannot load Moodora'),
            gap,
            Text(problem!),
            gap,
            button(
              'Retry',
              Icons.refresh,
              () => api.token == null ? run(boot, reload: false) : refresh(),
            ),
            TextButton(
              onPressed: () => run(logout, reload: false),
              child: const Text('Sign out'),
            ),
          ]
        : !active
        ? loginPage()
        : <Widget>[
            for (final e in errors.entries)
              pane([
                Text('${e.key} · ${e.value}'),
                TextButton(onPressed: refresh, child: const Text('Retry')),
              ]),
            ...[
              homePage,
              calendarPage,
              carePage,
              articlePage,
              profilePage,
              historyPage,
              catalogPage,
            ][tab](),
          ];
    return PopScope(
      canPop: !active || tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy)
          go(
            tab == 5
                ? 1
                : tab == 6
                ? 4
                : 0,
          );
      },
      child: Stack(
        children: [
          AbsorbPointer(
            absorbing: busy,
            child: Scaffold(
              bottomNavigationBar: active ? navigation() : null,
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: active ? 700 : 450),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: RefreshIndicator(
                        key: ValueKey('$active/$tab'),
                        onRefresh: active ? refresh : () async {},
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(22, 12, 22, 38),
                          children: [
                            header(),
                            const SizedBox(height: 24),
                            ...content,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (busy)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x55fffefa),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
