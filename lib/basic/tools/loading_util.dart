import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

enum LoadingStatus { show, dismiss }

class LoadingUtil {
  static void show({String status = 'loading'}) {
    //SmartDialog.showLoading(msg: status);
    SmartDialog.showLoading(
      msg: status,
      builder: (context) {
        return Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 10),
              Text(
                status,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        );
      },
    );
  }

  static void showProgress(double value, {String status = 'downloading...'}) {
    //EasyLoading.showProgress(value, status: status);
  }

  static void showSuccess(String status) {
    //EasyLoading.showSuccess(status);
  }

  static void showError(String status) {
    //EasyLoading.showError(status);
  }

  static void showInfo(String info) {
    //EasyLoading.showInfo(info);
  }

  static void showToast(
    String toast, {
    Alignment alignment = Alignment.center,
    Duration? duration,
  }) {
    SmartDialog.showToast(
      toast,
      displayTime: duration ?? const Duration(seconds: 2),
      alignment: alignment,
    );
  }

  static void dismiss() {
    //EasyLoading.dismiss();
    SmartDialog.dismiss();
  }
}
