enum MessageSender {
  user,
  ai,
}

class ChatMessage {
  final String id;
  final String text;
  final DateTime timestamp;
  final MessageSender sender;
  final bool isVoice;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.sender,
    this.isVoice = false,
  });
}