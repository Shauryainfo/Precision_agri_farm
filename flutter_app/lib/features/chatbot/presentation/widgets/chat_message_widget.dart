import 'package:flutter/material.dart';
import 'package:precision_agri_farm/l10n/app_localizations.dart';
import '../../domain/models/chat_message.dart';

class ChatMessageWidget extends StatelessWidget {
  final ChatMessage message;
  final String currentLanguageCode;

  const ChatMessageWidget({
    super.key,
    required this.message,
    required this.currentLanguageCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.type == MessageType.user;
    final isBot = message.type == MessageType.bot;
    final isSystem = message.type == MessageType.system;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primary,
              child: Icon(
                isBot ? Icons.smart_toy : Icons.info,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _getMessageColor(theme, isUser, isBot, isSystem),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content,
                    style: TextStyle(
                      color: _getTextColor(theme, isUser, isBot, isSystem),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      color: _getTimeColor(theme, isUser, isBot, isSystem),
                      fontSize: 11,
                    ),
                  ),
                  if (message.status == MessageStatus.sending)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _getTextColor(theme, isUser, isBot, isSystem),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _getTypingText(),
                            style: TextStyle(
                              color: _getTimeColor(theme, isUser, isBot, isSystem),
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (message.status == MessageStatus.error)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 12,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _getErrorText(),
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.secondary,
              child: Icon(
                Icons.person,
                size: 16,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getMessageColor(ThemeData theme, bool isUser, bool isBot, bool isSystem) {
    if (isUser) {
      return theme.colorScheme.primary;
    } else if (isBot) {
      return theme.colorScheme.surface;
    } else if (isSystem) {
      return theme.colorScheme.secondary.withOpacity(0.1);
    }
    return theme.colorScheme.surface;
  }

  Color _getTextColor(ThemeData theme, bool isUser, bool isBot, bool isSystem) {
    if (isUser) {
      return Colors.white;
    } else if (isBot) {
      return theme.colorScheme.onSurface;
    } else if (isSystem) {
      return theme.colorScheme.onSecondary;
    }
    return theme.colorScheme.onSurface;
  }

  Color _getTimeColor(ThemeData theme, bool isUser, bool isBot, bool isSystem) {
    if (isUser) {
      return Colors.white.withOpacity(0.7);
    } else if (isBot) {
      return theme.colorScheme.onSurface.withOpacity(0.6);
    } else if (isSystem) {
      return theme.colorScheme.onSecondary.withOpacity(0.7);
    }
    return theme.colorScheme.onSurface.withOpacity(0.6);
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return _getLocalizedText('justNow');
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  String _getTypingText() {
    switch (currentLanguageCode) {
      case 'hi':
        return 'टाइप कर रहा है...';
      case 'mr':
        return 'टाइप करत आहे...';
      default:
        return 'typing...';
    }
  }

  String _getErrorText() {
    switch (currentLanguageCode) {
      case 'hi':
        return 'त्रुटि हुई';
      case 'mr':
        return 'त्रुटी आली';
      default:
        return 'Error occurred';
    }
  }

  String _getLocalizedText(String key) {
    switch (key) {
      case 'justNow':
        switch (currentLanguageCode) {
          case 'hi':
            return 'अभी';
          case 'mr':
            return 'आता';
          default:
            return 'just now';
        }
      default:
        return '';
    }
  }
} 