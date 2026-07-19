import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/chat_repository.dart';
import '../../data/models/chat_message.dart';

final chatHistoryProvider =
    FutureProvider.autoDispose<List<ChatMessage>>((ref) {
  return ref.read(chatRepositoryProvider).getHistory();
});

final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController(ref.read(chatRepositoryProvider));
});

class ChatState {
  const ChatState({
    required this.messages,
    this.isSending = false,
    this.errorMessage,
    this.lastFailedMessage,
  });

  factory ChatState.initial() => ChatState(
        messages: [
          ChatMessage.assistant(
            'Xin chào! Tôi là trợ lý JGMS. Tôi có thể hỗ trợ bạn về công việc, Jira và quy trình dự án.',
            id: 'welcome',
          ),
        ],
      );

  final List<ChatMessage> messages;
  final bool isSending;
  final String? errorMessage;
  final String? lastFailedMessage;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    String? errorMessage,
    String? lastFailedMessage,
    bool clearError = false,
    bool clearFailedMessage = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      lastFailedMessage: clearFailedMessage
          ? null
          : lastFailedMessage ?? this.lastFailedMessage,
    );
  }
}

class ChatController extends StateNotifier<ChatState> {
  ChatController(this._repository) : super(ChatState.initial());

  final ChatRepository _repository;

  Future<void> send(String message) async {
    final normalized = message.trim();
    if (normalized.isEmpty || state.isSending) return;
    await _submit(normalized, addUserMessage: true);
  }

  Future<void> retry() async {
    final message = state.lastFailedMessage;
    if (message == null || state.isSending) return;
    await _submit(message, addUserMessage: false);
  }

  void clear() {
    state = ChatState.initial();
  }

  Future<void> _submit(
    String message, {
    required bool addUserMessage,
  }) async {
    state = state.copyWith(
      messages: addUserMessage
          ? [...state.messages, ChatMessage.user(message)]
          : state.messages,
      isSending: true,
      clearError: true,
      clearFailedMessage: true,
    );
    try {
      final reply = await _repository.sendMessage(message);
      state = state.copyWith(
        messages: [...state.messages, ChatMessage.assistant(reply)],
        isSending: false,
        clearError: true,
        clearFailedMessage: true,
      );
    } catch (error) {
      state = state.copyWith(
        isSending: false,
        errorMessage: error.toString(),
        lastFailedMessage: message,
      );
    }
  }
}
