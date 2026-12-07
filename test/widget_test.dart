import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eoffice_sksda_mobile/main.dart';
import 'package:eoffice_sksda_mobile/core/storage/auth_storage.dart';
import 'package:eoffice_sksda_mobile/features/auth/pages/login_page.dart';

void main() {
  testWidgets('Unauthenticated startup requires login', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AuthStorage.init();
    await tester.pumpWidget(const EOfficeApp());
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);
  });
  testWidgets('Storage failure blocks access', (tester) async {
    await tester.pumpWidget(const EOfficeApp(storageFailed: true));
    expect(find.text('Penyimpanan sesi gagal. Mulai ulang aplikasi.'), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);
    expect(find.byType(LoginPage), findsNothing);
  });
}
