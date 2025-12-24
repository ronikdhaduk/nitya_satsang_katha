import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nitya_satsang_katha/data/response/api_response.dart';
import 'package:nitya_satsang_katha/models/favorite_models/is_favourite_list_model_class.dart';

import 'package:nitya_satsang_katha/repository/grantha_repository/grantha_repository.dart';
import 'package:nitya_satsang_katha/utils/utils.dart';
import 'package:nitya_satsang_katha/view_model/favorite_view_model/local_favorite_data.dart';

import '../../models/all_grantha/all_fetch_grantha_data_model.dart' as allFetch;
import '../grantha_view_model/local_grantha_service.dart';

class IsFavoriteListDetailsPageViewModel extends ChangeNotifier {
  final repo = GranthaRepository();
  final localFavoriteData = LocalFavoriteData();
  final LocalGranthaService _localService = LocalGranthaService();
  int _nextPage = 0;
  int _previousPage = 0;
  int _nextBtn = 0;
  int _currentSubIndexId = 0;
  int _previousSubIndexId = 0;
  int _nextSubIndexId = 0;
  String _title = "";
  String _previousTitle = "";
  String _nextTitle = "";
  List<IsFavouriteListModelClassData> _mainIndexData = [];
  List<SubIndex> _subIndexData = [];
  late BuildContext _context;

  IsFavoriteListDetailsPageViewModel(
      {List<IsFavouriteListModelClassData> mainIndexData = const [],
      List<SubIndex> subIndexData = const [],
      int previousIndex = 0,
      int nextIndex = 0,
      int nextBtn = 0,
      String title = "",
      String previousTitle = "",
      String nextTitle = "",
      int currentSubIndexId = 0,
      int previousSubIndexId = 0,
      int nextSubIndexId = 0,
      required BuildContext context}) {
    _mainIndexData = mainIndexData;
    _subIndexData = subIndexData;
    _previousPage = previousIndex;
    _nextPage = nextIndex;
    _currentSubIndexId = currentSubIndexId;
    _previousSubIndexId = previousSubIndexId;
    _nextSubIndexId = nextSubIndexId;
    _nextBtn = nextBtn;
    _title = title;
    _previousTitle = previousTitle;
    _nextTitle = nextTitle;
    _context = context;
  }

  int get previousPage => _previousPage;

  List<IsFavouriteListModelClassData> get mainIndexData => _mainIndexData;

  List<SubIndex> get subIndexData => _subIndexData;

  int get nextPage => _nextPage;

  String get title => _title;

  String get previousTitle => _previousTitle;

  String get nextTitle => _nextTitle;

  int get totalMainIndex => _mainIndexData.length - 1;

  int get currentSubIndexId => _currentSubIndexId;

  int get totalSubIndex => _subIndexData.length - 1;

  int get previousSubIndexId => _previousSubIndexId;

  int get nextSubIndexId => _nextSubIndexId;

  int get nextBtn => _nextBtn;

  void nextBtnInc() {
    if (nextBtn < totalSubIndex) {
      _nextBtn++;
      fetchSubIndexDescriptionApi(id: _mainIndexData[nextPage].subIndex![nextBtn].id.toString(), context: _context);
      notifyListeners();
    }
  }

  void nextBtnDec() {
    if (nextBtn > 0) {
      _nextBtn--;
      fetchSubIndexDescriptionApi(id: _mainIndexData[nextPage].subIndex![nextBtn].id.toString(), context: _context);
      notifyListeners();
    }
  }

  void goToNextPage() {
    if (_nextPage < totalMainIndex) {
      _previousPage++;
      _nextPage++;
      _nextBtn = 0;

      _title = _mainIndexData[_nextPage].name ?? "";
      _previousTitle = _mainIndexData[_previousPage].name ?? "";
      _nextTitle = _mainIndexData[_nextPage].name ?? "";

      // Update subIndexData
      _subIndexData = _mainIndexData[_nextPage].subIndex ?? [];

      //  Fetch description
      if (_subIndexData.isNotEmpty) {
        fetchSubIndexDescriptionApi(
          id: _subIndexData[_nextBtn].id.toString(),
          context: _context,
        );
      }

      notifyListeners();
    }
  }

  void goToPreviousPage() {
    if (_previousPage > 0) {
      _previousPage--;
      _nextPage--;
      _nextBtn = 0;

      _title = _mainIndexData[_nextPage].name ?? "";

      _subIndexData = _mainIndexData[_nextPage].subIndex ?? [];

      if (_subIndexData.isNotEmpty) {
        fetchSubIndexDescriptionApi(
          id: _subIndexData[_nextBtn].id.toString(),
          context: _context,
        );
      }

      notifyListeners();
    } else {
      // Already at first page
      _previousPage = -1;
      _nextPage = 0;
      _nextBtn = 0;

      _title = _mainIndexData[0].name ?? "";
      _subIndexData = _mainIndexData[0].subIndex ?? [];

      if (_subIndexData.isNotEmpty) {
        fetchSubIndexDescriptionApi(
          id: _subIndexData[_nextBtn].id.toString(),
          context: _context,
        );
      }

      notifyListeners();
    }
  }

