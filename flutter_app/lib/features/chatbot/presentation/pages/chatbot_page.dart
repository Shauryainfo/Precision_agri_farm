import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import '../providers/chatbot_provider.dart';
import '../widgets/chat_message_widget.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatbotProvider = Provider.of<ChatbotProvider>(context, listen: false);
      chatbotProvider.addWelcomeMessage();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    final chatbotProvider = Provider.of<ChatbotProvider>(context, listen: false);
    chatbotProvider.sendMessage(message);
    
    _messageController.clear();
    
    // Scroll to bottom after sending message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.chatbotTitle ?? 'AI Chatbot'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (languageCode) {
              final chatbotProvider = Provider.of<ChatbotProvider>(context, listen: false);
              chatbotProvider.setLanguage(languageCode);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'en',
                child: Text(l10n?.english ?? 'English'),
              ),
              PopupMenuItem(
                value: 'hi',
                child: Text(l10n?.hindi ?? 'Hindi'),
              ),
              PopupMenuItem(
                value: 'mr',
                child: Text(l10n?.marathi ?? 'Marathi'),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(Icons.language),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'clear') {
                _showClearChatDialog();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'clear',
                child: Text(l10n?.clearChat ?? 'Clear Chat'),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(Icons.more_vert),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat messages area
          Expanded(
            child: Consumer<ChatbotProvider>(
              builder: (context, chatbotProvider, child) {
                final messages = chatbotProvider.messages;
                
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return ChatMessageWidget(
                      message: message,
                      currentLanguageCode: chatbotProvider.currentLanguageCode,
                    );
                  },
                );
              },
            ),
          ),
          
          // Input area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: l10n?.typeMessage ?? 'Type your message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceVariant,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Consumer<ChatbotProvider>(
                  builder: (context, chatbotProvider, child) {
                    return FloatingActionButton(
                      onPressed: chatbotProvider.isLoading ? null : _sendMessage,
                      mini: true,
                      child: chatbotProvider.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.send),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showClearChatDialog() {
    final l10n = AppLocalizations.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.clearChat ?? 'Clear Chat'),
                  content: Text(l10n?.clearChatConfirmation ?? 'Are you sure you want to clear all chat messages?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              final chatbotProvider = Provider.of<ChatbotProvider>(context, listen: false);
              chatbotProvider.clearChat();
              Navigator.of(context).pop();
            },
            child: Text(l10n?.confirm ?? 'Confirm'),
          ),
        ],
      ),
    );
  }
} 