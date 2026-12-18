part of '../home/home_screen.dart';

// Registration shares the login form and calls the existing API.
extension AccountForm on _HomeScreen {
  void switchAuth() => redraw(() {
    signup = !signup;
    auth.clear();
    authForm = GlobalKey<FormState>();
  });
  void authenticate() {
    if (!authForm.currentState!.validate()) return;
    authForm.currentState!.save();
    run(() async {
      if (signup) {
        if (auth['confirm'] != auth['password'])
          throw ApiError(400, 'Passwords do not match.');
        auth.remove('confirm');
        await api.register(Map.of(auth));
        signup = false;
        authForm = GlobalKey<FormState>();
        auth.clear();
        toast('Account created. Sign in to continue.');
        return;
      }
      await api.login({'email': auth['email'], 'password': auth['password']});
      try {
        await TokenStorage.simpan(api.token!);
      } catch (_) {
        api.token = null;
        rethrow;
      }
      auth.clear();
      tab = 0;
    });
  }
}
