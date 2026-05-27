/// 上传图片信息
class UploadImageInfo {
  UploadImageInfo({required this.url, this.width, this.height, this.size});

  String? url;
  int? width;
  int? height;
  int? size;

  UploadImageInfo.fromJson(Map<String, dynamic> json) {
    url = json['Url'];
    width = json['Width'];
    height = json['Height'];
    size = json['Size'];
  }

  UploadImageInfo copyWith({String? url, int? width, int? height, int? size}) {
    return UploadImageInfo(
      url: url ?? this.url,
      width: width ?? this.width,
      height: height ?? this.height,
      size: size ?? this.size,
    );
  }

  Map<String, dynamic> toJson() {
    return {'Url': url, 'Width': width, 'Height': height, 'Size': size};
  }
}

/// 上传图片结果
class UploadImageResult {
  UploadImageResult({
    this.uploadFilePath, // 上传的文件路径
    this.message, // 上传结果消息
    this.success, // 上传结果是否成功
    this.width, // 图片宽度
    this.height, // 图片高度
    this.size, // 图片大小
    this.srcPath, // 源图片路径
    this.compressedPath, // 压缩后的图片路径
  });

  String? uploadFilePath;
  String? message;
  bool? success;
  int? width;
  int? height;
  int? size;
  String? srcPath;
  String? compressedPath;

  UploadImageResult.fromJson(Map<String, dynamic> json) {
    uploadFilePath = json['uploadFilePath'];
    message = json['message'];
    success = json['success'];
    width = json['width'];
    height = json['height'];
    size = json['size'];
    srcPath = json['srcPath'];
    compressedPath = json['compressedPath'];
  }

  Map<String, dynamic> toJson() {
    return {
      'uploadFilePath': uploadFilePath,
      'message': message,
      'success': success,
      'width': width,
      'height': height,
      'size': size,
      'srcPath': srcPath,
      'compressedPath': compressedPath,
    };
  }
}