  void currentPage() {
    fetchSubIndexDescriptionApi(id: "$currentSubIndexId", context: _context);
    safeNotifyListeners();
  }

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> isFavoriteApi({BuildContext? context}) async {
    try {
      _isLoading = true;
      safeNotifyListeners();
      final response = await repo.isFavoriteApi(mainIndexId: _mainIndexData[_nextPage].id.toString(), subIndexId: _mainIndexData[nextPage].subIndex![nextBtn].id.toString());
      if (response.status == true) {
        _isLoading = false;
        fetchSubIndexDescriptionApi(id: _mainIndexData[_nextPage].subIndex![_nextBtn].id.toString(), context: context);
      } else {
        _isLoading = false;
        if (context != null) {
          Utils.showToastErrorMessage(response.message.toString(), context);
        }
      }
    } catch (e) {
      _isLoading = false;
      log(" Error isFavoriteApi data loading: $e");
    }
    safeNotifyListeners();
  }

  // ApiResponse<Map<String, DataGranthaDescriptionModelClass>> subIndexDescriptionData = ApiResponse.loading();
  //
  // Future<void> fetchSubIndexDescriptionApi({String id = "", BuildContext? context}) async {
  //   try {
  //     subIndexDescriptionData = ApiResponse.loading();
  //     safeNotifyListeners();
  //
  //     final response = await repo.fetchSubIndexDescriptionApi1(id: id);
  //
  //     if (response.status == true) {
  //       final model = response.dataGranthaDescriptionModelClass;
  //
  //       // Load previous cache
  //       final localMap = localFavoriteData.loadFavoriteSubIndexDescriptionData();
  //
  //       // Update cache for this ID
  //       localMap[id] = model!;
  //
  //       // Save updated cache
  //       localFavoriteData.saveFavoriteSubIndexDescriptionData(localMap);
  //
  //       // Return Only Requested ID Data To UI
  //       subIndexDescriptionData = ApiResponse.completed({id: model});
  //
  //       log("Data loaded fetchSubIndexDescriptionApi for ID: $id");
  //     } else {
  //       final localMap = localFavoriteData.loadFavoriteSubIndexDescriptionData();
  //
  //       if (localMap.containsKey(id)) {
  //         // Return only that ID
  //         subIndexDescriptionData = ApiResponse.completed({id: localMap[id]!});
  //       } else {
  //         subIndexDescriptionData = ApiResponse.error(response.message.toString());
  //       }
  //     }
  //   } catch (e) {
  //     final localMap = localFavoriteData.loadFavoriteSubIndexDescriptionData();
  //
  //     if (localMap.containsKey(id)) {
  //       // Return only that ID
  //       subIndexDescriptionData = ApiResponse.completed({id: localMap[id]!});
  //     } else {
  //       if(e.toString() == "No Internet Connection"){
  //         subIndexDescriptionData = ApiResponse.error("No SubIndexDescription found for the given ID.");
  //       }else{
  //         subIndexDescriptionData = ApiResponse.error(e.toString());
  //       }
  //     }
  //     log("Error fetchSubIndexDescriptionApi data loading: $e");
  //   }
  //   safeNotifyListeners();
  // }

  ApiResponse<Map<String, allFetch.SubIndex>> subIndexDescriptionData = ApiResponse.loading();


  Future<void> fetchSubIndexDescriptionApi({String id = "", BuildContext? context}) async {
    try {
      subIndexDescriptionData = ApiResponse.loading();
      safeNotifyListeners();

      final response = await repo.fetchSubIndexDescriptionApi(id: id);
      if (response != null) {


        // Load previous cache
        // final localMap = localGranthaData.loadSubIndexDescriptionData();

        // Update cache for this ID
        // localMap[id] = model!;

        // Save updated cache
        // localGranthaData.saveSubIndexDescriptionData(localMap);

        // Return Only Requested ID Data To UI
        // subIndexDescriptionData = ApiResponse.completed({id: model!});

        subIndexDescriptionData = ApiResponse.completed({id: response});
      } else {
        subIndexDescriptionData = ApiResponse.error("Data Not Found!");
        // API failed → Offline fallback
        // final localMap = localGranthaData.loadSubIndexDescriptionData();
        //
        // if (localMap.containsKey(id)) {
        //   // Return only that ID
        //   subIndexDescriptionData = ApiResponse.completed({id: localMap[id]!});
        // } else {
        //   subIndexDescriptionData = ApiResponse.error(response.message.toString());
        // }
      }
    } catch (e) {
      // Offline fallback
      // final localMap = localGranthaData.loadSubIndexDescriptionData();
      final localMap = _localService.getDescriptionBySubIndexId(subIndexId: int.parse(id));
      if(localMap.isNotEmpty){
        subIndexDescriptionData = ApiResponse.completed({id: allFetch.SubIndex(descriptions: localMap)});
      }else{
        subIndexDescriptionData = ApiResponse.error("Data Not Found!");
      }


      log("Exception fetchSubIndexDescriptionApi: $e");
    }

    safeNotifyListeners();
  }

  bool _disposed = false;

  void safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
