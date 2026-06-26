// Tests d'intégration E2E — Jalon 9 · Maison MONE Nguema
//
// Ces tests exercent le parcours réel de l'application en MODE MAQUETTE
// (données « mock » des dépôts/seed, authentification simulée). Ils s'exécutent
// sur un appareil ou un émulateur — pas en mode `flutter test` classique.
//
// Lancement (le Pixel 8 par exemple) :
//   flutter test integration_test/app_test.dart -d <deviceId>
//   flutter devices                 # pour lister les <deviceId> disponibles
//   flutter test integration_test/app_test.dart -d emulator-5554
//
// Remarques de robustesse :
//   * L'écran d'accueil (splash) attend ~2 s avant de router vers le login ;
//     on laisse donc 4 s de marge via pumpAndSettle après le démarrage.
//   * Le compte démo administrateur est pré-rempli sur le login : un simple
//     appui sur « Entrer dans l'atelier » suffit à se connecter.
//   * Les finders s'appuient sur des chaînes visibles stables et sont gardés
//     par `findsWidgets` là où le nombre exact d'occurrences est incertain
//     (ex. « Stock » apparaît à la fois en accès rapide et dans la bottom bar).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mone_nguema/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Parcours E2E MONE Nguema', () {
    /// Démarre l'application puis franchit l'écran d'accueil (2 s) jusqu'au
    /// login. Réutilisé en tête de chaque scénario.
    Future<void> demarrerJusquAuLogin(WidgetTester tester) async {
      await tester.pumpWidget(const app.MoneApp());
      // 4 s de marge pour absorber le délai du splash + les animations.
      await tester.pumpAndSettle(const Duration(seconds: 4));
    }

    /// Se connecte depuis le login (compte démo admin déjà pré-rempli) et
    /// vérifie l'arrivée sur le tableau de bord.
    Future<void> seConnecter(WidgetTester tester) async {
      final boutonEntrer = find.text('Entrer dans l\'atelier');
      expect(boutonEntrer, findsOneWidget, reason: 'Login attendu après le splash');
      await tester.tap(boutonEntrer);
      await tester.pumpAndSettle();
    }

    testWidgets('Connexion → Tableau de bord', (tester) async {
      await demarrerJusquAuLogin(tester);

      // On doit voir l'écran de login et son bouton de connexion.
      expect(find.text('Entrer dans l\'atelier'), findsOneWidget);

      await seConnecter(tester);

      // Le tableau de bord affiche la marque « MONE » dans la barre du haut
      // et l'en-tête « Vue d'ensemble ». L'un OU l'autre confirme l'arrivée.
      expect(find.text('MONE'), findsWidgets);
      expect(find.text('Vue d\'ensemble'), findsWidgets);
    });

    testWidgets('Navigation Stock → détail Vanille', (tester) async {
      await demarrerJusquAuLogin(tester);
      await seConnecter(tester);

      // Ouvre le module Stock. « Stock » est présent en accès rapide ET dans
      // la bottom bar : on prend la première occurrence visible et on appuie.
      final entreesStock = find.text('Stock');
      expect(entreesStock, findsWidgets, reason: 'Au moins une entrée « Stock »');
      await tester.tap(entreesStock.first);
      await tester.pumpAndSettle();

      // En-tête de page du module Stock.
      expect(find.text('Stock Réserve'), findsWidgets);

      // La carte « Vanille » est cliquable et mène au détail. On la fait
      // défiler à l'écran au besoin avant d'appuyer dessus.
      final carteVanille = find.text('Vanille');
      final liste = find.byType(ListView);
      if (liste.evaluate().isNotEmpty) {
        await tester.dragUntilVisible(
          carteVanille,
          liste.first,
          const Offset(0, -120),
        );
        await tester.pumpAndSettle();
      }
      expect(carteVanille, findsWidgets, reason: 'Carte Vanille dans la liste');
      await tester.tap(carteVanille.first);
      await tester.pumpAndSettle();

      // Marqueur de l'écran de détail du stock (titre Vanille de Madagascar).
      expect(find.text('Vanille de Madagascar'), findsWidgets);
    });

    testWidgets('Fiche de paie — net 2 125 €', (tester) async {
      await demarrerJusquAuLogin(tester);
      await seConnecter(tester);

      // Ouvre le tiroir latéral via l'icône menu de la barre du haut.
      final iconeMenu = find.byIcon(Icons.menu);
      expect(iconeMenu, findsWidgets, reason: 'Bouton menu du drawer');
      await tester.tap(iconeMenu.first);
      await tester.pumpAndSettle();

      // Le compte démo est administrateur : « Personnel & Paies » est accessible.
      final entreePersonnel = find.text('Personnel & Paies');
      expect(entreePersonnel, findsWidgets, reason: 'Entrée Personnel dans le drawer');
      await tester.tap(entreePersonnel.first);
      await tester.pumpAndSettle();

      // Sur la page Personnel, on déclenche l'édition d'une fiche de paie.
      // Le bouton peut nécessiter un défilement dans le registre.
      final boutonFiche = find.text('Fiche de paie');
      final liste = find.byType(ListView);
      if (liste.evaluate().isNotEmpty) {
        await tester.dragUntilVisible(
          boutonFiche,
          liste.first,
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();
      }
      expect(boutonFiche, findsWidgets, reason: 'Bouton « Fiche de paie »');
      await tester.tap(boutonFiche.first);
      await tester.pumpAndSettle();

      // On est bien sur la fiche de paie (en-tête + pastille témoin).
      expect(find.text('FICHE DE PAIE'), findsWidgets);
      expect(find.text('Témoin A'), findsWidgets);

      // Vérification du net témoin A (2 125 €). Selon l'écran, le montant est
      // rendu sans séparateur de milliers (« 2125 ») dans le bloc « net à payer »
      // et le récapitulatif témoin ; le « 2 125 » avec espace apparaît ailleurs
      // dans l'app. On reste tolérant : l'une OU l'autre forme suffit, garde
      // par findsWidgets pour ne pas casser sur un simple détail de formatage.
      final netAvecEspace = find.textContaining('2 125');
      final netSansEspace = find.textContaining('2125');
      expect(
        netAvecEspace.evaluate().isNotEmpty || netSansEspace.evaluate().isNotEmpty,
        isTrue,
        reason: 'Le net témoin A (2 125 €) doit figurer sur la fiche de paie',
      );
    });
  });
}
