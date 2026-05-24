import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String apiKey = 'AIzaSyCmSWWeQxqY2v2BFHsDt9asDpAOSXTcrlw';

  static Future<String> getWeatherAdvice(
    String condition,
    double temp,
    String city,
  ) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: apiKey,
      );

      final prompt = '''
You are a weather assistant for a demo Flutter app.

City: $city
Condition: $condition
Temperature: ${temp.toStringAsFixed(1)}°C

Write exactly two short sentences of practical advice.
Keep the tone warm and clear.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim();

      return text == null || text.isEmpty
          ? 'No AI advice is available right now. The live weather data above is still current.'
          : text;
    } catch (_) {
      return 'AI advice is unavailable right now. The live weather data above is still current.';
    }
  }
}
