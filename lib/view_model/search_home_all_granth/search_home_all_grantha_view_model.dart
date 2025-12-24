import 'dart:developer';

import 'package:animated_search/animated_search.dart';

import '../../data/response/api_response.dart';
import '../../models/all_grantha/all_fetch_grantha_data_model.dart' as allFetch;
import '../../repository/grantha_repository/grantha_repository.dart';
import '../../utils/utils.dart';
import '../grantha_view_model/local_grantha_service.dart';
import 'local_data_search_home_all_grantha.dart';

class SearchHomeAllGranthaViewModel extends ChangeNotifier {
  final repo = GranthaRepository();
  final localDataSearchHomeAllGrantha = LocalDataSearchHomeAllGrantha();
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
  List<allFetch.MainIndex> _mainIndexData = [];
  List<allFetch.SubIndex> _subIndexData = [];
  late BuildContext _context;

  SearchHomeAllGranthaViewModel(
      {required List<allFetch.MainIndex> mainIndexData,
      required List<allFetch.SubIndex> subIndexData,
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
    if (nextIndex < _mainIndexData.length) {
      _mainIndexData[nextIndex].subIndexData = subIndexData;
    }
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

  List<allFetch.MainIndex> get mainIndexData => _mainIndexData;

  List<allFetch.SubIndex> get subIndexData => _subIndexData;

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
      fetchSubIndexDescriptionApi(id: _mainIndexData[nextPage].subIndexData![nextBtn].id.toString(), context: _context);
      notifyListeners();
    }
  }

  void nextBtnDec() {
    if (nextBtn > 0) {
      _nextBtn--;
      fetchSubIndexDescriptionApi(id: _mainIndexData[nextPage].subIndexData![nextBtn].id.toString(), context: _context);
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
      _subIndexData = _mainIndexData[_nextPage].subIndexData ?? [];

      //  Fetch description
      if (_subIndexData.isNotEmpty) {
        fetchSubIndexDescriptionApi(
          id: _subIndexData[_nextBtn].id.toString(),
          context: _context,
        );
      }else{
        fetchSubIndexDescriptionApi(
          id: "0",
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

      _subIndexData = _mainIndexData[_nextPage].subIndexData ?? [];

      if (_subIndexData.isNotEmpty) {
        fetchSubIndexDescriptionApi(
          id: _subIndexData[_nextBtn].id.toString(),
          context: _context,
        );
      }else{
        fetchSubIndexDescriptionApi(
          id: "0",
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
      _subIndexData = _mainIndexData[0].subIndexData ?? [];

      if (_subIndexData.isNotEmpty) {
        fetchSubIndexDescriptionApi(
          id: _subIndexData[_nextBtn].id.toString(),
          context: _context,
        );
      }else{
        fetchSubIndexDescriptionApi(
          id: "0",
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
      final response = await repo.isFavoriteApi(mainIndexId: _mainIndexData[_nextPage].id.toString(), subIndexId: _mainIndexData[nextPage].subIndexData![nextBtn].id.toString());
      if (response.status == true) {
        _isLoading = false;
        fetchSubIndexDescriptionApi(id: _mainIndexData[_nextPage].subIndexData![_nextBtn].id.toString(), context: context);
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
  //       // Load previous cache
  //       final localMap = localDataSearchHomeAllGrantha.loadSearchSubIndexDescriptionData();
  //
  //       // Update cache for this ID
  //       localMap[id] = model!;
  //
  //       // Save updated cache
  //       localDataSearchHomeAllGrantha.saveSearchSubIndexDescriptionData(localMap);
  //
  //       // Return Only Requested ID Data To UI
  //       subIndexDescriptionData = ApiResponse.completed({id: model});
  //
  //       log("Data loaded fetchSubIndexDescriptionApi for ID: $id");
  //     } else {
  //       // API failed → Offline fallback
  //       final localMap = localDataSearchHomeAllGrantha.loadSearchSubIndexDescriptionData();
  //
  //       if (localMap.containsKey(id)) {
  //         // Return only that ID
  //         subIndexDescriptionData = ApiResponse.completed({id: localMap[id]!});
  //       } else {
  //         subIndexDescriptionData = ApiResponse.error(response.message.toString());
  //       }
  //     }
  //   } catch (e) {
  //     // API failed → Offline fallback
  //     final localMap = localDataSearchHomeAllGrantha.loadSearchSubIndexDescriptionData();
  //
  //     if (localMap.containsKey(id)) {
  //       // Return only that ID
  //       subIndexDescriptionData = ApiResponse.completed({id: localMap[id]!});
  //     } else {
  //       subIndexDescriptionData = ApiResponse.error("Data Not Found!");
  //     }
  //     log("Error fetchSubIndexDescriptionApi data loading: $e");
  //   }
  //   safeNotifyListeners();
  // }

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
