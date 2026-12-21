import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_providers.dart';
import 'chat_page.dart';

class ConversationsPage extends ConsumerWidget {
  const ConversationsPage({super.key});

  Future<void> _createConversation(BuildContext context, WidgetRef ref) async {
    var title = '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nouvelle conversation'),
        content: TextField(
          autofocus: true,
          maxLength: 100,
          onChanged: (value) => title = value,
          decoration: const InputDecoration(
            labelText: 'Titre',
            hintText: 'Exemple : Révision Flutter',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final value = title.trim();
              if (value.isEmpty) return;

              Navigator.pop(dialogContext, value);
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );

    if (!context.mounted || result == null || result.isEmpty) return;

    try {
      await ref.read(chatRepositoryProvider).createConversation(result);

      if (!context.mounted) return;

      ref.invalidate(conversationsProvider);
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de créer la conversation.')),
      );
    }
  }

  Future<void> _deleteConversation(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la conversation ?'),
        content: const Text('Tous ses messages seront également supprimés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;

    try {
      await ref.read(chatRepositoryProvider).deleteConversation(id);

      if (!context.mounted) return;

      ref.invalidate(conversationsProvider);
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de supprimer la conversation.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mes conversations')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createConversation(context, ref),
        child: const Icon(Icons.add),
      ),
      body: conversations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Impossible de charger les conversations.'),
              TextButton(
                onPressed: () {
                  ref.invalidate(conversationsProvider);
                },
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('Appuyez sur + pour créer une conversation.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final conversation = items[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.chat_bubble_outline),
                  title: Text(conversation.title),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatPage(conversation: conversation),
                      ),
                    );
                  },
                  trailing: IconButton(
                    tooltip: 'Supprimer',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        _deleteConversation(context, ref, conversation.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
