import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/chat_message.dart';

class ChatbotService {
  static const String _apiKey = 'your-openai-api-key-here'; // Replace with actual API key
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  
  // Smart farming knowledge base for different languages
  static const Map<String, Map<String, List<String>>> _farmingKnowledge = {
    'en': {
      'fertilizer': [
        "For better crop growth, I recommend using organic fertilizers like compost or manure. Apply 2-3 kg per square meter before planting.",
        "Based on your soil type, you should use NPK fertilizer in a 20-20-20 ratio. Apply it every 15 days during the growing season.",
        "For leafy vegetables, use nitrogen-rich fertilizers. For root crops, use phosphorus-rich fertilizers.",
        "Always test your soil pH before applying fertilizers. Most crops prefer a pH between 6.0 and 7.0."
      ],
      'harvest': [
        "The best time to harvest depends on your crop. Most vegetables are ready when they reach their mature size and color.",
        "For leafy vegetables, harvest in the morning when they're crisp. For fruits, wait until they're fully ripe.",
        "Check for signs of maturity: color change, size, and firmness. Don't harvest too early or too late.",
        "Harvest during dry weather to prevent disease spread. Use clean, sharp tools for cutting."
      ],
      'disease': [
        "For disease prevention, ensure proper crop rotation and maintain adequate spacing between plants.",
        "Common signs of plant disease include yellowing leaves, spots, wilting, and stunted growth.",
        "Use neem oil or copper-based fungicides for fungal diseases. Remove and destroy infected plants.",
        "Improve air circulation and avoid overhead watering to prevent fungal diseases."
      ],
      'pest': [
        "For pest control, use integrated pest management. Start with natural predators like ladybugs.",
        "Common pests include aphids, caterpillars, and spider mites. Check plants regularly for early detection.",
        "Use neem oil or insecticidal soap for mild infestations. For severe cases, consider organic pesticides.",
        "Plant companion crops like marigolds to naturally repel pests."
      ],
      'soil': [
        "Test your soil regularly for pH, nitrogen, phosphorus, and potassium levels.",
        "Add organic matter like compost to improve soil structure and water retention.",
        "For clay soil, add sand and organic matter. For sandy soil, add clay and organic matter.",
        "Maintain soil moisture but avoid overwatering. Most crops need 1-2 inches of water per week."
      ],
      'weather': [
        "Monitor weather forecasts regularly. Protect crops from extreme weather conditions.",
        "Use row covers or greenhouses for temperature-sensitive crops during cold weather.",
        "Ensure proper drainage to prevent waterlogging during heavy rains.",
        "Adjust irrigation schedules based on rainfall and temperature conditions."
      ]
    },
    'hi': {
      'fertilizer': [
        "बेहतर फसल विकास के लिए, मैं कम्पोस्ट या खाद जैसे जैविक उर्वरकों का उपयोग करने की सलाह देता हूं। रोपण से पहले प्रति वर्ग मीटर 2-3 किलो लगाएं।",
        "आपकी मिट्टी के प्रकार के आधार पर, आपको 20-20-20 अनुपात में NPK उर्वरक का उपयोग करना चाहिए। बढ़ते मौसम के दौरान हर 15 दिन में लगाएं।",
        "पत्तेदार सब्जियों के लिए, नाइट्रोजन युक्त उर्वरकों का उपयोग करें। जड़ वाली फसलों के लिए, फास्फोरस युक्त उर्वरकों का उपयोग करें।",
        "उर्वरक लगाने से पहले हमेशा अपनी मिट्टी का pH टेस्ट करें। अधिकांश फसलें 6.0 और 7.0 के बीच pH पसंद करती हैं।"
      ],
      'harvest': [
        "कटाई का सबसे अच्छा समय आपकी फसल पर निर्भर करता है। अधिकांश सब्जियां तब तैयार होती हैं जब वे अपना परिपक्व आकार और रंग प्राप्त कर लेती हैं।",
        "पत्तेदार सब्जियों के लिए, सुबह में कटाई करें जब वे कुरकुरी हों। फलों के लिए, पूरी तरह से पकने तक प्रतीक्षा करें।",
        "परिपक्वता के संकेतों की जांच करें: रंग परिवर्तन, आकार, और कठोरता। बहुत जल्दी या बहुत देर से कटाई न करें।",
        "रोग फैलने से रोकने के लिए सूखे मौसम में कटाई करें। काटने के लिए साफ, तेज औजारों का उपयोग करें।"
      ],
      'disease': [
        "रोग की रोकथाम के लिए, उचित फसल रोटेशन सुनिश्चित करें और पौधों के बीच पर्याप्त दूरी बनाए रखें।",
        "पौधों के रोग के सामान्य संकेतों में पीले पत्ते, धब्बे, मुरझाना और विकास में रुकावट शामिल हैं।",
        "फंगल रोगों के लिए नीम का तेल या तांबे आधारित फंगीसाइड का उपयोग करें। संक्रमित पौधों को हटा दें और नष्ट कर दें।",
        "फंगल रोगों को रोकने के लिए वायु परिसंचरण में सुधार करें और ऊपर से पानी देने से बचें।"
      ],
      'pest': [
        "कीट नियंत्रण के लिए, एकीकृत कीट प्रबंधन का उपयोग करें। लेडीबग्स जैसे प्राकृतिक शिकारियों से शुरू करें।",
        "सामान्य कीटों में एफिड्स, कैटरपिलर और स्पाइडर माइट्स शामिल हैं। शीघ्र पता लगाने के लिए पौधों की नियमित जांच करें।",
        "हल्के संक्रमण के लिए नीम का तेल या कीटनाशक साबुन का उपयोग करें। गंभीर मामलों के लिए, जैविक कीटनाशकों पर विचार करें।",
        "कीटों को स्वाभाविक रूप से दूर रखने के लिए गेंदे जैसी साथी फसलें लगाएं।"
      ],
      'soil': [
        "pH, नाइट्रोजन, फास्फोरस और पोटेशियम के स्तर के लिए अपनी मिट्टी की नियमित जांच करें।",
        "मिट्टी की संरचना और पानी की धारण क्षमता में सुधार के लिए कम्पोस्ट जैसे जैविक पदार्थ जोड़ें।",
        "चिकनी मिट्टी के लिए, रेत और जैविक पदार्थ जोड़ें। रेतीली मिट्टी के लिए, मिट्टी और जैविक पदार्थ जोड़ें।",
        "मिट्टी की नमी बनाए रखें लेकिन अधिक पानी देने से बचें। अधिकांश फसलों को प्रति सप्ताह 1-2 इंच पानी की आवश्यकता होती है।"
      ],
      'weather': [
        "नियमित रूप से मौसम पूर्वानुमान की निगरानी करें। चरम मौसम की स्थिति से फसलों की रक्षा करें।",
        "ठंडे मौसम के दौरान तापमान-संवेदनशील फसलों के लिए पंक्ति कवर या ग्रीनहाउस का उपयोग करें।",
        "भारी बारिश के दौरान जलभराव को रोकने के लिए उचित जल निकासी सुनिश्चित करें।",
        "वर्षा और तापमान की स्थिति के आधार पर सिंचाई कार्यक्रम को समायोजित करें।"
      ]
    },
    'mr': {
      'fertilizer': [
        "चांगल्या पीक वाढीसाठी, मी कंपोस्ट किंवा शेण सारखे सेंद्रिय खते वापरण्याची शिफारस करतो. लावण्यापूर्वी प्रति चौरस मीटर 2-3 किलो लावा.",
        "तुमच्या मातीच्या प्रकारावर आधारित, तुम्ही 20-20-20 प्रमाणात NPK खते वापरावे. वाढीच्या हंगामात दर 15 दिवसांनी लावा.",
        "पाने असलेल्या भाज्यांसाठी, नायट्रोजनयुक्त खते वापरा. मुळे असलेल्या पिकांसाठी, फॉस्फरसयुक्त खते वापरा.",
        "खते लावण्यापूर्वी नेहमी तुमच्या मातीचा pH तपासा. बहुतेक पिके 6.0 आणि 7.0 दरम्यानचा pH पसंद करतात."
      ],
      'harvest': [
        "कापणीचा सर्वोत्तम वेळ तुमच्या पीकावर अवलंबून असतो. बहुतेक भाज्या त्यांचा परिपक्व आकार आणि रंग प्राप्त करतात तेव्हा तयार असतात.",
        "पाने असलेल्या भाज्यांसाठी, सकाळी कापणी करा जेव्हा त्या कुरकुरीत असतात. फळांसाठी, ते पूर्णपणे पिकेपर्यंत प्रतीक्षा करा.",
        "परिपक्वतेच्या चिन्हांची तपासणी करा: रंग बदल, आकार आणि कडकपणा. खूप लवकर किंवा खूप उशीरा कापणी करू नका.",
        "रोग पसरण्यापासून रोखण्यासाठी कोरड्या हवामानात कापणी करा. कापण्यासाठी स्वच्छ, तीक्ष्ण साधने वापरा."
      ],
      'disease': [
        "रोग प्रतिबंधासाठी, योग्य पीक फेरफार सुनिश्चित करा आणि रोपांमध्ये योग्य अंतर राखा.",
        "वनस्पती रोगांच्या सामान्य चिन्हांमध्ये पिवळे पाने, डाग, मुरझणे आणि वाढीत अडथळा यांचा समावेश आहे.",
        "फंगल रोगांसाठी नीम तेल किंवा तांब्यावर आधारित फंगिसायड वापरा. संक्रमित रोपे काढून टाका आणि नष्ट करा.",
        "फंगल रोगांना रोखण्यासाठी वायु परिसंचरण सुधारा आणि वरून पाणी देणे टाळा."
      ],
      'pest': [
        "कीड नियंत्रणासाठी, एकात्मिक कीड व्यवस्थापन वापरा. लेडीबग्स सारख्या नैसर्गिक शिकारी पक्ष्यांपासून सुरुवात करा.",
        "सामान्य कीडांमध्ये एफिड्स, सुरवंट आणि कोळी माइट्स यांचा समावेश आहे. लवकर शोधण्यासाठी रोपांची नियमित तपासणी करा.",
        "हलक्या संसर्गासाठी नीम तेल किंवा कीटकनाशक साबण वापरा. गंभीर प्रकरणांसाठी, सेंद्रिय कीटकनाशके विचारात घ्या.",
        "कीडांना नैसर्गिकरित्या दूर ठेवण्यासाठी झेंडू सारखे सहकारी पीक लावा."
      ],
      'soil': [
        "pH, नायट्रोजन, फॉस्फरस आणि पोटॅशियम पातळीसाठी तुमच्या मातीची नियमित तपासणी करा.",
        "मातीची रचना आणि पाण्याची धरून ठेवण्याची क्षमता सुधारण्यासाठी कंपोस्ट सारखे सेंद्रिय पदार्थ जोडा.",
        "चिकणमातीसाठी, वाळू आणि सेंद्रिय पदार्थ जोडा. वाळूमातीसाठी, चिकणमाती आणि सेंद्रिय पदार्थ जोडा.",
        "मातीची आर्द्रता राखा पण जास्त पाणी देणे टाळा. बहुतेक पिकांना दर आठवड्याला 1-2 इंच पाणी लागते."
      ],
      'weather': [
        "नियमितपणे हवामान अंदाजांचे निरीक्षण करा. अत्यंत हवामान परिस्थितीपासून पिकांचे संरक्षण करा.",
        "थंड हवामानात तापमान-संवेदनशील पिकांसाठी पंक्ती कव्हर किंवा हरितगृहे वापरा.",
        "जड पावसादरम्यान पाणी साचणे रोखण्यासाठी योग्य पाणी निचरा सुनिश्चित करा.",
        "पाऊस आणि तापमान परिस्थितीनुसार सिंचन वेळापत्रक समायोजित करा."
      ]
    }
  };

