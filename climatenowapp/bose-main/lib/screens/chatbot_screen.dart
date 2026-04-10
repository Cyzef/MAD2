import 'package:flutter/material.dart';
import '../services/weather_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({Key? key}) : super(key: key);

  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _messages.add(ChatMessage(
      text: "Hello! I'm your ClimateNow assistant. You can ask me about weather in any city!\n\nTry: \"weather in Mumbai\" or \"What's the temperature in Delhi?\"",
      isUser: false,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    String response = await _getBotResponse(text);

    if (!mounted) return;

    setState(() {
      _messages.add(ChatMessage(text: response, isUser: false));
      _isTyping = false;
    });
    _scrollToBottom();
  }

  Future<String> _getBotResponse(String userMessage) async {
    String msg = userMessage.toLowerCase().trim();

    if (msg.contains("hello") || msg.contains("hi") || msg.contains("hey")) {
      return "Hey there! Ask me about weather in any city. For example: \"weather in Pune\"";
    }

    if (msg.contains("help")) {
      return "I can help you with:\n- Weather in any city (e.g. \"weather in London\")\n- Temperature info (e.g. \"temperature in Tokyo\")\n- General weather questions\n\nJust type a city name!";
    }

    if (msg.contains("thank")) {
      return "You're welcome! Feel free to ask about weather anytime.";
    }

    // Try to extract city name for weather query
    String? city = _extractCity(msg);

    if (city != null) {
      try {
        Map<String, dynamic> weather = await WeatherService().getWeather(city);
        return "Weather in ${city[0].toUpperCase()}${city.substring(1)}:\n"
            "Temperature: ${weather['temp']}°C\n"
            "Humidity: ${weather['humidity']}%\n"
            "Condition: ${weather['description']}";
      } catch (e) {
        return "Sorry, I couldn't find weather data for \"$city\". Please check the city name and try again.";
      }
    }

    return "I'm not sure what you mean. Try asking about weather in a city!\nExample: \"weather in Mumbai\"";
  }

  String? _extractCity(String msg) {
    // Patterns like "weather in <city>", "temperature in <city>", etc.
    List<String> patterns = ["weather in ", "temperature in ", "climate in ", "forecast for ", "weather of ", "how is ", "what's the weather in "];
    for (String pattern in patterns) {
      if (msg.contains(pattern)) {
        String city = msg.split(pattern).last.replaceAll("?", "").trim();
        if (city.isNotEmpty) return city;
      }
    }

    // If message is just a city name (single or two words, no common words)
    List<String> commonWords = ["what", "how", "the", "is", "weather", "tell", "me", "about", "please", "get"];
    List<String> words = msg.replaceAll("?", "").split(" ").where((w) => w.isNotEmpty && !commonWords.contains(w)).toList();
    if (words.length == 1 || words.length == 2) {
      String possibleCity = words.join(" ");
      if (possibleCity.length >= 2) return possibleCity;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather Chatbot"),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.only(left: 16, bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("Bot is typing...", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Ask about weather...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF1E88E5),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () => _sendMessage(_controller.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: message.isUser ? const Color(0xFF1E88E5) : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(message.isUser ? 15 : 0),
            bottomRight: Radius.circular(message.isUser ? 0 : 15),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: message.isUser ? Colors.white : Colors.black87,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
