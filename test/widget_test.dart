import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:emsi_connect/main.dart';
import 'package:emsi_connect/screens/home_page.dart';
import 'package:emsi_connect/screens/login_page.dart';
import 'package:emsi_connect/screens/profile_page.dart';
import 'package:emsi_connect/screens/register_page.dart';
import 'package:emsi_connect/screens/settings_page.dart';
import 'package:emsi_connect/screens/student_details_page.dart';
import 'package:emsi_connect/screens/multimedia_page.dart';

void main() {
  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }

  testWidgets('Validation puis navigation et déconnexion sans retour accueil',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Email obligatoire'), findsOneWidget);
    expect(find.text('Mot de passe obligatoire'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'hajar@emsi.ma');
    await tester.enterText(find.byType(TextFormField).at(1), 'test1234');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    await openDrawer(tester);
    await tester.ensureVisible(find.text('Déconnexion'));
    await tester.tap(find.text('Déconnexion'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(Navigator.of(tester.element(find.byType(LoginPage))).canPop(), isFalse);
  });

  testWidgets('Inscription refuse des mots de passe différents', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hajar Azizi');
    await tester.enterText(fields.at(1), 'hajar@emsi.ma');
    await tester.enterText(fields.at(2), 'test1234');
    await tester.enterText(fields.at(3), 'test4321');
    await tester.ensureVisible(find.text('Créer mon compte'));
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();
    expect(find.text('Les mots de passe ne correspondent pas'), findsOneWidget);
    await tester.enterText(fields.at(3), 'test1234');
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();
    expect(find.text('Formulaire valide — compte non créé'), findsOneWidget);
  });

  testWidgets('Les trois paramètres changent et se réinitialisent à la réouverture',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await openDrawer(tester);
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.tap(find.text('Notifications'));
    await tester.tap(find.text('Mode compact'));
    await tester.tap(find.text('Afficher les informations complémentaires'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications : Désactivées'), findsOneWidget);
    expect(find.text('Mode compact : Activé'), findsOneWidget);
    expect(find.textContaining('Ces préférences sont locales'), findsOneWidget);
    Navigator.of(tester.element(find.byType(SettingsPage))).pop();
    await tester.pumpAndSettle();
    await openDrawer(tester);
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications : Activées'), findsOneWidget);
    expect(find.text('Mode compact : Désactivé'), findsOneWidget);
    expect(find.textContaining('Ces préférences sont locales'), findsNothing);
  });

  testWidgets('Le nom modifié est affiché et transmis aux détails', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.ensureVisible(find.text('Modifier le nom'));
    await tester.tap(find.text('Modifier le nom'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Le nom est obligatoire'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Hajar Test');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Nom : Hajar Test'), findsOneWidget);
    expect(find.text('Hajar Test'), findsOneWidget);
    await tester.ensureVisible(find.text('Voir les détails'));
    await tester.tap(find.text('Voir les détails'));
    await tester.pumpAndSettle();
    expect(find.byType(StudentDetailsPage), findsOneWidget);
    expect(find.text('Hajar Test'), findsOneWidget);
    expect(find.text('Informatique'), findsOneWidget);
    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('Nom : Hajar Test'), findsOneWidget);
  });

  testWidgets('Drawer cours et à propos ferment le menu avant navigation',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await openDrawer(tester);
    await tester.tap(find.widgetWithText(ListTile, 'Mes cours'));
    await tester.pumpAndSettle();
    expect(find.text('Modules du semestre'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openDrawer(tester);
    await tester.ensureVisible(find.text('À propos'));
    await tester.tap(find.text('À propos'));
    await tester.pumpAndSettle();
    expect(find.text('Version pédagogique 1.0.0 - TP1 à TP5'), findsOneWidget);
    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  for (final width in [320.0, 768.0]) {
    testWidgets('Accueil et profil sans débordement à $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: HomePage()));
      await tester.pumpAndSettle();
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, width < 600 ? 2 : 3);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Multimédia explique la limite audio hors mobile sans plugin',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(const MaterialApp(home: MultimediaPage()));
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();
    expect(find.text('Enregistrement à tester sur Android ou iOS.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
