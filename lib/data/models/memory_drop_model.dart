import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/memory_drop.dart';

part 'memory_drop_model.g.dart';

@JsonSerializable()
class MemoryDropModel {
  final String? id;
  final String? title;
  final String? message;
  final String? location;
  final bool? locked;
  final bool? isFavorite;
  final DateTime? createdAt;

  const MemoryDropModel({
    this.id,
    this.title,
    this.message,
    this.location,
    this.locked,
    this.isFavorite,
    this.createdAt,
  });

  factory MemoryDropModel.fromEntity(MemoryDrop drop) => MemoryDropModel(
    id: drop.id,
    title: drop.title,
    message: drop.message,
    location: drop.location,
    locked: drop.locked,
    isFavorite: drop.isFavorite,
    createdAt: drop.createdAt,
  );

  factory MemoryDropModel.fromJson(Map<String, dynamic> json) =>
      _$MemoryDropModelFromJson(json);

  Map<String, dynamic> toJson() => _$MemoryDropModelToJson(this);

  MemoryDrop toEntity() {
    return MemoryDrop(
      id: id ?? '',
      title: title ?? 'Без названия',
      message: message ?? '',
      location: location ?? 'Неизвестное место',
      locked: locked ?? false,
      isFavorite: isFavorite ?? false,
      createdAt: createdAt,
    );
  }
}
