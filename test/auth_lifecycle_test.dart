import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eoffice_sksda_mobile/core/storage/auth_storage.dart';
import 'package:eoffice_sksda_mobile/features/auth/models/user_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('missing role is not staff', () {
    expect(UserModel.fromJson({'id': 1}).role, isEmpty);
  });
  test('metadata update preserves session and stale generation cannot clear it', () async {
    SharedPreferences.setMockInitialValues({});
    await AuthStorage.init();
    const user = UserModel(id: 123, name: 'Synthetic', username: 'synthetic', role: 'staf', jabatan: 'Staf');
    await AuthStorage.saveSession(token: 'synthetic-token', expiresAt: 'synthetic-expiry', user: user);
    final generation = AuthStorage.generation;
    await AuthStorage.updateUserIfCurrent(generation, user.copyWith(name: 'Updated'));
    expect(AuthStorage.generation, generation);
    expect(AuthStorage.token, 'synthetic-token');
    expect(AuthStorage.currentUser!.name, 'Updated');
    expect((await SharedPreferences.getInstance()).getString('auth_token_expiry'), 'synthetic-expiry');
    await AuthStorage.clearSessionIfCurrent(generation - 1);
    expect(AuthStorage.isLoggedIn, isTrue);
    await AuthStorage.clearSessionIfCurrent(generation);
    expect(AuthStorage.isLoggedIn, isFalse);
  });
}
