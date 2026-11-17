
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eoffice_sksda_mobile/main.dart';

void main() {
  testWidgets('Dashboard E-Office berhasil ditampilkan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EOfficeApp());

    expect(find.text('Dashboard Saya'), findsOneWidget);
    expect(find.text('TUGAS AKTIF'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
