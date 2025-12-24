
import 'dart:developer';

import 'package:animated_search/animated_search.dart';
import 'package:nitya_satsang_katha/data/response/api_response.dart';
import 'package:nitya_satsang_katha/models/favorite_models/is_favourite_list_model_class.dart';
import 'package:nitya_satsang_katha/utils/utils.dart';
import 'package:nitya_satsang_katha/view_model/favorite_view_model/local_favorite_data.dart';

import '../../repository/grantha_repository/grantha_repository.dart';

class IsFavoriteListViewModel extends ChangeNotifier{
  final repo = GranthaRepository();
  final localFavoriteData = LocalFavoriteData();

  bool _isLoading = false;
  bool get isLoading  => _isLoading ;


  ApiResponse<List<IsFavouriteListModelClassData>> isFavoriteMainIndex = ApiResponse.loading();
  Future<void> isFavoriteListMainIndexApi(BuildContext context) async {
    try {
      isFavoriteMainIndex = ApiResponse.loading();
      safeNotifyListeners();

      final response = await repo.isFavoriteListApi();

      if (response.status == true) {
        final List<IsFavouriteListModelClassData> items = response.dataIsFavouriteListModelClass ?? [];
        isFavoriteMainIndex = ApiResponse.completed(items);
        localFavoriteData.saveFavoriteMainIndexDataToLocal(items);

        log("Data loaded isFavoriteListMainIndexApi: ${items.length} items");
      } else {
        final localDataList = localFavoriteData.loadFavoriteMainIndexDataToLocal();
        if (localDataList.isNotEmpty) {
          isFavoriteMainIndex = ApiResponse.completed(localDataList);
        } else {
          isFavoriteMainIndex = ApiResponse.error(response.message.toString());
        }
      }
    }catch(e){
      final localDataList = localFavoriteData.loadFavoriteMainIndexDataToLocal();
      if (localDataList.isNotEmpty) {
        isFavoriteMainIndex = ApiResponse.completed(localDataList);
      } else {
        isFavoriteMainIndex = ApiResponse.error("Data Not Found!");
      }
      log(" Error isFavoriteListMainIndex data loading: $e");
    }
    safeNotifyListeners();
  }

  Future<void> isFavoriteApi({String mainIndexId = "", String subIndexId = "", BuildContext? context})async{
    try{
      _isLoading = true;
      safeNotifyListeners();
      final response = await repo.isFavoriteApi(mainIndexId: mainIndexId, subIndexId: subIndexId);
      if(response.status == true){
        _isLoading = false;
        isFavoriteListMainIndexApi(context!);
      }else{
        _isLoading = false;
        if (context != null) {
          Utils.showToastErrorMessage(response.message.toString(), context);
        }
      }

    }catch(e){
      _isLoading = false;
      log(" Error isFavoriteApi data loading: $e");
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