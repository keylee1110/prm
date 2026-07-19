enum ChatSender { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.sentAt,
  });

  factory ChatMessage.user(String text, {DateTime? sentAt, String? id}) {
    final timestamp = sentAt ?? DateTime.now();
    return ChatMessage(
      id: id ?? 'user-${timestamp.microsecondsSinceEpoch}',
      text: text,
      sender: ChatSender.user,
      sentAt: timestamp,
    );
  }

  factory ChatMessage.assistant(String text, {DateTime? sentAt, String? id}) {
    final timestamp = sentAt ?? DateTime.now();
    return ChatMessage(
      id: id ?? 'assistant-${timestamp.microsecondsSinceEpoch}',
      text: text,
      sender: ChatSender.assistant,
      sentAt: timestamp,
    );
  }

  final String id;
  final String text;
  final ChatSender sender;
  final DateTime sentAt;
}
