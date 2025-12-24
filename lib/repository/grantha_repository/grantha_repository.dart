
import 'package:nitya_satsang_katha/models/all_grantha/all_fetch_grantha_data_model.dart' as allFetch;
import 'package:nitya_satsang_katha/models/favorite_models/is_favourite_list_model_class.dart';
import 'package:nitya_satsang_katha/models/favorite_models/is_favourite_model_class.dart';
// import 'package:nitya_satsang_katha/models/grantha_models/grantha_model_class.dart';
// import 'package:nitya_satsang_katha/models/grantha_models/grantha_main_index_model_class.dart';

import '../../data/network/network_api_services.dart';
import '../../models/grantha_models/fetch_grantha_data_model_class.dart';
import '../../models/grantha_models/grantha_description_model_class.dart';
import '../../models/grantha_models/hide_data_list_model.dart';
import '../../utils/app_url.dart';

class GranthaRepository {
  final _api = NetworkApiServices();


  // Future<GranthaModelClass> granthApi({String search = ""}) async {
  //   final response = await _api.getApi(url: "${AppUrl.granth}?search=$search", isHeaders: true);
  //   return GranthaModelClass.fromJson(response);
  // }
  Future<List<allFetch.GranthData>> granthApi({String search = ""}) async {
    final response = await _api.getApi(
      url: "${AppUrl.granth}?search=$search",
      isHeaders: true,
    );

    final List list = response["data"] ?? [];

    return list.map((e) => allFetch.GranthData.fromJson(e)).toList();
  }



  Future<FetchGranthaDataModelClass> fetchGranthDataApi({required Map<String, dynamic> data}) async {
    final response = await _api.postApi(url: AppUrl.fetchGranthData, data: data, isHeaders: true);
    return FetchGranthaDataModelClass.fromJson(response);
  }

  Future<allFetch.AllFetchGranthaData> allFetchGranthaDataApi({required String lastTimeAllFetchGranthaData}) async {
    final response = await _api.postApi(url: AppUrl.allFetchGranthData,data: {
      "last_time" : lastTimeAllFetchGranthaData
    }, isHeaders: true);
    return allFetch.AllFetchGranthaData.fromJson(response);
  }

  // Future<GranthaMainIndexModelClass> fetchMainIndex({String search = "", String id = ""}) async {
  //   final response = await _api.getApi(url: "${AppUrl.fetchMainIndexApi}?granth_id=$id&search=$search", isHeaders: true);
  //   return GranthaMainIndexModelClass.fromJson(response);
  // }

  Future<List<allFetch.MainIndex>> fetchMainIndex({String search = "", String id = "", String lastTime = ""}) async {
    final response = await _api.getApi(url: "${AppUrl.fetchMainIndexApi}?granth_id=$id&search=$search&last_time=$lastTime", isHeaders: true);
    final List list = response["data"] ?? [];
    return list.map((e) => allFetch.MainIndex.fromJson(e)).toList();
  }


  Future<GranthaDescriptionModelClass> fetchSubIndexDescriptionApi1({String id = ""}) async {
    final response = await _api.getApi(url: AppUrl.fetchSubIndexDescription1 + id, isHeaders: true);
    return GranthaDescriptionModelClass.fromJson(response);
  }

  Future<allFetch.SubIndex?> fetchSubIndexDescriptionApi({String id = ""}) async {
    final response = await _api.getApi(
      url: AppUrl.fetchSubIndexDescription + id,
      isHeaders: true,
    );

    final data = response["data"];
    if (data == null) return null;

    return allFetch.SubIndex.fromJson(data);
  }

  Future<IsFavouriteModelClass> isFavoriteApi({String mainIndexId = "", String subIndexId = ""})async{
    var data = {
      "main_index_id" : mainIndexId,
      "sub_index_id" : subIndexId
    };
    final response = await _api.postApi(url: AppUrl.isFavourite, data: data, isHeaders: true);
    return IsFavouriteModelClass.fromJson(response);
  }

  Future<IsFavouriteListModelClass> isFavoriteListApi()async{
    final response = await _api.getApi(url: AppUrl.isFavouriteList, isHeaders: true);
    return IsFavouriteListModelClass.fromJson(response);
  }

  Future<dynamic> toggleVisibilityApi({required int subIndexID})async{
    final response = await _api.postApi(url: AppUrl.toggleVisibility, data: {"sub_index_id" : "$subIndexID"}, isHeaders: true);
    return response;
  }

  Future<HideDataListModel> hideDataApi({required int mainIndexID})async{
    final response = await _api.postApi(url: AppUrl.hideDataApi, data: {"main_index_id" : "$mainIndexID"}, isHeaders: true);
    return HideDataListModel.fromJson(response);
  }




}