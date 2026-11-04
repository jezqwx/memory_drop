// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_drop_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemoryDropModel _$MemoryDropModelFromJson(Map<String, dynamic> json) =>
    MemoryDropModel(
      id: json['id'] as String?,
      title: json['title'] as String?,
      message: json['message'] as String?,
      location: json['location'] as String?,
      locked: json['locked'] as bool?,
      isFavorite: json['isFavorite'] as bool?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      localPhotoBase64: json['localPhotoBase64'] as String?,
    );

Map<String, dynamic> _$MemoryDropModelToJson(MemoryDropModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'message': instance.message,
      'location': instance.location,
      'locked': instance.locked,
      'isFavorite': instance.isFavorite,
      'createdAt': instance.createdAt?.toIso8601String(),
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'localPhotoBase64': instance.localPhotoBase64,
    };
