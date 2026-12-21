import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/conversation.dart';
import '../viewmodels/chat_viewmodel.dart';

class ChatPage extends ConsumerStatefulWidget {
  final Conversation conversation;

  const ChatPage({super.key, required this.conversation});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _controller = TextEditingController();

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

    void send() {
      final text = _controller.text.trim();

      if (text.isEmpty || busy || chat.error != null) return;

      _controller.clear();
      ref.read(provider.notifier).sendMessage(text);
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.conversation.title)),
      body: SafeArea(
        child: Column(
          children: [
            if (chat.isLoading) const LinearProgressIndicator(),
            Expanded(
              child: chat.messages.isEmpty
                  ? const Center(child: Text('Posez votre première question'))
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
                            constraints: const BoxConstraints(maxWidth: 320),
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
                      enabled: !busy,
                      maxLength: 2000,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      decoration: const InputDecoration(
                        hintText: 'Votre question...',
                        border: OutlineInputBorder(),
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
