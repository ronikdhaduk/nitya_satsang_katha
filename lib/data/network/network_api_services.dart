import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:async';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../exceptions/app_exceptions.dart';
import 'base_api_services.dart';

class NetworkApiServices implements BaseApiServices {
  final localStorage = GetStorage();

  /// Get Authorization header with null check
  Map<String, String> _buildHeaders({bool isJson = false}) {
    final token = localStorage.read("accessToken");

    if (token == null || token.isEmpty) {
      throw UnauthorisedException('Access token is missing');
    }

    return {
      "Authorization": "Bearer $token",
      "Accept": "application/json",
      if (isJson) "Content-Type": "application/json",
    };
  }

  @override
  Future<dynamic> getApi({required String url, bool? isHeaders = true}) async {
    try {
      final header = isHeaders == true ? _buildHeaders() : null;
      log("===== 📤 API REQUEST =====");
      log("URL: $url");
      log("Method: GET");
      if (header != null) log("Headers: $header");
      log("==========================");
      final response = await http.get(Uri.parse(url), headers: header);
      return returnResponse(response);
    } on SocketException {
      log("No Internet");
      throw NoInternetException('');
    } on TimeoutException {
      log("Request Timeout");
      throw FetchDataException('Time out try again');
    } catch (e) {
      log("GET Exception: $e");
      rethrow;
    }
  }

  @override
  Future postApi({required String url, dynamic data, bool? isHeaders = true}) async {
    try {
      final header = isHeaders == true ? _buildHeaders(isJson: data is Map) : null;

      final body = data is Map ? jsonEncode(data) : data;
      log("===== 📤 API REQUEST =====");
      log("URL: $url");
      log("Method: GET");
      if (header != null) log("Headers: $header");
      if (body != null) log("body: $body");
      log("==========================");
      final response = await http.post(Uri.parse(url), headers: header, body: body);

      return returnResponse(response);
    } on SocketException {
      log("No Internet");
      throw NoInternetException('');
    } on TimeoutException {
      log("Request Timeout");
      throw FetchDataException('Time out try again');
    } catch (e) {
      log("POST Exception: $e");
      rethrow;
    }
  }

  @override
  Future postApiWithOutToken({required String url, dynamic data,}) async {
    try {
      log("POST Api ==> $url");
      final body = data is Map ? jsonEncode(data) : data;
      log("===== 📤 API REQUEST =====");
      log("URL: $url");
      log("Method: GET");
      if (body != null) log("body: $body");
      log("==========================");
      final response = await http.post(Uri.parse(url), headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      }, body: body);

      return returnResponse(response);
    } on SocketException {
      log("No Internet");
      throw NoInternetException('');
    } on TimeoutException {
      log("Request Timeout");
      throw FetchDataException('Time out try again');
    } catch (e) {
      log("POST Exception: $e");
      rethrow;
    }
  }

  @override
  Future<dynamic> deleteApi({required String url, bool? isHeaders = true}) async {
    try {
      log("DELETE Api ==> $url");
      final header = isHeaders == true ? _buildHeaders() : null;
      final response = await http.delete(Uri.parse(url), headers: header).timeout(const Duration(minutes: 2));
      return returnResponse(response);
    } on SocketException {
      log("No Internet");
      throw NoInternetException('');
    } on TimeoutException {
      log("Request Timeout");
      throw FetchDataException('Time out try again');
    } catch (e) {
      log("DELETE Exception: $e");
      rethrow;
    }
  }

  dynamic returnResponse(http.Response response) {
    log("Response Code: ${response.statusCode}");
    log("Response Body: ${response.body}");

    switch (response.statusCode) {
      case 200:
      case 201:
      case 204:
        return response.body.isNotEmpty ? jsonDecode(response.body) : null;
      case 302: // handle redirect
        final location = response.headers['location'];
        throw FetchDataException('Redirected to $location');
      case 400:
        return jsonDecode(response.body); // Validation errors
      case 401:
      case 403:
        throw UnauthorisedException('Unauthorized access');
      case 404:
        throw FetchDataException('Resource not found');
      case 500:
      case 502:
      case 503:
        throw FetchDataException('Server error: ${response.statusCode}, ${response.reasonPhrase}');
      default:
        throw FetchDataException('Unexpected error: ${response.statusCode}, ${response.reasonPhrase}');
    }
  }
}
