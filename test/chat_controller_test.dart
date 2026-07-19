import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/chat/data/chat_repository.dart';
import 'package:jgms_mobile/features/chat/presentation/providers/chat_providers.dart';

void main() {
  test('send appends user message and assistant reply', () async {
    final repository = _FakeChatRepository(replies: ['Phản hồi từ JGMS']);
    final controller = ChatController(repository);

    await controller.send('Tôi cần hỗ trợ');

    expect(controller.state.messages, hasLength(3));
    expect(controller.state.messages[1].text, 'Tôi cần hỗ trợ');
    expect(controller.state.messages[2].text, 'Phản hồi từ JGMS');
    expect(controller.state.errorMessage, isNull);
  });

  test('retry resends failed prompt without duplicating user message',
      () async {
    final repository = _FakeChatRepository(
      replies: ['Đã kết nối lại'],
      failuresBeforeSuccess: 1,
    );
    final controller = ChatController(repository);

    await controller.send('Kiểm tra retry');
    expect(controller.state.errorMessage, isNotNull);
    expect(controller.state.messages, hasLength(2));

    await controller.retry();
    expect(controller.state.errorMessage, isNull);
    expect(controller.state.messages, hasLength(3));
    expect(controller.state.messages[2].text, 'Đã kết nối lại');
    expect(repository.requests, ['Kiểm tra retry', 'Kiểm tra retry']);
  });

  test('clear resets the current session to welcome message', () async {
    final controller = ChatController(
      _FakeChatRepository(replies: ['Xin chào']),
    );
    await controller.send('Hello');

    controller.clear();

    expect(controller.state.messages, hasLength(1));
    expect(controller.state.messages.single.id, 'welcome');
  });
}

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository({
    required this.replies,
    this.failuresBeforeSuccess = 0,
  }) : super(Dio());

  final List<String> replies;
  final int failuresBeforeSuccess;
  final List<String> requests = [];
  int _attempts = 0;

  @override
  Future<String> sendMessage(String message) async {
    requests.add(message);
    _attempts++;
    if (_attempts <= failuresBeforeSuccess) {
      throw Exception('Mất kết nối');
    }
    return replies.removeAt(0);
  }
}
