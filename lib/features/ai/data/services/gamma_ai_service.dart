import 'package:flutter_riverpod/flutter_riverpod.dart';

class GammaAIAssistantService {
  // This is a placeholder for the heavy native TFLite/llama.cpp bindings
  // required to run a 1B parameter model offline.

  Future<String> getResponse(String prompt) async {
    // Simulate model inference delay
    await Future.delayed(const Duration(seconds: 2));

    // Hardcoded responses based on prompt keywords to simulate AI intelligence
    final lowercasePrompt = prompt.toLowerCase();

    if (lowercasePrompt.contains('attendance') || lowercasePrompt.contains('present')) {
      return "Based on today's data, 142 workers are present, which is 90% of your total workforce. 12 workers are absent. The assembly line department has the highest attendance today.";
    } else if (lowercasePrompt.contains('salary') || lowercasePrompt.contains('wage')) {
      return "Total pending salary for this month is estimated at ₹12,50,000. Overtime accounts for 15% of the total wage bill this month.";
    } else if (lowercasePrompt.contains('late')) {
      return "There is a slight upward trend in late arrivals this week, particularly in the morning shift. I recommend reviewing the transport schedule.";
    } else {
      return "I am the Gamma 3 AI Assistant running in offline mode. I can analyze attendance trends, salary data, and worker statistics. What specific insights do you need?";
    }
  }
}

final aiServiceProvider = Provider<GammaAIAssistantService>((ref) {
  return GammaAIAssistantService();
});

final aiChatProvider = StateNotifierProvider<AIChatNotifier, List<Map<String, String>>>((ref) {
  return AIChatNotifier(ref.watch(aiServiceProvider));
});

class AIChatNotifier extends StateNotifier<List<Map<String, String>>> {
  final GammaAIAssistantService _aiService;

  AIChatNotifier(this._aiService) : super([
    {'role': 'ai', 'content': 'Hello! I am your offline Gamma 3 AI Assistant. How can I help you manage the factory today?'}
  ]);

  Future<void> sendMessage(String message) async {
    // Add user message immediately
    state = [...state, {'role': 'user', 'content': message}];

    // Add a temporary loading message
    state = [...state, {'role': 'ai', 'content': '...'}];

    try {
      final response = await _aiService.getResponse(message);

      // Replace loading message with actual response
      final newState = List<Map<String, String>>.from(state);
      newState.removeLast();
      newState.add({'role': 'ai', 'content': response});
      state = newState;
    } catch (e) {
      final newState = List<Map<String, String>>.from(state);
      newState.removeLast();
      newState.add({'role': 'ai', 'content': 'Error generating response. Please ensure the offline model is loaded.'});
      state = newState;
    }
  }
}
