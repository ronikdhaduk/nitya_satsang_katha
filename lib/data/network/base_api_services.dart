abstract class BaseApiServices {
  Future<dynamic> getApi({required String url, bool? isHeaders});

  Future<dynamic> postApi({required String url, dynamic data, bool? isHeaders});

  Future<dynamic> postApiWithOutToken({required String url, dynamic data});

  Future<dynamic> deleteApi({required String url, bool? isHeaders});

}