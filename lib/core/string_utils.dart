extension StringNormalization on String {
  /// Normalizes backend strings like "DISNEY_HOTSTAR" to "Disney Hotstar"
  String toNormalCase() {
    if (isEmpty) return this;
    
    // Replace underscores with spaces
    String text = replaceAll('_', ' ');
    
    // Split into words
    List<String> words = text.toLowerCase().split(' ');
    
    // Capitalize each word
    for (int i = 0; i < words.length; i++) {
      if (words[i].isNotEmpty) {
        words[i] = words[i][0].toUpperCase() + words[i].substring(1);
      }
    }
    
    return words.join(' ');
  }
}
