import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/chat/data/chat_repository.dart';
import 'package:jgms_mobile/features/chat/data/models/chat_message.dart';
import 'package:jgms_mobile/features/chat/presentation/providers/chat_providers.dart';
import 'package:jgms_mobile/features/chat/presentation/screens/chat_screen.dart';

void main() {
  testWidgets('sends a message and renders assistant formatting',
      (tester) async {
    final repository = _FakeChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatControllerProvider.overrideWith(
            (ref) => ChatController(repository),
          ),
          chatHistoryProvider.overrideWith(
            (ref) async => <ChatMessage>[],
          ),
        ],
        child: const MaterialApp(home: ChatScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Hỗ trợ Jira');
    await tester.tap(find.byTooltip('Gửi tin nhắn'));
    await tester.pumpAndSettle();

    expect(find.text('Hỗ trợ Jira'), findsOneWidget);
    expect(find.textContaining('Đồng bộ issue'), findsOneWidget);
    expect(repository.requests, ['Hỗ trợ Jira']);
  });

  testWidgets('history tab exposes error and retry action', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatControllerProvider.overrideWith(
            (ref) => ChatController(_FakeChatRepository()),
          ),
          chatHistoryProvider.overrideWith(
            (ref) => Future<List<ChatMessage>>.error('Lỗi lịch sử'),
          ),
        ],
        child: const MaterialApp(home: ChatScreen()),
      ),
    );

    await tester.tap(find.text('Lịch sử'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Lỗi lịch sử'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository() : super(Dio());

  final List<String> requests = [];

  @override
  Future<String> sendMessage(String message) async {
    requests.add(message);
    return '**Gợi ý**\n\n- Đồng bộ issue\n- Kiểm tra trạng thái';
  }
}
