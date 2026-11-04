import 'dart:typed_data';

class MemoryDrop {
  final String id;
  final String title;
  final String message;
  final String location;
  final bool locked;
  final bool isFavorite;
  final DateTime? createdAt;
  final double? latitude;
  final double? longitude;
  final Uint8List? photoBytes;

  const MemoryDrop({
    required this.id,
    required this.title,
    this.message = '',
    required this.location,
    required this.locked,
    this.isFavorite = false,
    this.createdAt,
    this.latitude,
    this.longitude,
    this.photoBytes,
  });

  MemoryDrop copyWith({
    String? id,
    String? title,
    String? message,
    String? location,
    bool? locked,
    bool? isFavorite,
    DateTime? createdAt,
    double? latitude,
    double? longitude,
    Uint8List? photoBytes,
  }) {
    return MemoryDrop(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      location: location ?? this.location,
      locked: locked ?? this.locked,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoBytes: photoBytes ?? this.photoBytes,
    );
  }
}
