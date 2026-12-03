import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('À propos')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Icon(Icons.school, size: 72,
                  color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                const Text('EMSI Connect', style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Version pédagogique 1.0.0 - TP1 à TP5'),
                const SizedBox(height: 24),
                const Text('Application universitaire réalisée par Hajar Azizi : '
                  'cours, profil, carte étudiant, formulaires, navigation '
                  'et espace multimédia.', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                const Text('La connexion et l’inscription sont des exercices '
                  'de validation locale. Aucun compte serveur n’est créé.',
                  textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
