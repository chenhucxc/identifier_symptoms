import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionUtil {
  static var permissionDeniedAndroid = PermissionStatus.permanentlyDenied;
  static var permissionDeniedIos = PermissionStatus.denied;

  static Future<bool> isGrantedPointedPermission(Permission permission) async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return (await permission.status.isGranted) ||
          (await permission.status.isLimited);
    } else {
      return permission.status.isGranted;
    }
  }

  static bool isPermissionDenied(PermissionStatus status) {
    if (Platform.isAndroid) {
      return permissionDeniedAndroid == status;
    } else if (Platform.isIOS) {
      return permissionDeniedIos == status;
    }
    return false;
  }

  static void alertAppSettingsDialog({
    required BuildContext context,
    String? content,
  }) {
    var alertContent = '因没有得到您的授权, 此功能无法正常启动, 请在设置中确认授权后重试';

    if (content != null && content.isNotEmpty) {
      alertContent = content;
    }

    SmartDialog.show(
      builder: (context) {
        return Container(
          width: 300,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Permission Denied',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 15),
              Text(alertContent, textAlign: TextAlign.center),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  TextButton(
                    child: Text('Cancel'),
                    onPressed: () => SmartDialog.dismiss(),
                  ),
                  TextButton(
                    child: Text('Goto Settings'),
                    onPressed: () {
                      SmartDialog.dismiss();
                      openAppSettings();
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<bool> requestPermissionStorage(
    BuildContext context, {
    bool isToSettings = false,
    String? content,
  }) async {
    var statusStorage = await Permission.storage.status;
    if (statusStorage.isDenied) {
      Map<Permission, PermissionStatus> status = await [
        Permission.storage,
      ].request();
      PermissionStatus? storageStatus = status[Permission.storage];
      if (storageStatus != null &&
          isPermissionDenied(storageStatus) &&
          isToSettings) {
        alertAppSettingsDialog(context: context, content: content);
      }
    }
    return statusStorage.isGranted;
  }

  static Future<bool> requestPermissionLocation(
    BuildContext context, {
    bool isToSettings = false,
    String? content,
  }) async {
    var statusLocation = await Permission.location.status;
    if (statusLocation.isDenied) {
      Map<Permission, PermissionStatus> status = await [
        Permission.location,
      ].request();
      PermissionStatus? locationStatus = status[Permission.location];
      if (locationStatus != null &&
          isPermissionDenied(locationStatus) &&
          isToSettings) {
        alertAppSettingsDialog(context: context, content: content);
      }
    }
    return statusLocation.isGranted;
  }

  static Future<bool> requestPermissionCamera(
    BuildContext context, {
    bool isToSettings = false,
  }) async {
    var statusCamera = await Permission.camera.status;
    if (statusCamera.isDenied) {
      Map<Permission, PermissionStatus> status = await [
        Permission.camera,
      ].request();
      PermissionStatus? cameraStatus = status[Permission.camera];

      /// 拒绝且不再提示，提示跳转到App设置页面弹窗
      if (cameraStatus != null &&
          isPermissionDenied(cameraStatus) &&
          isToSettings) {
        alertAppSettingsDialog(context: context);
      }
    }
    return statusCamera.isGranted;
  }

  static Future<bool> requestPermissionMicrophone(
    BuildContext context, {
    bool isToSettings = false,
  }) async {
    var statusMicrophone = await Permission.microphone.status;
    if (statusMicrophone.isDenied) {
      var status = await [Permission.microphone].request();
      PermissionStatus? microphoneStatus = status[Permission.microphone];

      /// 拒绝且不再提示，提示跳转到App设置页面弹窗
      if (microphoneStatus != null &&
          isPermissionDenied(microphoneStatus) &&
          isToSettings) {
        alertAppSettingsDialog(context: context);
      }
    }
    return statusMicrophone.isGranted;
  }

  static Future<void> requestPermissionCapture(
    BuildContext context, {
    bool isToSettings = false,
  }) async {
    var camera = await requestPermissionCamera(context);
    var microphone = await requestPermissionMicrophone(context);
    bool isAllGranted = camera && microphone;
    if (!isAllGranted) {
      alertAppSettingsDialog(context: context);
    }
  }

  static Future<bool> requestPermissionPhoto(
    BuildContext context, {
    bool isToSettings = false,
    Function(bool)? completion,
  }) async {
    var photos = await Permission.photos.status;
    if (photos.isDenied) {
      Map<Permission, PermissionStatus> status = await [
        Permission.photos,
      ].request();
      PermissionStatus? photosStatus = status[Permission.photos];
      if (photosStatus != null &&
          isPermissionDenied(photosStatus) &&
          isToSettings) {
        alertAppSettingsDialog(context: context);
      } else if (photosStatus != null && !isPermissionDenied(photosStatus)) {
        completion?.call(true);
      }
    }
    return photos.isGranted;
  }

  static Future<bool> isGrantedOfCapture() async {
    var camera = await isGrantedPointedPermission(Permission.camera);
    var mic = await isGrantedPointedPermission(Permission.microphone);
    return camera && mic;
  }

  static Future<bool> isGrantedOfLocation() async {
    var location = await isGrantedPointedPermission(Permission.location);
    return location;
  }

  static Future<bool> isCameraStatus() async {
    var camera = await isGrantedPointedPermission(Permission.camera);
    return camera;
  }

  static Future<bool> isPhotoStatus() async {
    var photo = await isGrantedPointedPermission(Permission.photos);
    return photo;
  }
}
