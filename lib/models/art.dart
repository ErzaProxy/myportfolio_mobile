import 'package:json_annotation/json_annotation.dart';

part 'art.g.dart';

/// Model Artfolio yang sinkron dengan ArtSerializer di Django REST Framework.
@JsonSerializable(fieldRename: FieldRename.snake)
class Art {
  const Art({
    required this.nama,
    required this.deskripsi,
    required this.url,
    this.id,
    this.loveCount = 0,
    this.isLoved = false,
    this.lovedByNames = '',
  });

  factory Art.fromJson(Map<String, dynamic> json) => _$ArtFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String nama;
  final String deskripsi;
  final String url;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int loveCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isLoved;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String lovedByNames;

  Map<String, dynamic> toJson() => _$ArtToJson(this);
}
