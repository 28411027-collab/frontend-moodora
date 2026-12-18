part of '../home/home_screen.dart';

extension Login on _HomeScreen {
  List<Widget> loginPage() => [
    intro(
      signup ? 'Create your account' : 'Welcome back',
      'A little space to understand yourself.',
    ),
    Form(
      key: authForm,
      autovalidateMode: AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          gap,
          const SizedBox(height: 12),
          if (signup) field(auth, 'nama', 'Name', max: 100),
          field(auth, 'email', 'Email', max: 150),
          field(auth, 'password', 'Password'),
          if (signup) field(auth, 'confirm', 'Confirm password'),
          const SizedBox(height: 12),
          button(
            signup ? 'Sign up' : 'Sign in',
            Icons.arrow_forward_rounded,
            authenticate,
          ),
          TextButton(
            onPressed: switchAuth,
            child: Text(
              signup ? 'Already registered? Sign in' : 'New here? Sign up',
            ),
          ),
        ],
      ),
    ),
  ];
}
