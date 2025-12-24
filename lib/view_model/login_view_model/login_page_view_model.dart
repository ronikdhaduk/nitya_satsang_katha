import 'dart:async';
import 'dart:developer';

import 'package:animated_search/animated_search.dart';
import 'package:nitya_satsang_katha/data/network/network_api_services.dart';
import 'package:nitya_satsang_katha/utils/utils.dart';
import 'package:nitya_satsang_katha/view/home/home_page.dart';

import '../../repository/login_repository/login_repository.dart';

class LoginPageViewModel with ChangeNotifier {
  bool _isHidePassword = true;
  bool _isLoading = false;
  final repo = LoginRepository();

  bool get isHidePassword => _isHidePassword;

  bool get isLoading => _isLoading;

  void showHidePassword() {
    _isHidePassword = !_isHidePassword;
    notifyListeners();
  }

  String _deviceId = "";

  String get deviceId => _deviceId;


  FutureOr<void> fetchDeviceID() async {
    _deviceId = await Utils.getAndroidDeviceId() ?? "";
    print("Device ID: $deviceId");
  }

  Future<void> loginApi({required String email, required String password, required BuildContext context}) async {
    try {
      _isLoading = true;
      safeNotifyListeners();
      await fetchDeviceID();
      final response = await repo.loginApi(
          email: email,
          password: password,
          deviceID: deviceId
      );
      if (response.status == true) {
        NetworkApiServices().localStorage.write("accessToken", response.token);
        NetworkApiServices().localStorage.write("isLogin", "success");
        NetworkApiServices().localStorage.write("email", response.user?.email);
        NetworkApiServices().localStorage.write("userName", response.user?.name);
        _isLoading = false;
        if (!context.mounted) return;

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => HomePage()),
        );

        Utils.showToastSuccessMessage("Login Successfully", context);
      } else {
        _isLoading = false;
        Utils.showToastErrorMessage(response.message.toString(), context);
      }
    } catch (e) {
      _isLoading = false;
      Utils.showToastErrorMessage(e.toString(), context);
      safeNotifyListeners();
      log(" Error login api view Model loading: $e");
    }
    safeNotifyListeners();
  }

  Future<void> registerDeviceApi({required String email, required String personName, required BuildContext context}) async {
    try {
      _isLoading = true;
      safeNotifyListeners();
      await fetchDeviceID();
      final response = await repo.registerDeviceApi(email: email, personName: personName, deviceID: deviceId);
      if (response.status == true) {
        _isLoading = false;
        if (!context.mounted) return;
        Navigator.pop(context);

        Utils.showToastSuccessMessage(response.message.toString(), context);
      } else {
        _isLoading = false;
        Utils.showToastErrorMessage(response.message.toString(), context);
      }
    } catch (e) {
      _isLoading = false;
      Utils.showToastErrorMessage(e.toString(), context);
      safeNotifyListeners();
      log(" Error request for login api view Model loading: $e");
    }
    safeNotifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }
}
