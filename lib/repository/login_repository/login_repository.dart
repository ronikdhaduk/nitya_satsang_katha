import '../../data/network/network_api_services.dart';
import '../../models/login_models/login_model_class.dart';
import '../../models/login_models/register_device_model.dart';
import '../../utils/app_url.dart';

class LoginRepository {
  final _api = NetworkApiServices();

  Future<LoginModelClass> loginApi({required String email, required String password, required String deviceID})async{
    var data = {
      "email" :email,
      "password" :password,
      "device_id" : deviceID
    };
    final response = await _api.postApiWithOutToken(url: AppUrl.loginApi, data: data,);
    return LoginModelClass.fromJson(response);
  }

  Future<RegisterDeviceModel> registerDeviceApi({String email = "", String personName = "", String deviceID = ""})async{
    var data = {
      "email" :email,
      "device_id" :deviceID,
      "user_name" :personName,
    };
    final response = await _api.postApiWithOutToken(url: AppUrl.registerDeviceApi, data: data,);
    return RegisterDeviceModel.fromJson(response);
  }

}