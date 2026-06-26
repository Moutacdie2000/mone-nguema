import 'package:flutter_test/flutter_test.dart';
import 'package:mone_nguema/app_state.dart';
import 'package:mone_nguema/models.dart';
import 'package:mone_nguema/routes.dart';
import 'package:mone_nguema/services/permission.dart';

void main() {
  group('Permission — RBAC (cahier des charges §2)', () {
    tearDown(() => AppState.role = UserRole.admin);

    test('Admin a accès à tout', () {
      AppState.role = UserRole.admin;
      expect(Permission.canAccess(AppRoutes.finances),   isTrue);
      expect(Permission.canAccess(AppRoutes.personnel),  isTrue);
      expect(Permission.canEdit('finances'),             isTrue);
      expect(Permission.canEdit('personnel'),            isTrue);
      expect(Permission.canDelete('stock'),              isTrue);
    });

    test('Manager peut éditer stock/events/stores, pas finances ni personnel', () {
      AppState.role = UserRole.manager;
      expect(Permission.canAccess(AppRoutes.finances),   isTrue);   // lecture OK
      expect(Permission.canAccess(AppRoutes.personnel),  isTrue);   // lecture OK
      expect(Permission.canEdit('stock'),                isTrue);
      expect(Permission.canEdit('events'),               isTrue);
      expect(Permission.canEdit('stores'),               isTrue);
      expect(Permission.canEdit('finances'),             isFalse);
      expect(Permission.canEdit('personnel'),            isFalse);
      expect(Permission.canDelete('stock'),              isFalse);
    });

    test('Employé : Finances et Personnel verrouillés', () {
      AppState.role = UserRole.employee;
      expect(Permission.canAccess(AppRoutes.finances),   isFalse);
      expect(Permission.canAccess(AppRoutes.personnel),  isFalse);
      expect(Permission.canAccess(AppRoutes.dashboard),  isTrue);
      expect(Permission.canAccess(AppRoutes.chat),       isTrue);
      expect(Permission.canEdit('stock'),                isFalse);
    });

    test('Message de restriction reflète le rôle', () {
      AppState.role = UserRole.employee;
      expect(Permission.restrictionMessage(), contains('Employé'));
      AppState.role = UserRole.manager;
      expect(Permission.restrictionMessage(), contains('administrateur'));
    });
  });
}
