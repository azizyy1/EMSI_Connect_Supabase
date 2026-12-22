import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/conversation.dart';
import '../viewmodels/chat_viewmodel.dart';

enum ChatMode { scolaire, brochure }

class ChatPage extends ConsumerStatefulWidget {
  final Conversation conversation;

  const ChatPage({super.key, required this.conversation});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _controller = TextEditingController();
  ChatMode _mode = ChatMode.scolaire;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref
          .read(chatViewModelProvider(widget.conversation.id).notifier)
          .loadMessages();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = chatViewModelProvider(widget.conversation.id);
    final chat = ref.watch(provider);
    final colors = Theme.of(context).colorScheme;
    final busy = chat.isLoading || chat.isSending;
    final brochureMode = _mode == ChatMode.brochure;

    void send() {
      final text = _controller.text.trim();

      if (text.isEmpty || busy || chat.error != null) return;

      final alreadyPrefixed =
          text.toLowerCase() == '@emsi' ||
          text.toLowerCase().startsWith('@emsi ');

      final message = brochureMode && !alreadyPrefixed ? '@emsi $text' : text;

      _controller.clear();
      ref.read(provider.notifier).sendMessage(message);
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.conversation.title)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: DropdownButtonFormField<ChatMode>(
                initialValue: _mode,
                decoration: const InputDecoration(
                  labelText: 'Mode de discussion',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.tune),
                ),
                items: const [
                  DropdownMenuItem(
                    value: ChatMode.scolaire,
                    child: Text('Assistant scolaire'),
                  ),
                  DropdownMenuItem(
                    value: ChatMode.brochure,
                    child: Text('Brochure EMSI'),
                  ),
                ],
                onChanged: busy
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() => _mode = value);
                      },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  brochureMode
                      ? 'Réponses basées sur la brochure EMSI, '
                            'avec les pages consultées.'
                      : 'Questions sur vos cours, exercices et révisions.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            if (chat.isLoading) const LinearProgressIndicator(),
            Expanded(
              child: chat.messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          brochureMode
                              ? 'Posez une question sur l’EMSI '
                                    'ou ses formations.'
                              : 'Posez votre première question scolaire.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: chat.messages.length,
                      itemBuilder: (context, index) {
                        final message = chat.messages[index];

                        return Align(
                          alignment: message.isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 480),
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: message.isUser
                                  ? colors.primaryContainer
                                  : colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: SelectableText(message.content),
                          ),
                        );
                      },
                    ),
            ),
            if (chat.isSending)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text('L’assistant prépare sa réponse...'),
              ),
            if (chat.error != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Text(chat.error!, style: TextStyle(color: colors.error)),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () {
                              ref.read(provider.notifier).loadMessages();
                            },
                      child: const Text('Actualiser'),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !busy && chat.error == null,
                      maxLength: 2000,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: brochureMode
                            ? 'Votre question sur l’EMSI...'
                            : 'Votre question scolaire...',
                        border: const OutlineInputBorder(),
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Envoyer',
                    icon: const Icon(Icons.send),
                    onPressed: busy || chat.error != null ? null : send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
