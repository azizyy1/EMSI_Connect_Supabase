import 'package:flutter/material.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = [
      {
        'nom': 'Développement Multi-Plateforme',
        'enseignant': 'Mme Aouraghe',
        'heures': 32,
        'icone': Icons.computer,
      },
      {
        'nom': 'Bases de données avancées',
        'enseignant': 'M. Bennani',
        'heures': 30,
        'icone': Icons.storage,
      },
      {
        'nom': 'Réseaux informatiques',
        'enseignant': 'M. Amrani',
        'heures': 24,
        'icone': Icons.network_check,
      },
      {
        'nom': 'Intelligence artificielle',
        'enseignant': 'Mme Idrissi',
        'heures': 32,
        'icone': Icons.psychology,
      },
      {
        'nom': 'Cybersécurité',
        'enseignant': 'M. Alaoui',
        'heures': 24,
        'icone': Icons.security,
      },
      {
        'nom': 'Gestion de projet',
        'enseignant': 'Mme El Fassi',
        'heures': 20,
        'icone': Icons.menu_book,
      },
      {
        'nom': 'Cloud Computing',
        'enseignant': 'M. Tazi',
        'heures': 28,
        'icone': Icons.cloud,
      },
      {
        'nom': 'Développement Web',
        'enseignant': 'Mme Berrada',
        'heures': 32,
        'icone': Icons.language,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Mes cours')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Modules du semestre',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: modules.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(modules[index]['nom'] as String),
                    subtitle: Text(
                      'Enseignant : ${modules[index]['enseignant']}\n'
                      'Volume horaire : ${modules[index]['heures']} heures',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(modules[index]['icone'] as IconData, size: 20),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Module sélectionné : ${modules[index]['nom']}',
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
