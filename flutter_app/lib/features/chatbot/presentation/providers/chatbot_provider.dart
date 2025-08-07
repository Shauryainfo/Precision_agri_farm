import 'package:flutter/material.dart';
import '../../domain/models/chat_message.dart';
import '../../data/services/chatbot_service.dart';

class ChatbotProvider extends ChangeNotifier {
  final ChatbotService _chatbotService = ChatbotService();
  
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String _currentLanguageCode = 'en';

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  String get currentLanguageCode => _currentLanguageCode;

  ChatbotProvider() {
    _loadChatHistory();
  }

  Future<void> _loadChatHistory() async {
    _messages = await _chatbotService.loadChatHistory();
    notifyListeners();
  }

  void setLanguage(String languageCode) {
    _currentLanguageCode = languageCode;
    notifyListeners();
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    // Add user message
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content.trim(),
      type: MessageType.user,
      timestamp: DateTime.now(),
      languageCode: _currentLanguageCode,
    );

    _messages.add(userMessage);
    notifyListeners();

    // Add bot message placeholder
    final botMessageId = DateTime.now().millisecondsSinceEpoch.toString();
    final botMessage = ChatMessage(
      id: botMessageId,
      content: '',
      type: MessageType.bot,
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
      languageCode: _currentLanguageCode,
    );

    _messages.add(botMessage);
    _isLoading = true;
    notifyListeners();

    try {
      // Get bot response
      final response = await _chatbotService.sendMessage(content, _currentLanguageCode);
      
      // Update bot message with response
      final updatedBotMessage = botMessage.copyWith(
        content: response,
        status: MessageStatus.sent,
      );

      final botIndex = _messages.indexWhere((msg) => msg.id == botMessageId);
      if (botIndex != -1) {
        _messages[botIndex] = updatedBotMessage;
      }

      // Save chat history
      await _chatbotService.saveChatHistory(_messages);
    } catch (e) {
      // Update bot message with error
      final errorBotMessage = botMessage.copyWith(
        content: 'Sorry, I encountered an error. Please try again.',
        status: MessageStatus.error,
      );

      final botIndex = _messages.indexWhere((msg) => msg.id == botMessageId);
      if (botIndex != -1) {
        _messages[botIndex] = errorBotMessage;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> clearChat() async {
    _messages.clear();
    await _chatbotService.clearChatHistory();
    notifyListeners();
  }

  void addWelcomeMessage() {
    if (_messages.isEmpty) {
      final welcomeMessage = ChatMessage(
        id: 'welcome',
        content: _getWelcomeMessage(),
        type: MessageType.bot,
        timestamp: DateTime.now(),
        languageCode: _currentLanguageCode,
      );
      _messages.add(welcomeMessage);
      notifyListeners();
    }
  }

  String _getWelcomeMessage() {
    switch (_currentLanguageCode) {
      case 'hi':
        return 'प्रिसिजन एग्री फार्म में आपका स्वागत है! 🌱\n\nमैं आपकी खेती में मदद करने के लिए यहाँ हूँ। आप मुझसे पूछ सकते हैं:\n• खाद और उर्वरक के बारे में\n• कटाई का सही समय\n• रोग और कीट नियंत्रण\n• मिट्टी की जांच और सुधार\n• मौसम के अनुसार सलाह\n\nआप क्या जानना चाहते हैं?';
      case 'mr':
        return 'प्रिसिजन एग्री फार्ममध्ये आपले स्वागत आहे! 🌱\n\nमी तुमच्या शेतीत मदत करण्यासाठी इथे आहे. तुम्ही मला विचारू शकता:\n• खते आणि खाद्याबद्दल\n• कापणीचा योग्य वेळ\n• रोग आणि कीड नियंत्रण\n• माती तपासणी आणि सुधारणा\n• हवामानानुसार सल्ला\n\nतुम्हाला काय जाणून घ्यायचे आहे?';
      default:
        return 'Welcome to Precision Agri Farm! 🌱\n\nI\'m here to help you with your farming. You can ask me about:\n• Fertilizers and soil nutrition\n• Best harvest timing\n• Disease and pest control\n• Soil testing and improvement\n• Weather-based advice\n\nWhat would you like to know?';
    }
  }
} 