import 'package:flutter/material.dart';

import 'courses_page.dart';
import 'profile_page.dart';
import 'tasks_page.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'settings_page.dart';
import 'conversations_page.dart';
import 'about_page.dart';
import 'multimedia_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openPage(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final user = Supabase.instance.client.auth.currentUser;

    final fullName = (user?.userMetadata?['full_name'] as String?)?.trim();

    final accountName = fullName == null || fullName.isEmpty
        ? 'Étudiant EMSI'
        : fullName;
    return Scaffold(
      appBar: AppBar(
        title: const Text('EMSI Connect'),
        centerTitle: true,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications),
            onPressed: () {
              debugPrint('Notifications consultées');
              _showMessage(context, 'Aucune nouvelle notification');
            },
          ),
          IconButton(
            tooltip: 'Informations',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _openPage(context, const AboutPage());
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ouvrir mon profil',
        onPressed: () => _openPage(context, const ProfilePage()),
        child: const Icon(Icons.edit),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: colors.primary),
              accountName: Text(accountName),
              accountEmail: Text(user?.email ?? ''),
              currentAccountPicture: const CircleAvatar(
                backgroundImage: AssetImage('assets/images/profil.jpg'),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.smart_toy_outlined),
              title: const Text('Assistant IA'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ConversationsPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Accueil'),
              selected: true,
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Mes cours'),
              onTap: () {
                Navigator.pop(context); // Ferme d'abord le menu.
                _openPage(context, const CoursesPage());
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Mon profil'),
              onTap: () {
                Navigator.pop(context);
                _openPage(context, const ProfilePage());
              },
            ),
            ListTile(
              leading: const Icon(Icons.perm_media_outlined),
              title: const Text('Espace multimédia'),
              onTap: () {
                Navigator.pop(context);
                _openPage(context, const MultimediaPage());
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Paramètres'),
              onTap: () {
                Navigator.pop(context);
                _openPage(context, const SettingsPage());
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('À propos'),
              onTap: () {
                Navigator.pop(context);
                _openPage(context, const AboutPage());
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Déconnexion'),
              onTap: () async {
                // Ferme d’abord le menu.
                Navigator.of(context).pop();

                try {
                  await Supabase.instance.client.auth.signOut();

                  // AuthGate dans main.dart affiche LoginPage.
                } catch (_) {
                  if (!context.mounted) return;

                  _showMessage(context, 'Déconnexion impossible. Réessayez.');
                }
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                'assets/images/emsi.jpg',
                height: 160,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              const Text(
                'Bienvenue sur EMSI Connect',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Votre campus à portée de main.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Votre espace universitaire pour accéder à vos cours, '
                'votre planning et vos informations personnelles.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth < 600 ? 2 : 3;

                  return GridView.count(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 112,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _HomeCard(
                        title: 'Mes cours',
                        icon: Icons.menu_book,
                        onTap: () => _openPage(context, const CoursesPage()),
                      ),
                      _HomeCard(
                        title: 'Planning',
                        icon: Icons.calendar_month,
                        onTap: () => _showMessage(
                          context,
                          'Planning bientôt disponible',
                        ),
                      ),
                      _HomeCard(
                        title: 'Mon profil',
                        icon: Icons.person,
                        onTap: () => _openPage(context, const ProfilePage()),
                      ),
                      _HomeCard(
                        title: 'Mes tâches',
                        icon: Icons.task_alt,
                        onTap: () => _openPage(context, const TasksPage()),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: Colors.blue.shade100),
    );

    return Material(
      color: Colors.blue.shade50,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: colors.primary),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
