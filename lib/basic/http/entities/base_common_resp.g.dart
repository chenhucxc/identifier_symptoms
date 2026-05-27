// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_common_resp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseCommonResp<T> _$BaseCommonRespFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => BaseCommonResp<T>(
  data: _$nullableGenericFromJson(json['Data'], fromJsonT),
  code: json['Code'] as int?,
  msg: json['Msg'] as String?,
);

Map<String, dynamic> _$BaseCommonRespToJson<T>(
  BaseCommonResp<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'Data': _$nullableGenericToJson(instance.data, toJsonT),
  'Code': instance.code,
  'Msg': instance.msg,
};

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) => input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) => input == null ? null : toJson(input);
