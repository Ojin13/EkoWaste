class StringTrimmer {
  static String trim(String value, int maxLength) {
    if (value.length > maxLength) {
      return value.substring(0, maxLength).replaceAll('\n', ' ') + '...';
    }
    return value;
  }
}
