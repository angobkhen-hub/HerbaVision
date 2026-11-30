class HerbScan {
  final String name;
  final String latinName;
  final int confidence; // 0-100
  final DateTime scannedAt;

  /// Full URL of the saved leaf photo, or null for scans without one.
  final String? imageUrl;

  HerbScan({
    required this.name,
    required this.latinName,
    required this.confidence,
    DateTime? scannedAt,
    this.imageUrl,
  }) : scannedAt = scannedAt ?? DateTime.now();
}