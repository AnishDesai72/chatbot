import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../core/config/api_config.dart';
import '../../../core/utils/result.dart';
import '../models/message_model.dart';

/// AIService coordinates direct Gemini API calls to process user prompts.
class AIService {
  final GenerativeModel _model;

  AIService({GenerativeModel? model})
      : _model = model ??
            GenerativeModel(
              model: 'gemini-2.5-flash',
              apiKey: ApiConfig.geminiApiKey,
            );

  /// Calls the Gemini API directly with history context.
  /// Returns the reply string wrapped in a safe [Result] type.
  Future<Result<String, String>> sendMessage({
    required String conversationId,
    required List<MessageModel> history,
  }) async {
    debugPrint('AI_SERVICE: Sending message direct request to Gemini...');
    try {
      // Convert MessageModel history into Gemini Content objects
      final contents = history.map((msg) {
        final role = msg.role == MessageRole.user ? 'user' : 'model';
        return Content(role, [TextPart(msg.content)]);
      }).toList();

      // Generate content using the Gemini client
      final response = await _model.generateContent(contents);
      final reply = response.text;

      if (reply != null && reply.isNotEmpty) {
        return Success(reply);
      }
      return const Failure('No response returned from the Gemini API.');
    } catch (e) {
      debugPrint('AI_SERVICE: Failed to get response: $e');
      return Failure('Failed to connect to AI service: ${e.toString()}');
    }
  }
}
