# Parcours de validation avant remise

À exécuter réellement ; les cases ne constituent pas des tests déjà passés.

## Navigation et formulaires
- [ ] Démarrage sur Connexion.
- [ ] Champs vides : messages de validation.
- [ ] Email sans @ et mot de passe trop court : refus.
- [ ] L'œil affiche puis masque le mot de passe.
- [ ] Inscription : nom obligatoire et mots de passe différents refusés.
- [ ] Inscription valide : message « compte non créé ».
- [ ] Email et mot de passe valides : ouverture de l'accueil.
- [ ] Drawer : en-tête, toutes les entrées et séparateurs visibles.
- [ ] Cours puis retour vers l'accueil, depuis la grille et le Drawer.
- [ ] Profil puis retour, depuis la grille et le Drawer.
- [ ] Modifier le nom, refuser un nom vide, annuler sans changer le nom.
- [ ] Enregistrer un autre nom : changement dans le profil et la carte.
- [ ] Voir les détails : nom modifié et filière Informatique transmis.
- [ ] Retour des détails : nom modifié toujours présent dans le profil.
- [ ] Trois interrupteurs des paramètres : changement d'état et texte.
- [ ] Mode compact : espacement de la carte réduit.
- [ ] Fermer les paramètres et les rouvrir : valeurs initiales.
- [ ] À propos : contenu et bouton Retour.
- [ ] Déconnexion : retour à Connexion ; retour système ne rouvre pas l'accueil.

## Responsive
- [ ] Fenêtre 320 px : grille de deux colonnes, aucun débordement horizontal.
- [ ] Fenêtre 768 px : grille de trois colonnes.
- [ ] Profil, détails, paramètres et formulaires lisibles en fenêtre étroite.
- [ ] Champs accessibles quand le clavier s'affiche ; défilement possible.

## Images
- [ ] Galerie : choisir une photo ; prévisualisation, nom et taille.
- [ ] Annuler le choix : message, image précédente conservée.
- [ ] Effacer l'image : disparition de l'aperçu et des informations.
- [ ] Caméra sur téléphone : accepter, prendre une photo et vérifier l'aperçu.
- [ ] Refuser l'accès à la caméra : message, application toujours utilisable.

## Audio sur Android/iOS réel
- [ ] Refuser le microphone : message, pas de plantage.
- [ ] Refus définitif : bouton Réglages ; ouverture uniquement au clic.
- [ ] Autoriser le microphone puis Enregistrer : compteur qui avance.
- [ ] Retour pendant l'enregistrement : reste sur la page avec message.
- [ ] Arrêter : compteur figé et bouton Écouter visible.
- [ ] Écouter : fichier audible ; plusieurs clics ne superposent pas la lecture.
- [ ] Nouvel enregistrement : ancien bouton Écouter masqué pendant la capture.
- [ ] Mettre l'application en arrière-plan pendant l'enregistrement : arrêt.
- [ ] Quitter après arrêt : retour normal, aucune capture persistante du micro.
- [ ] Sur Chrome : Enregistrer affiche la limite Android/iOS sans demander le micro.

## Commandes finales
```bash
flutter pub get
flutter analyze
flutter test
```

Captures conseillées : Drawer ouvert, Paramètres modifiés, Détails étudiant,
prévisualisation d'image et enregistrement audio sur téléphone.
