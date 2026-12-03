import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'student_details_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _supabase = Supabase.instance.client;

  static const _program = 'Informatique';

  bool _isSaving = false;

  String get _studentName {
    final value = _supabase.auth.currentUser?.userMetadata?['full_name'];

    final name = value is String ? value.trim() : '';

    return name.isEmpty ? 'Étudiant EMSI' : name;
  }

  String get _email => _supabase.auth.currentUser?.email ?? '';

  String get _uid => _supabase.auth.currentUser?.id ?? '';

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editName() async {
    if (_isSaving) return;

    final formKey = GlobalKey<FormState>();
    var draft = _studentName;

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Modifier le nom'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: draft,
            autofocus: true,
            maxLength: 64,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nom complet'),
            onChanged: (value) => draft = value,
            validator: (value) {
              if ((value ?? '').trim().isEmpty) {
                return 'Le nom est obligatoire';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                Navigator.of(dialogContext).pop(draft.trim());
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );

    if (!mounted || name == null || _isSaving) return;

    if (_supabase.auth.currentUser == null) {
      _showMessage('Connectez-vous pour modifier votre profil.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _supabase.auth.updateUser(
        UserAttributes(data: {'full_name': name}),
      );

      if (!mounted) return;

      _showMessage('Nom enregistré dans Supabase.');
    } on AuthException catch (error) {
      _showMessage('Modification impossible : ${error.message}');
    } catch (_) {
      _showMessage('Impossible de modifier le nom. Réessayez.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _infoRow(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue.shade50,
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 150,
                child: Stack(
                  children: [
                    Container(
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.teal.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const Align(
                      alignment: Alignment.bottomCenter,
                      child: CircleAvatar(
                        radius: 45,
                        backgroundImage: AssetImage('assets/images/profil.jpg'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Informations personnelles',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _infoRow(Icons.person, 'Nom : $_studentName'),
              const SizedBox(height: 12),
              _infoRow(Icons.school, 'Filière : $_program'),
              const SizedBox(height: 12),
              _infoRow(Icons.menu_book, 'Niveau : S9'),
              const SizedBox(height: 12),
              _infoRow(Icons.email, 'Email : $_email'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.shade50,
                child: Row(
                  children: [
                    const Icon(Icons.fingerprint, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SelectableText('Identifiant Supabase : $_uid'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _infoRow(Icons.calendar_month, 'Année universitaire : 2026–2027'),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _editName,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Modifier le nom',
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _showMessage('Contact : $_email');
                      },
                      child: const Text('Contacter'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.badge_outlined),
                label: const Text('Voir les détails'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StudentDetailsPage(
                        studentName: _studentName,
                        program: _program,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.school, color: Colors.blue),
                  Icon(Icons.person, color: Colors.blue),
                  Icon(Icons.email, color: Colors.blue),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.teal),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Icon(
                        Icons.school,
                        color: Colors.teal.shade200,
                        size: 40,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(right: 48),
                            child: Text(
                              'CARTE ÉTUDIANT — EMSI',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 32,
                                backgroundImage: AssetImage(
                                  'assets/images/profil.jpg',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _studentName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text('Informatique · S9'),
                                    const SizedBox(height: 6),
                                    const Text('N° étudiant : EMSI2026001'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text('Année universitaire : 2026–2027'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
