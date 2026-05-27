import 'package:json_annotation/json_annotation.dart';

/// step1-> add code-> part 'base_resp.g.dart';
/// step2-> add annotation-> @JsonSerializable()
/// step3-> run cmd-> dart run build_runner build

part 'base_common_resp.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class BaseCommonResp<T> {
  T? data;
  int? code;
  String? msg;

  BaseCommonResp({this.data, this.code, this.msg});

  factory BaseCommonResp.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    return _$BaseCommonRespFromJson<T>(json, fromJsonT);
  }

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) {
    return _$BaseCommonRespToJson<T>(this, toJsonT);
  }
}
