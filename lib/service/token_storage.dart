import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan dan mengelola token autentikasi.
class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _key = 'auth_token';

  // Menyimpan token setelah login berhasil.
  static Future<void> simpan(String token) {
    return _storage.write(key: _key, value: token);
  }

  // Mengambil token yang tersimpan.
  static Future<String?> ambil() {
    return _storage.read(key: _key);
  }

  // Menghapus token ketika logout.
  static Future<void> hapus() {
    return _storage.delete(key: _key);
  }
}
