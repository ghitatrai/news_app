extension StringExtensions on String {
  /// Capitalize first letter of each word
  String get titleCase => split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  /// Truncate with ellipsis
  String truncate(int maxLength) =>
      length > maxLength ? '${substring(0, maxLength)}...' : this;

  /// Check if string is a valid URL
  bool get isValidUrl =>
      Uri.tryParse(this)?.hasAbsolutePath ?? false;
}