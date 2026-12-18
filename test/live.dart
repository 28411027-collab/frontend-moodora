// Only for an empty, disposable test database with one test article.
import '../lib/service/api_client.dart';

void check(bool value, String message) {
  if (!value) throw StateError(message);
  print('OK $message');
}

Future<void> main() async {
  if (!const bool.fromEnvironment('DISPOSABLE_TEST_DB'))
    throw StateError('Gunakan database sementara. Lihat README.');
  final a = Api(url: 'http://127.0.0.1:18080/api');
  final nonce = DateTime.now().microsecondsSinceEpoch;
  final credentials = {
    'email': 'test$nonce@example.invalid',
    'password': 'Test-$nonce',
  };
  try {
    final user = await a.register({'nama': 'Tes', ...credentials});
    await a.login(credentials);
    check(
      (await a.one('/profile'))['id'] == user['id'],
      'register login profile',
    );
    await a.one(
      '/profile',
      method: 'PUT',
      body: {'nama': 'Baru', 'email': credentials['email']},
    );
    check((await a.one('/profile'))['nama'] == 'Baru', 'profile update');
    await a.one(
      '/profile/password',
      method: 'PUT',
      body: {
        'password_lama': credentials['password'],
        'password_baru': 'New-$nonce',
      },
    );
    a.token = null;
    try {
      await a.one('/profile');
      throw StateError('logout');
    } on ApiError catch (e) {
      check(e.status == 401, 'local logout');
    }
    await a.login({...credentials, 'password': 'New-$nonce'});
    final m = await a.save('/moods', {'emotion': 'Calm', 'emoji': '🌻'});
    final mid = m['id'];
    await a.save('/moods', {
      'emotion': 'Tenang',
      'emoji': '😌',
      'description': 'Lega',
    }, mid);
    check(
      (await a.one('/moods/$mid'))['emotion'] == 'Tenang' &&
          (await a.list('/moods')).isNotEmpty,
      'mood create list detail edit',
    );
    final values = {
      'mood_id': mid,
      'intensity': 3,
      'date': '2026-12-17',
      'notes': 'Sore',
    };
    final note = await a.save('/catatan-mood', values);
    final id = note['id'];
    await a.save('/catatan-mood', {
      ...values,
      'intensity': 5,
      'notes': 'Sudah lega',
    }, id);
    check(
      (await a.one('/catatan-mood/$id'))['intensity'] == 5 &&
          (await a.list('/catatan-mood')).first['notes'] == 'Sudah lega',
      'catatan create edit detail list',
    );
    final act = await a.save('/self-care-activities', {
      'activity_title': 'Jeda',
      'category': 'Santai',
      'duration': 5,
    });
    final aid = act['id'];
    check(
      (await a.one('/self-care-activities/$aid'))['duration'] == 5 &&
          (await a.list('/self-care-activities')).isNotEmpty,
      'activities create detail list',
    );
    final h = await a.save('/self-care-histories', {
      'activity_id': aid,
      'status': 'completed',
    });
    check(
      (await a.list('/self-care-histories')).first['activity']['id'] == aid,
      'history create list',
    );
    await a.remove("/self-care-histories/${h['id']}");
    await a.remove('/catatan-mood/$id');
    await a.remove('/moods/$mid');
    for (final path in ['/moods', '/catatan-mood', '/self-care-histories']) {
      check((await a.list(path)).isEmpty, 'delete $path');
    }
    check(
      (await a.list('/articles')).first['content'] == 'Isi tes',
      'article list content',
    );
    await a.remove('/profile');
    try {
      await a.one('/profile');
      throw StateError('delete');
    } on ApiError catch (e) {
      check(e.status == 404, 'account delete');
    }
  } finally {
    a.client.close();
  }
}
