class LocationSelection {
  const LocationSelection({
    required this.latitude,
    required this.longitude,
    this.displayName,
  });

  final double latitude;
  final double longitude;
  final String? displayName;

  String get coordinates =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}
