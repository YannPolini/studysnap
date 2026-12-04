class AppConfig {
  static const apiKey = String.fromEnvironment('OPENAI_API_KEY');
  static const model =
      String.fromEnvironment('OPENAI_MODEL', defaultValue: 'gpt-4.1-mini');
}
