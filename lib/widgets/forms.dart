part of '../screen/home/home_screen.dart';

Widget field(
  RowData values,
  String key,
  String label, {
  bool optional = false,
  int? max,
  int lines = 1,
}) {
  final secret = key.startsWith('password') || key == 'confirm';
  final numeric = key == 'duration';
  final email = key == 'email';
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextFormField(
      initialValue: values[key]?.toString(),
      obscureText: secret,
      autocorrect: !secret,
      enableSuggestions: !secret,
      maxLength: max,
      maxLines: lines,
      keyboardType: numeric
          ? TextInputType.number
          : email
          ? TextInputType.emailAddress
          : null,
      decoration: InputDecoration(labelText: label, counterText: ''),
      validator: (raw) {
        final s = (raw ?? '').trim();
        if (s.isEmpty && !optional) return 'Enter $label';
        if (email && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s))
          return 'Enter a valid email';
        if (secret && (raw ?? '').length < 6) return 'At least 6 characters';
        if (numeric &&
            ((int.tryParse(s) ?? 0) < 1 || int.parse(s) > 2147483647))
          return 'Enter a positive whole number';
        return null;
      },
      onSaved: (s) => values[key] = numeric
          ? int.parse(s!.trim())
          : secret
          ? s
          : s!.trim(),
    ),
  );
}

extension Editors on _HomeScreen {
  Future<void> editor(
    String title,
    List<Widget> Function(StateSetter) fields,
    Future<void> Function() submit, {
    String label = 'Save',
    String? message = 'Changes saved',
    bool destructive = false,
    bool removeAccount = false,
  }) async {
    final key = GlobalKey<FormState>();
    bool saving = false;
    String? error;
    final result = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) => PopScope(
          canPop: !saving,
          child: AlertDialog(
            title: Text(title),
            scrollable: true,
            content: SizedBox(
              width: 430,
              child: AbsorbPointer(
                absorbing: saving,
                child: Form(
                  key: key,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...fields(change),
                      if (error != null)
                        Text(error!, style: const TextStyle(color: Colors.red)),
                      if (saving) const LinearProgressIndicator(),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: destructive
                    ? FilledButton.styleFrom(
                        backgroundColor: Colors.red.shade800,
                        foregroundColor: Colors.white,
                      )
                    : null,
                onPressed: saving
                    ? null
                    : () async {
                        if (!key.currentState!.validate()) return;
                        key.currentState!.save();
                        change(() {
                          saving = true;
                          error = null;
                        });
                        try {
                          await submit();
                          if (ctx.mounted) Navigator.pop(ctx, 1);
                        } catch (e) {
                          if (!ctx.mounted) return;
                          if (e is ApiError && e.status == 401) {
                            Navigator.pop(ctx, 2);
                            return;
                          }
                          change(() {
                            saving = false;
                            error = explain(e);
                          });
                        }
                      },
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result == 2 || removeAccount) {
      await logout();
      toast(result == 2 ? 'Please sign in again.' : 'Account deleted.');
      return;
    }
    if (message != null) toast(message);
    await refresh();
  }

  Future<void> erase(String path, String text) => editor(
    'Delete permanently?',
    (_) => [Text(text)],
    () => api.remove(path),
    label: path == profile ? 'Delete account' : 'Delete',
    message: 'Deleted',
    destructive: true,
    removeAccount: path == profile,
  );
}
