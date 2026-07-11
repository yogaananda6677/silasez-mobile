// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fermentation_cycle_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FermentationCycleModel _$FermentationCycleModelFromJson(
  Map<String, dynamic> json,
) => FermentationCycleModel(
  id: json['id'] as String,
  siloId: json['silo_id'] as String,
  siloNama: json['silo_nama'] as String,
  peternakanId: json['peternakan_id'] as String?,
  startDate: DateTime.parse(json['start_date'] as String),
  endDate: DateTime.parse(json['end_date'] as String),
  actualEndDate: json['actual_end_date'] == null
      ? null
      : DateTime.parse(json['actual_end_date'] as String),
  plannedDurationDays: (json['planned_duration_days'] as num).toInt(),
  currentDay: (json['current_day'] as num).toInt(),
  isOverdue: json['is_overdue'] as bool,
  startDayName: json['start_day_name'] as String,
  endDayName: json['end_day_name'] as String,
  status: json['status'] as String,
  catatan: json['catatan'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$FermentationCycleModelToJson(
  FermentationCycleModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'silo_id': instance.siloId,
  'silo_nama': instance.siloNama,
  'peternakan_id': instance.peternakanId,
  'start_date': instance.startDate.toIso8601String(),
  'end_date': instance.endDate.toIso8601String(),
  'actual_end_date': instance.actualEndDate?.toIso8601String(),
  'planned_duration_days': instance.plannedDurationDays,
  'current_day': instance.currentDay,
  'is_overdue': instance.isOverdue,
  'start_day_name': instance.startDayName,
  'end_day_name': instance.endDayName,
  'status': instance.status,
  'catatan': instance.catatan,
  'created_at': instance.createdAt.toIso8601String(),
};
