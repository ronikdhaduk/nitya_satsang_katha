import 'dart:io';

import 'package:another_flushbar/flushbar.dart';
import 'package:another_flushbar/flushbar_route.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:nitya_satsang_katha/utils/app_color_const.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class Utils {

  static String getCurrentDateTime() {
    DateTime now = DateTime.now();

    String formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    return formattedDate;
  }

  static Future<String?> getAndroidDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

    return androidInfo.id;
  }

  static showCustomAlertDialog({required BuildContext context, required VoidCallback yesPressed,}){
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text("Confirmation"),
          content: Text("Would you like to go to last viewed page ?", style: TextStyle(fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("NO", style: TextStyle(fontSize: 16, color: AppColorConst.primaryColor)),
            ),
            TextButton(
              onPressed: yesPressed,
              child: Text("YES", style: TextStyle(fontSize: 16, color: AppColorConst.primaryColor)),
            ),
          ],
        );
      },
    );
  }


  void showFontSizeDialog({
    required BuildContext context,
    required double fontSize,
    required Function(double) onFontSizeChanged,
  }) {
    double tempFontSize = fontSize;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Font Size', style: TextStyle(fontSize: fontSize)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Sample Text',
                    style: TextStyle(fontSize: tempFontSize),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        child: Text('${tempFontSize.toInt()}',
                            style: TextStyle(fontSize: tempFontSize)),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Slider(
                          value: tempFontSize,
                          min: 16.0,
                          max: 30.0,
                          divisions: 20,
                          activeColor: AppColorConst.primaryColor,
                          label: tempFontSize.toInt().toString(),
                          onChanged: (value) {
                            setDialogState(() {
                              tempFontSize = value;
                            });
                            // Real-time update के लिए
                            onFontSizeChanged(value);
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          onFontSizeChanged(tempFontSize);
                          Navigator.pop(context);
                        },
                        child: Text('Apply'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showTextAlignDialog({
    required BuildContext context,
    required TextAlign textAlign,
    required Function(TextAlign) textAlignChanged,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Select Alignment'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text("Align Left"),
                    onTap: (){
                      textAlignChanged(TextAlign.left);
                    },
                  ),
                  ListTile(
                    title: Text("Align Center"),
                    onTap: (){
                      textAlignChanged(TextAlign.center);
                    },
                  ),
                  ListTile(
                    title: Text("Align Justify"),
                    onTap: (){
                      textAlignChanged(TextAlign.justify);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  static void showToastErrorMessage(String message, BuildContext context) {
    showFlushbar(
        context: context,
        flushbar: Flushbar(
          forwardAnimationCurve: Curves.decelerate,
          margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          padding: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
          flushbarPosition: FlushbarPosition.TOP,
          borderRadius: BorderRadius.circular(12),
          backgroundColor: AppColorConst.secondaryColor,
          reverseAnimationCurve: Curves.easeInOut,
          positionOffset: 20,
          icon: Icon(
            Icons.error,
            size: 28,
            color: AppColorConst.primaryColor,
          ),
          message: message,
          messageColor: AppColorConst.primaryColor,
        )..show(context));
  }

  static void showToastSuccessMessage(String message, BuildContext context) {
    showFlushbar(
        context: context,
        flushbar: Flushbar(
          forwardAnimationCurve: Curves.decelerate,
          margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          padding: EdgeInsets.all(15),
          duration: Duration(seconds: 3),
          flushbarPosition: FlushbarPosition.TOP,
          borderRadius: BorderRadius.circular(12),
          backgroundColor: AppColorConst.secondaryColor,
          reverseAnimationCurve: Curves.easeInOut,
          positionOffset: 20,
          icon: Icon(
            Icons.check_circle_outline,
            size: 28,
            color: Colors.white,
          ),
          message: message,
          messageColor: Colors.white,
        )..show(context));
  }

  static showSnackBarUtils(String message, BuildContext context) {
    return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.black,
        content: Text(
          message,
          style: TextStyle(color: Colors.white),
        )));
  }


  static Future<void> downloadWithHttp({
    required BuildContext context,
    required String url,
  }) async {
    try {
      // Extract file name automatically from URL
      final fileName = url.split('/').last;

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        Directory? dir;

        if (Platform.isAndroid) {
          dir = Directory("/storage/emulated/0/Download");
        } else {
          dir = await getApplicationDocumentsDirectory();
        }

        final filePath = "${dir.path}/$fileName";
        final file = File(filePath);

        await file.writeAsBytes(response.bodyBytes);

        print("File downloaded: $filePath");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved to $filePath'),
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download file: ${response.statusCode}'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print("Error: $e");
    }
  }


  static Future<void> sharePdf({required String pdfUrl}) async {
    await Share.share("PDF URL: $pdfUrl");
  }
}
