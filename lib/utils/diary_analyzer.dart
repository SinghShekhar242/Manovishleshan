class DiaryAnalysisResult {
  final int stress;
  final int sadness;
  final int anxiety;
  final int positivity;

  DiaryAnalysisResult({
    required this.stress,
    required this.sadness,
    required this.anxiety,
    required this.positivity,
  });
}

class DiaryAnalyzer {
  static DiaryAnalysisResult analyze(List<String> entries) {
    int stress = 0;
    int sadness = 0;
    int anxiety = 0;
    int positivity = 0;

    final stressWords = [
      'ताण',
      'थकलो',
      'दमलो',
      'stress',
      'overwhelmed'
    ];

    final sadWords = [
      'दुःख',
      'उदास',
      'वाईट',
      'रडू',
      'lonely'
    ];

    final anxietyWords = [
      'भीती',
      'घाबर',
      'चिंता',
      'panic',
      'anxious'
    ];

    final positiveWords = [
      'छान',
      'आनंद',
      'शांत',
      'happy',
      'good'
    ];

    for (final entry in entries) {
      final text = entry.toLowerCase();

      if (stressWords.any(text.contains)) stress++;
      if (sadWords.any(text.contains)) sadness++;
      if (anxietyWords.any(text.contains)) anxiety++;
      if (positiveWords.any(text.contains)) positivity++;
    }

    return DiaryAnalysisResult(
      stress: stress,
      sadness: sadness,
      anxiety: anxiety,
      positivity: positivity,
    );
  }
}
