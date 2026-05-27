import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:identifier_symptoms/basic/http/entities/base_common_resp.dart';
import 'package:identifier_symptoms/basic/http/http.dart';
import 'package:identifier_symptoms/basic/tools/log_util.dart';
import 'package:identifier_symptoms/data/entities/upload_image_info.dart';

class UserRepository {
  /// 默认请求地址, 实际需要外部传入
  static const String defaultBaseUrl = 'https://devapi-siipet.linkric.com';

  /// 默认请求token, 实际需要外部传入
  static const String defaultRequestToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJVc2VySWQiOiIwMkJBREM5REUwOEM0ODc2OUJGNTMwMzQwNTUwNzFGOCIsImV4cCI6MTc1ODMzMjkwOX0.ek8-5EiIwLkTGuENWZijLPp2IazSJtcwzK1VU0OEZNU';

  /// 默认请求头, 实际需要外部传入
  Map<String, dynamic> contentType = {
    // HttpHeaders.contentTypeHeader
    'Content_Type': 'application/json',
    'X-Device-Model': 'phone brand android-phone Pixel 8',
  };

  /// 设置请求头
  void setHttpHeaders(String headers) {
    if (contentType.isNotEmpty) {
      contentType.clear();
    }
    var map = json.decode(headers);
    contentType.addAll(map);
  }

  /// 获取SessionId，在每次问诊前
  Future<String> requestSessionId(String baseUrl, {String? apiKey}) async {
    if (baseUrl.isEmpty) {
      baseUrl = defaultBaseUrl;
    }
    if (null == apiKey || apiKey.isEmpty) {
      apiKey = defaultRequestToken;
    }
    contentType['X-Timestamp'] = DateTime.now().millisecondsSinceEpoch
        .toString();
    final option = Options(
      headers: {'Authorization': 'Bearer $apiKey', ...contentType},
    );
    var result = await Http.post(
      '$baseUrl/api/v1/ai/doctor/session',
      options: option,
    );
    debugPrint('result=$result');

    if (null == result) {
      debugPrint('result is null');
      return '';
    }
    var resCode = result['Code'];
    if (0 != resCode) {
      debugPrint('request fail');
      return '';
    }
    var baseResp = BaseCommonResp.fromJson(result, (json) => (json));
    debugPrint('baseResp=$baseResp');
    return baseResp.data['SessionId'];
  }

  /// AI 问诊，流式接收结果
  Future<Stream<String>?> getAiStreamResp(
    String baseUrl,
    String sessionId, {
    String prompt = '',
    List<UploadImageInfo>? uploadImageInfos,
    String apiKey = defaultRequestToken,
  }) async {
    /// 基础信息配置
    if (baseUrl.isEmpty) {
      baseUrl = defaultBaseUrl;
    }
    if (apiKey.isEmpty) {
      apiKey = defaultRequestToken;
    }

    /// 设置请求参数
    Map<String, dynamic> query = {'SessionId': sessionId};
    if (prompt.isNotEmpty) {
      query['Text'] = prompt;
    }
    if (uploadImageInfos != null && uploadImageInfos.isNotEmpty) {
      var imageInfo = json.encode(
        uploadImageInfos.map((e) => e.toJson()).toList(),
      );
      debugPrint('imageInfo=$imageInfo');
      //query['Image'] = imageInfo.toString();
      query['Image'] = uploadImageInfos;
    }

    /// 设置请求头
    contentType['X-Timestamp'] = DateTime.now().millisecondsSinceEpoch
        .toString();
    final option = Options(
      responseType: ResponseType.stream,
      receiveDataWhenStatusError: true, // 避免缓冲
      headers: {'Authorization': 'Bearer $apiKey', ...contentType},
    );

    final streamController = StreamController<String>();
    final dio = Dio();
    dio
        .post('$baseUrl/api/v1/ai/doctor', data: query, options: option)
        .then((response) {
          final responseStream = response.data as ResponseBody;

          responseStream.stream
              .cast<List<int>>()
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .listen(
                (chunk) {
                  //debugPrint('chunk=$chunk');
                  if (chunk.startsWith('data: ') && chunk != 'data: [DONE]') {
                    try {
                      final jsonData = jsonDecode(chunk.substring(6));
                      final text =
                          jsonData['choices'][0]['delta']['content'] ?? '';
                      streamController.add(text);
                    } catch (e) {
                      LogUtil.e('解析错误: $e');
                    }
                  } else {
                    var callBack = chunk.toString();
                    if (chunk.isNotEmpty) {
                      debugPrint('callBack=$callBack');
                      //streamController.add(chunk);
                    }
                  }
                },
                onDone: () => streamController.close(),
                onError: (e) => streamController.addError(e),
              );
        })
        .catchError((e) {
          streamController.addError(e);
        });
    return streamController.stream;
  }
}
