import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mone_nguema/app_state.dart';
import 'package:mone_nguema/models.dart';
import 'package:mone_nguema/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthService — cycle de session (Jalon 1)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      // Réinitialise l'état global avant chaque test.
      AppState.role = UserRole.admin;
      AppState.userName = 'M. Nguema';
      AppState.userInitials = 'MN';
      AppState.connecte = false;
    });

    test('restaurerSession() renvoie false sans session enregistrée', () async {
      final existe = await AuthService().restaurerSession();
      expect(existe, isFalse);
      expect(AppState.connecte, isFalse);
    });

    test('connecter() puis restaurerSession() conserve la session au redémarrage', () async {
      await AuthService().connecter(
        role: UserRole.manager, name: 'Sylvie Ondo', initials: 'SO');
      expect(AppState.connecte, isTrue);
      expect(AppState.role, UserRole.manager);

      // Simule un redémarrage : AppState remis à zéro + nouveau service.
      AppState.role = UserRole.admin;
      AppState.userName = 'M. Nguema';
      AppState.userInitials = 'MN';
      AppState.connecte = false;

      final existe = await AuthService().restaurerSession();
      expect(existe, isTrue);
      expect(AppState.role, UserRole.manager);
      expect(AppState.userName, 'Sylvie Ondo');
      expect(AppState.userInitials, 'SO');
      expect(AppState.connecte, isTrue);
    });

    test('deconnecter() efface la session et réinitialise AppState', () async {
      await AuthService().connecter(
        role: UserRole.employee, name: 'Ondo K.', initials: 'OK');
      await AuthService().deconnecter();
      expect(AppState.connecte, isFalse);
      expect(AppState.role, UserRole.admin);
      expect(await AuthService().restaurerSession(), isFalse);
    });
  });
}
