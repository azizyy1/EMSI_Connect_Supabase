import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  Stream<List<Map<String, dynamic>>>? _tasksStream;
  String? _userId;

  bool _isAdding = false;
  final Set<int> _busyTasks = {};

  @override
  void initState() {
    super.initState();

    _userId = _supabase.auth.currentUser?.id;

    if (_userId != null) {
      _tasksStream = _createTasksStream();
    }
  }

  Stream<List<Map<String, dynamic>>> _createTasksStream() {
    return _supabase
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('user_id', _userId!)
        .order('created_at', ascending: false);
  }

  void _refreshTasks() {
    if (!mounted || _userId == null) return;

    setState(() {
      _tasksStream = _createTasksStream();
    });
  }

  bool _checkSession() {
    if (_userId == null || _supabase.auth.currentUser?.id != _userId) {
      _showMessage('Connectez-vous pour gérer vos tâches.');
      return false;
    }

    return true;
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    if (_isAdding) return;
    if (_formKey.currentState?.validate() != true) return;
    if (!_checkSession()) return;

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    FocusScope.of(context).unfocus();
    setState(() => _isAdding = true);

    try {
      await _supabase.from('tasks').insert({
        'title': title,
        'description': description,
        'completed': false,
        'user_id': _userId,
      });

      if (!mounted) return;

      _titleController.clear();
      _descriptionController.clear();

      _refreshTasks();
      _showMessage('Tâche ajoutée.');
    } catch (_) {
      _showMessage('Impossible d’ajouter la tâche.');
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  Future<void> _updateTask(int id, Map<String, dynamic> changes) async {
    if (_busyTasks.contains(id)) return;
    if (!_checkSession()) return;

    setState(() => _busyTasks.add(id));

    try {
      await _supabase
          .from('tasks')
          .update(changes)
          .eq('id', id)
          .eq('user_id', _userId!);

      if (!mounted) return;

      _refreshTasks();
    } catch (_) {
      _showMessage('Impossible de modifier la tâche.');
    } finally {
      if (mounted) {
        setState(() => _busyTasks.remove(id));
      }
    }
  }

  Future<void> _editTask(Map<String, dynamic> task) async {
    final id = task['id'] as int;

    if (_busyTasks.contains(id)) return;
    if (!_checkSession()) return;

    final formKey = GlobalKey<FormState>();
    var title = task['title'] as String;
    var description = task['description'] as String? ?? '';

    final changes = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Modifier la tâche'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: title,
                    decoration: const InputDecoration(labelText: 'Titre'),
                    onChanged: (value) => title = value,
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Titre obligatoire';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: description,
                    decoration: const InputDecoration(labelText: 'Description'),
                    minLines: 2,
                    maxLines: 4,
                    onChanged: (value) => description = value,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) {
                  return;
                }

                Navigator.of(dialogContext).pop({
                  'title': title.trim(),
                  'description': description.trim(),
                });
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (!mounted || changes == null) return;

    await _updateTask(id, changes);
  }

  Future<void> _deleteTask(Map<String, dynamic> task) async {
    final id = task['id'] as int;

    if (_busyTasks.contains(id)) return;
    if (!_checkSession()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer la tâche ?'),
          content: Text('Voulez-vous supprimer « ${task['title']} » ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;
    if (_busyTasks.contains(id)) return;
    if (!_checkSession()) return;

    setState(() => _busyTasks.add(id));

    try {
      await _supabase
          .from('tasks')
          .delete()
          .eq('id', id)
          .eq('user_id', _userId!);

      if (!mounted) return;

      _refreshTasks();
      _showMessage('Tâche supprimée.');
    } catch (_) {
      _showMessage('Impossible de supprimer la tâche.');
    } finally {
      if (mounted) {
        setState(() => _busyTasks.remove(id));
      }
    }
  }

  Widget _buildTask(Map<String, dynamic> task) {
    final id = task['id'] as int;
    final completed = task['completed'] == true;
    final description = task['description'] as String? ?? '';
    final busy = _busyTasks.contains(id);

    return Card(
      key: ValueKey(id),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: completed,
                  onChanged: busy
                      ? null
                      : (value) {
                          if (value == null) return;
                          _updateTask(id, {'completed': value});
                        },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task['title'] as String,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            decoration: completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(description),
                        ],
                        const SizedBox(height: 6),
                        Text(completed ? 'Terminée' : 'À faire'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (busy)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                IconButton(
                  tooltip: 'Modifier',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: busy ? null : () => _editTask(task),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: busy ? null : () => _deleteTask(task),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _tasksStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            children: [
              const Text('Impossible de charger les tâches.'),
              TextButton(
                onPressed: _refreshTasks,
                child: const Text('Réessayer'),
              ),
            ],
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = snapshot.data!;

        if (tasks.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Aucune tâche pour le moment.'),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            return _buildTask(tasks[index]);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes tâches')),
      body: SafeArea(
        child: _tasksStream == null
            ? const Center(child: Text('Connectez-vous pour voir vos tâches.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Nouvelle tâche',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _titleController,
                          enabled: !_isAdding,
                          decoration: const InputDecoration(
                            labelText: 'Titre',
                            prefixIcon: Icon(Icons.task_alt),
                          ),
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return 'Titre obligatoire';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descriptionController,
                          enabled: !_isAdding,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _isAdding ? null : _addTask,
                          child: _isAdding
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Ajouter la tâche'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Mes tâches enregistrées',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildTasksList(),
                ],
              ),
      ),
    );
  }
}
