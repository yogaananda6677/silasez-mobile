import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/pakar_entity.dart';

part 'pakar_model.g.dart';

@JsonSerializable()
class PakarModel {
  final String id;
  final String fullname;
  final String email;
  final String? phone;

  @JsonKey(name: 'photo_url')
  final String? photoUrl;

  const PakarModel({
    required this.id,
    required this.fullname,
    required this.email,
    this.phone,
    this.photoUrl,
  });

  factory PakarModel.fromJson(Map<String, dynamic> json) =>
      _$PakarModelFromJson(json);

  Map<String, dynamic> toJson() => _$PakarModelToJson(this);

  PakarEntity toEntity() => PakarEntity(
    id: id,
    fullname: fullname,
    email: email,
    phone: phone,
    photoUrl: photoUrl,
  );
}
