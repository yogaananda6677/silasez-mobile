import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/fermentation_cycle_entity.dart';

part 'fermentation_cycle_model.g.dart';

/// Representasi response `POST/GET /silo/{id}/fermentasi/...` persis
/// seperti bentuk JSON backend (lihat `app/schemas/fermentation.py` ->
/// `FermentationCycleResponse`).
@JsonSerializable()
class FermentationCycleModel {
  final String id;

  @JsonKey(name: 'silo_id')
  final String siloId;

  @JsonKey(name: 'silo_nama')
  final String siloNama;

  @JsonKey(name: 'peternakan_id')
  final String? peternakanId;

  @JsonKey(name: 'start_date')
  final DateTime startDate;

  @JsonKey(name: 'end_date')
  final DateTime endDate;

  @JsonKey(name: 'actual_end_date')
  final DateTime? actualEndDate;

  @JsonKey(name: 'planned_duration_days')
  final int plannedDurationDays;

  @JsonKey(name: 'current_day')
  final int currentDay;

  @JsonKey(name: 'is_overdue')
  final bool isOverdue;

  @JsonKey(name: 'start_day_name')
  final String startDayName;

  @JsonKey(name: 'end_day_name')
  final String endDayName;

  final String status;
  final String? catatan;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const FermentationCycleModel({
    required this.id,
    required this.siloId,
    required this.siloNama,
    required this.peternakanId,
    required this.startDate,
    required this.endDate,
    required this.actualEndDate,
    required this.plannedDurationDays,
    required this.currentDay,
    required this.isOverdue,
    required this.startDayName,
    required this.endDayName,
    required this.status,
    required this.catatan,
    required this.createdAt,
  });

  factory FermentationCycleModel.fromJson(Map<String, dynamic> json) =>
      _$FermentationCycleModelFromJson(json);

  Map<String, dynamic> toJson() => _$FermentationCycleModelToJson(this);

  FermentationCycleEntity toEntity() => FermentationCycleEntity(
    id: id,
    siloId: siloId,
    siloNama: siloNama,
    peternakanId: peternakanId,
    startDate: startDate,
    endDate: endDate,
    actualEndDate: actualEndDate,
    plannedDurationDays: plannedDurationDays,
    currentDay: currentDay,
    isOverdue: isOverdue,
    startDayName: startDayName,
    endDayName: endDayName,
    status: status,
    catatan: catatan,
    createdAt: createdAt,
  );
}
