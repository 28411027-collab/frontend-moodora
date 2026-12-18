part of '../home_screen.dart';

extension UpdateProfile on _HomeScreen {
  void editAccount(bool password) {
    final v = <String, dynamic>{
      if (!password) ...{'nama': user!['nama'], 'email': user!['email']},
    };
    editor(
      password ? 'Change password' : 'Edit profile',
      (_) => password
          ? [
              field(v, 'password_lama', 'Current password'),
              field(v, 'password_baru', 'New password'),
            ]
          : [
              field(v, 'nama', 'Name', max: 100),
              field(v, 'email', 'Email', max: 150),
            ],
      () async {
        await api.one(
          password ? '/profile/password' : profile,
          method: 'PUT',
          body: v,
        );
      },
    );
  }
}
