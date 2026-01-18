// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServerConfig _$ServerConfigFromJson(Map<String, dynamic> json) =>
    ServerConfig(
      id: json['id'] as String,
      remark: json['remark'] as String,
      protocol: json['protocol'] as String,
      address: json['address'] as String,
      port: json['port'] as int,
      uuid: json['uuid'] as String,
      security: json['security'] as String? ?? 'none',
      sni: json['sni'] as String?,
      fp: json['fp'] as String?,
      publicKey: json['publicKey'] as String?,
      shortId: json['shortId'] as String?,
      spiderX: json['spiderX'] as String?,
      path: json['path'] as String?,
      host: json['host'] as String?,
      flow: json['flow'] as String?,
      allowInsecure: json['allowInsecure'] as bool? ?? false,
      alpn: json['alpn'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastUsed: json['lastUsed'] == null
          ? null
          : DateTime.parse(json['lastUsed'] as String),
      lastDelay: json['lastDelay'] as int?,
    );

Map<String, dynamic> _$ServerConfigToJson(ServerConfig instance) =>
    <String, dynamic>{
      'id': instance.id,
      'remark': instance.remark,
      'protocol': instance.protocol,
      'address': instance.address,
      'port': instance.port,
      'uuid': instance.uuid,
      'security': instance.security,
      'sni': instance.sni,
      'fp': instance.fp,
      'publicKey': instance.publicKey,
      'shortId': instance.shortId,
      'spiderX': instance.spiderX,
      'path': instance.path,
      'host': instance.host,
      'flow': instance.flow,
      'allowInsecure': instance.allowInsecure,
      'alpn': instance.alpn,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastUsed': instance.lastUsed?.toIso8601String(),
      'lastDelay': instance.lastDelay,
    };