  Future<String> sendMessage(String message, String languageCode) async {
    try {
      // Try OpenAI API first
      final response = await _callOpenAI(message, languageCode);
      if (response.isNotEmpty) {
        return response;
      }
    } catch (e) {
      print('OpenAI API error: $e');
    }

    // Fallback to intelligent farming knowledge base
    return _getIntelligentResponse(message, languageCode);
  }

  Future<String> _callOpenAI(String message, String languageCode) async {
    if (_apiKey == 'your-openai-api-key-here') {
      return ''; // Return empty to trigger fallback
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': _buildPrompt(languageCode),
            },
            {
              'role': 'user',
              'content': message,
            },
          ],
          'max_tokens': 300,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? '';
      }
    } catch (e) {
      print('OpenAI API call failed: $e');
    }

    return '';
  }

  String _buildPrompt(String languageCode) {
    final languageName = {
      'en': 'English',
      'hi': 'Hindi',
      'mr': 'Marathi',
    }[languageCode] ?? 'English';

    return '''
You are an AI farming assistant for Precision Agriculture Farm. 
Respond in $languageName language only.
Provide helpful advice about:
- Crop management and best practices
- Soil health and fertilization
- Pest and disease control
- Harvest timing and techniques
- Weather impact on farming
- Sustainable farming methods

Keep responses concise, practical, and farmer-friendly.
If you don't know something specific, suggest consulting local agricultural experts.
''';
  }

  String _getIntelligentResponse(String message, String languageCode) {
    final lowerMessage = message.toLowerCase();
    final knowledge = _farmingKnowledge[languageCode] ?? _farmingKnowledge['en']!;
    
    // Keywords for different farming topics
    final keywords = {
      'fertilizer': ['fertilizer', 'fertiliser', 'खाद', 'खते', 'खत', 'compost', 'manure', 'npk', 'nitrogen', 'phosphorus', 'potassium'],
      'harvest': ['harvest', 'कटाई', 'कापणी', 'harvesting', 'ripe', 'mature', 'ready', 'pick', 'collect'],
      'disease': ['disease', 'रोग', 'रोग', 'sick', 'infected', 'fungal', 'bacterial', 'virus', 'yellow', 'spots', 'wilting'],
      'pest': ['pest', 'कीट', 'कीड', 'insect', 'bug', 'aphid', 'caterpillar', 'mite', 'ladybug', 'natural'],
      'soil': ['soil', 'मिट्टी', 'माती', 'ph', 'acidity', 'alkaline', 'clay', 'sandy', 'organic', 'compost'],
      'weather': ['weather', 'मौसम', 'हवामान', 'rain', 'temperature', 'cold', 'hot', 'drought', 'flood', 'forecast']
    };
    
    // Find the most relevant topic
    String? bestTopic;
    int maxMatches = 0;
    
    for (final entry in keywords.entries) {
      int matches = 0;
      for (final keyword in entry.value) {
        if (lowerMessage.contains(keyword)) {
          matches++;
        }
      }
      if (matches > maxMatches) {
        maxMatches = matches;
        bestTopic = entry.key;
      }
    }
    
    // If we found a relevant topic, return a specific response
    if (bestTopic != null && knowledge.containsKey(bestTopic)) {
      final responses = knowledge[bestTopic]!;
      final randomIndex = DateTime.now().millisecondsSinceEpoch % responses.length;
      return responses[randomIndex];
    }
    
    // If no specific topic found, provide a general helpful response
    final generalResponses = {
      'en': [
        "I'm here to help you with your farming questions! What would you like to know about crop management, soil health, pest control, harvesting, or weather conditions?",
        "I can provide advice on fertilizers, disease prevention, soil testing, and best farming practices. What specific issue are you facing?",
        "For better crop yields, I recommend regular soil testing, proper irrigation, and integrated pest management. What would you like to learn more about?"
      ],
      'hi': [
        "मैं आपकी खेती के सवालों में मदद करने के लिए यहाँ हूँ! फसल प्रबंधन, मिट्टी की सेहत, कीट नियंत्रण, कटाई, या मौसम की स्थिति के बारे में आप क्या जानना चाहते हैं?",
        "मैं उर्वरकों, रोग की रोकथाम, मिट्टी की जांच, और सर्वोत्तम खेती प्रथाओं के बारे में सलाह दे सकता हूं। आपको क्या विशेष समस्या आ रही है?",
        "बेहतर फसल उपज के लिए, मैं नियमित मिट्टी की जांच, उचित सिंचाई, और एकीकृत कीट प्रबंधन की सलाह देता हूं। आप किस बारे में और जानना चाहते हैं?"
      ],
      'mr': [
        "मी तुमच्या शेतीच्या प्रश्नांमध्ये मदत करण्यासाठी इथे आहे! पीक व्यवस्थापन, मातीचे आरोग्य, कीटक नियंत्रण, कापणी, किंवा हवामान परिस्थितीबद्दल तुम्हाला काय जाणून घ्यायचे आहे?",
        "मी खते, रोग प्रतिबंध, माती तपासणी, आणि सर्वोत्तम शेती पद्धतींबद्दल सल्ला देऊ शकतो. तुम्हाला काय विशिष्ट समस्या येत आहे?",
        "चांगल्या पीक उत्पादनासाठी, मी नियमित माती तपासणी, योग्य सिंचन, आणि एकात्मिक कीड व्यवस्थापनाची शिफारस करतो. तुम्हाला काय अधिक जाणून घ्यायचे आहे?"
      ]
    };
    
    final responses = generalResponses[languageCode] ?? generalResponses['en']!;
    final randomIndex = DateTime.now().millisecondsSinceEpoch % responses.length;
    return responses[randomIndex];
  }

  Future<void> saveChatHistory(List<ChatMessage> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = messages.map((msg) => msg.toJson()).toList();
      await prefs.setString('chat_history', jsonEncode(messagesJson));
    } catch (e) {
      print('Error saving chat history: $e');
    }
  }

  Future<List<ChatMessage>> loadChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString('chat_history');
      if (historyJson != null) {
        final messagesList = jsonDecode(historyJson) as List;
        return messagesList.map((json) => ChatMessage.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error loading chat history: $e');
    }
    return [];
  }

  Future<void> clearChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('chat_history');
    } catch (e) {
      print('Error clearing chat history: $e');
    }
  }
} 