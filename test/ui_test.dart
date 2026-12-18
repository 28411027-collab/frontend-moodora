import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../lib/main.dart' hide main;
import '../lib/service/api_client.dart';

void main() {
  for (final width in [390.0, 1024.0]) {
    testWidgets('Login, tab, catatan, logout $width', (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      final records = <RowData>[];
      final mock = MockClient((req) async {
        final path = req.url.path;
        dynamic data = [];
        if (path.endsWith('/login')) {
          data = {'token': 'session'};
        } else {
          expect(req.headers['Authorization'], 'Bearer session');
        }
        if (path.endsWith('/profile'))
          data = {'nama': 'Nia', 'email': 'nia@example.com'};
        if (path.endsWith('/moods'))
          data = [
            {'id': 7, 'emoji': 'X', 'emotion': 'Tenang'},
          ];
        if (path.endsWith('/catatan-mood/12')) {
          if (req.method == 'PUT')
            records.single.addAll(jsonDecode(req.body) as RowData);
          data = records.first;
          if (req.method == 'DELETE') {
            records.clear();
            data = {'message': 'ok'};
          }
        }
        if (path.endsWith('/catatan-mood')) {
          if (req.method == 'POST') {
            records.add({'id': 12, ...jsonDecode(req.body) as RowData});
            data = records.first;
          } else {
            data = records;
          }
        }
        return http.Response(jsonEncode({'data': data}), 200);
      });
      await tester.pumpWidget(
        MoodoraApp(client: Api(transport: mock), skipSplash: true),
      );
      Future<void> waitFrames() async {
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 80));
        }
      }

      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.tap(f);
        await waitFrames();
      }

      await waitFrames();
      await tester.enterText(
        find.byType(TextFormField).first,
        'nia@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'testpassword');
      await tap(find.text('Sign in'));
      await tap(find.byTooltip('Check in'));
      await tap(find.text('Save'));
      expect(records.single['mood_id'], 7);
      await tap(find.text('Calendar'));
      expect(find.text('Mood calendar'), findsOneWidget);
      await tap(find.text('Self-care').last);
      await tap(find.text('Articles').last);
      await tap(find.byTooltip('Profile'));
      await tap(find.text('Sign out'));
      expect(find.text('Welcome back'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
