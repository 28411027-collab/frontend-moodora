part of '../home_screen.dart';

extension Account on _HomeScreen {
  List<Widget> profilePage() => [
    title(user!['nama']),
    sub(user!['email']),
    gap,
    Wrap(
      children: [
        for (final a in ['🌻', '🍓', '🌙', '🐥', '🐱', '🌷'])
          IconButton(
            onPressed: () async {
              final key = "avatar.${user!['id']}";
              await run(() async {
                await (await SharedPreferences.getInstance()).setString(key, a);
                avatar = a;
              }, reload: false);
            },
            icon: Text(a, style: const TextStyle(fontSize: 24)),
          ),
      ],
    ),
    divider,
    for (final action in <String, VoidCallback>{
      'Edit profile': () => editAccount(false),
      'Change password': () => editAccount(true),
      'Manage moods': () => go(6),
      'My journal': () => go(5),
      'Sign out': () => run(logout, reload: false),
    }.entries)
      ListTile(
        title: Text(action.key),
        trailing: const Icon(Icons.chevron_right),
        onTap: action.value,
      ),
    divider,
    TextButton(
      onPressed: () => erase(
        profile,
        'Your account and personal history will be permanently deleted.',
      ),
      child: const Text('Delete account', style: TextStyle(color: Colors.red)),
    ),
  ];
}
