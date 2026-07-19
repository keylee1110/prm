import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import 'models/chat_message.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.read(dioProvider));
});

class ChatRepository {
  ChatRepository(this._dio);

  final Dio _dio;

  Future<String> sendMessage(String message) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/Chat',
        data: {'message': message},
      );
      final reply = response.data?['reply']?.toString().trim() ?? '';
      if (reply.isEmpty) {
        throw const ApiException('Trợ lý chưa trả về nội dung. Hãy thử lại.');
      }
      return reply;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<ChatMessage>> getHistory() async {
    try {
      final response = await _dio.get<List<dynamic>>('/Chat/history');
      final messages = <ChatMessage>[];
      for (var index = 0; index < (response.data ?? const []).length; index++) {
        final value = response.data![index];
        if (value is! Map<String, dynamic>) continue;
        final timestamp =
            _date(value['createdAt'] ?? value['time'] ?? value['timestamp']);
        final recordId = (value['id'] ?? index).toString();
        final question = value['message']?.toString().trim() ?? '';
        final reply = value['reply']?.toString().trim() ?? '';
        if (question.isNotEmpty) {
          messages.add(ChatMessage.user(
            question,
            id: 'history-user-$recordId',
            sentAt: timestamp,
          ));
        }
        if (reply.isNotEmpty) {
          messages.add(ChatMessage.assistant(
            reply,
            id: 'history-assistant-$recordId',
            sentAt: timestamp,
          ));
        }
      }
      return messages;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static DateTime _date(dynamic value) {
    return DateTime.tryParse(value?.toString() ?? '')?.toLocal() ??
        DateTime.now();
  }
}
