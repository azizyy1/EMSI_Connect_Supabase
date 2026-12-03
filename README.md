# EMSI Connect - Hajar Azizi

Projet Flutter pédagogique, TP1 à TP5-2, année universitaire 2026/2027.

## Ouvrir et lancer

Décompresser le ZIP, puis ouvrir le dossier qui contient ce fichier et
pubspec.yaml dans VS Code. Conserver l'ancien projet dans un autre dossier
pour éviter d'ouvrir la mauvaise version.

Dans le terminal à la racine du projet :

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Le pubspec conserve la contrainte Dart du projet reçu : ^3.13.5.
Les versions des quatre plugins sont déclarées dans pubspec.yaml.
Le premier pub get complète le fichier pubspec.lock avec les nouveaux plugins.

Après l'ajout de plugins natifs, arrêter complètement l'application avec q,
puis exécuter flutter run. Un simple hot reload ou hot restart ne suffit pas.

## Tester le multimédia complet sur téléphone

```bash
flutter devices
flutter run -d IDENTIFIANT_DU_TELEPHONE
```

Remplacer IDENTIFIANT_DU_TELEPHONE par l'identifiant affiché par flutter devices.
Android nécessite un appareil autorisé pour le débogage USB.
iOS nécessite Xcode configuré, un appareil autorisé et la signature Runner.
Ouvrir ios/Runner.xcworkspace dans Xcode si la signature doit être réglée.
Le projet iOS reçu utilise Swift Package Manager. Les trois descriptions
de permissions sont déjà dans Info.plist. Un Podfile avec la macro
PERMISSION_MICROPHONE=1 est aussi fourni pour le parcours CocoaPods si utilisé.

## Fichiers clés

| Fichier dans lib/ | Rôle |
| --- | --- |
| main.dart | Point d'entrée, thème et LoginPage initiale |
| screens/home_page.dart | Grille adaptative et Drawer |
| screens/courses_page.dart | Liste des modules |
| screens/profile_page.dart | Profil, carte et dialogue de modification |
| screens/student_details_page.dart | Paramètres de navigation |
| screens/settings_page.dart | État local et trois interrupteurs |
| screens/about_page.dart | Présentation de l'application |
| screens/login_page.dart | Validation et entrée vers l'accueil |
| screens/register_page.dart | Validation d'inscription |
| screens/multimedia_page.dart | Images, microphone, lecture et cycle de vie |
| platform/audio_path*.dart | Chemin temporaire natif, import conditionnel |

## Vérification de cette livraison

Contrôles effectués : parsing de tous les fichiers Dart de lib/ et test/,
vérification des imports locaux, syntaxe YAML, manifeste Android et plist iOS.
Ces contrôles ne remplacent pas flutter analyze et une compilation.

Des tests de widgets remplacent le test compteur fourni par défaut :
validation/connexion/déconnexion, inscription, paramètres et réinitialisation,
nom et transmission aux détails, navigation cours/À propos, affichage aux
largeurs 320 et 768, message audio hors mobile.

L'exécution Flutter n'a pas pu être validée dans l'environnement de préparation :
le contrôle automatique a bloqué le démarrage de l'outil lors d'un accès aux
métadonnées de l'environnement. Les tests sont donc fournis, mais non exécutés.
Exécuter les quatre commandes du début sur le Mac et faire le parcours manuel
ci-dessous avant le rendu. Caméra, microphone et permissions doivent être
vérifiés sur un véritable téléphone.

## Documentation des plugins

- https://pub.dev/packages/image_picker
- https://pub.dev/packages/record
- https://pub.dev/packages/audioplayers
- https://pub.dev/packages/permission_handler

Voir également PARCOURS_TEST_TP5.md pour les tests manuels.
