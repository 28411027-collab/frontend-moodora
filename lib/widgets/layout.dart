// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../config/app_theme.dart';

Widget title(String s, [double size = 32]) => Text(
  s,
  style: TextStyle(
    color: ink,
    fontSize: size,
    fontWeight: FontWeight.w800,
    letterSpacing: -size * .04,
    height: 1.13,
  ),
);
Widget sub(String s) =>
    Text(s, style: const TextStyle(fontSize: 13, color: muted, height: 1.4));
Widget strip(String s, [Widget? trailing]) => Row(
  children: [
    Expanded(child: title(s, 19)),
    ?trailing,
  ],
);
Widget button(String s, IconData icon, VoidCallback fn) =>
    FilledButton.icon(onPressed: fn, icon: Icon(icon), label: Text(s));
Widget pane(List<Widget> children) => Container(
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: mist,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: children,
  ),
);
const gap = SizedBox(height: 14);
const divider = Divider(height: 34, color: line);

String iso(DateTime d) => d.toIso8601String().substring(0, 10);
String dateLabel(String s) {
  final d = DateTime.parse(s).toLocal();
  return '${d.day} ${"Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split(" ")[d.month - 1]} ${d.year}';
}

bool validImage(dynamic url) =>
    url is String &&
    Uri.tryParse(url)?.scheme == 'https' &&
    Uri.parse(url).host.isNotEmpty;
