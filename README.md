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

## Fonctionnalités

### TP1 à TP4 conservés
- Accueil, logo, cartes, messages et bouton flottant.
- Grille : 2 colonnes si la largeur disponible est inférieure à 600 pixels
  logiques, sinon 3. Le padding de l'accueil est déduit de la fenêtre.
- Cours et leurs informations, profil avec bannière et avatar, carte étudiant.
- Connexion et inscription avec validation, confirmation du mot de passe.
- Afficher/masquer le mot de passe de connexion.
- Formulaires centrés, largeur maximale 420, thème Material 3 vert.

### TP5-1
- Validation de connexion puis pushReplacement vers HomePage.
- Drawer : Accueil, Mes cours, Mon profil, Espace multimédia, Paramètres,
  À propos et Déconnexion, avec en-tête et séparateurs.
- Fermeture du Drawer avant ouverture d'une page.
- Déconnexion via pushAndRemoveUntil : pas de retour à l'accueil précédent.
- Paramètres : notifications, mode compact et informations complémentaires.
- Mode compact : padding de la carte passe de 20 à 8.
- Page Détails étudiant : nom et filière reçus par paramètres required.
- Bonus : page À propos et modification du nom par AlertDialog.
- Le nouveau nom est affiché dans le profil ET la carte et transmis aux détails.

### TP5-2
- Caméra / galerie avec image_picker, annulation et erreurs gérées.
- Image.memory pour une prévisualisation commune mobile et Web.
- Nom du fichier, taille en octets et bouton Effacer l'image.
- Enregistrement AAC/M4A temporaire sur Android/iOS avec record.
- Lecture du fichier local avec audioplayers.
- Permission microphone, refus simple, refus définitif et bouton Réglages.
- Compteur de durée ; actions incompatibles désactivées.
- Retour bloqué pendant l'enregistrement et les opérations en cours.
- Arrêt de l'enregistrement à la mise en arrière-plan de l'application.
- Libération du microphone et du lecteur à la destruction de la page.
- Récupération d'une image après destruction de l'activité Android.

## Limites intentionnelles du TP

- La connexion valide les champs ; elle n'authentifie pas auprès d'un serveur.
- L'inscription valide les champs ; elle ne crée pas de compte.
- Le nom modifié et les paramètres sont locaux à leur écran et se réinitialisent
  après fermeture de la route. Les réglages ne pilotent pas un service push.
- Planning et Mes tâches restent des messages « bientôt disponible », comme
  demandé dans TP5-1.
- Les médias ne sont envoyés à aucun serveur. L'audio est temporaire.
- Le parcours audio cible Android/iOS. Chrome affiche un message explicite
  au clic Enregistrer. La caméra Web dépend du navigateur et du matériel.
- Les photos choisies sont redimensionnées et compressées ; la taille affichée
  est celle du fichier retourné, pas forcément celle de l'original.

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
