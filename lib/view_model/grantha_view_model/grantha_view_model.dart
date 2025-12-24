import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:nitya_satsang_katha/data/response/api_response.dart';
import 'package:nitya_satsang_katha/models/all_grantha/all_fetch_grantha_data_model.dart' as allFetch;
import 'package:nitya_satsang_katha/models/grantha_models/hide_data_list_model.dart';
import 'package:nitya_satsang_katha/utils/local_data.dart';

import '../../repository/grantha_repository/grantha_repository.dart';
import '../../utils/utils.dart';
import 'local_grantha_data.dart';
import 'local_grantha_service.dart';

class GranthaViewModel extends ChangeNotifier {
  final repo = GranthaRepository();
  final localGranthaData = LocalGranthaData();
  final LocalGranthaService _localService = LocalGranthaService();

  ApiResponse<List<allFetch.MainIndex>> mainIndexData = ApiResponse.loading();
  ApiResponse<List<allFetch.GranthData>> allFetchGranthaData = ApiResponse.loading();
  ApiResponse<List<DataHideList>> hideData = ApiResponse.loading();
  // ApiResponse<List<DataGranthaModelClass>> granthaData = ApiResponse.loading();
  ApiResponse<List<allFetch.GranthData>> granthaData = ApiResponse.loading();
  // ApiResponse<List<DataFetchGranthaDataModelClass>> fetchGranthaData = ApiResponse.loading();
  ApiResponse<List<allFetch.GranthData>> fetchGranthaData = ApiResponse.loading();

  TextEditingController searchController = TextEditingController();

  bool _isShowSearchGranthaMainIndex = false;
  bool get isShowSearchGranthaMainIndex => _isShowSearchGranthaMainIndex;

  bool _isShowSearchGranthaHome = false;
  bool get isShowSearchGranthaHome => _isShowSearchGranthaHome;

  bool _isSearchStartedHome = false;
  bool get isSearchStartedHome => _isSearchStartedHome;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _showHiddenSwitch = false;
  bool get showHiddenSwitch =>  _showHiddenSwitch;

  void isShowHiddenSwitch(bool value) {
    _showHiddenSwitch = value;
    notifyListeners();
  }

  void isShowSearchGranthaMainIndexPageFun() {
    _isShowSearchGranthaMainIndex = !_isShowSearchGranthaMainIndex;
    notifyListeners();
  }

  void isShowSearchGranthaFunHomePage() {
    _isShowSearchGranthaHome = !_isShowSearchGranthaHome;
    if (_isShowSearchGranthaHome) {
      _isSearchStartedHome = false;
    }
    notifyListeners();
  }

  void isShowSearchGranthaHomePage() {
    _isShowSearchGranthaHome = true;
    if (_isShowSearchGranthaHome) {
      _isSearchStartedHome = false;
    }
    notifyListeners();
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

  String get dateTimeString => _dateTimeString;
  String _dateTimeString = '';

  String get dateTimeFetchMainIndex => _dateTimeFetchMainIndex;
  String _dateTimeFetchMainIndex = '';


  Future<void> allFetchGranthaDataApi() async {
    try {
      allFetchGranthaData = ApiResponse.loading();
      _dateTimeString = Utils.getCurrentDateTime();
      safeNotifyListeners();

      log("Fetching data from API...");
      log("last_time==> ${localData.read("last_time")}");
      final response = await repo.allFetchGranthaDataApi(lastTimeAllFetchGranthaData:
      localData.read("last_time") != null && localData.read("last_time").toString().isNotEmpty ? localData.read("last_time") : ""
      );

      if (response.status == true) {
        allFetchGranthaData = ApiResponse.loading();
        safeNotifyListeners();
        localData.write("last_time", "$dateTimeString");
        log("last_time==> ${localData.read("last_time")}");
        final dataList = response.data ?? [];
        log("API Success. Items: ${dataList.length}");

        // Save to local storage
         await _localService.syncGranth(apiData: response);
        final offlineData = await _localService.getAllGranthData();
        if (offlineData?.data != null) {
          allFetchGranthaData = ApiResponse.completed(offlineData!.data!);
        } else {
          allFetchGranthaData = ApiResponse.error("Local data not found");
        }
      } else {
        log("API returned status false: ${response.message}");
        allFetchGranthaData = ApiResponse.error(response.message);
      }
    } catch (e) {
      log("API Error: $e");

      // Load offline data
      if (_localService.hasData()) {
        final offlineData = _localService.getAllGranths();
        log("Using offline data. Items: ${offlineData.length}");
        allFetchGranthaData = ApiResponse.completed(offlineData);
      } else {
        log("No offline data available");
        allFetchGranthaData = ApiResponse.error("No internet connection");
      }
    }
    notifyListeners();
  }

  Future<void> granthaApi({required BuildContext context, required String search}) async {
    try {
      granthaData = ApiResponse.loading();
      safeNotifyListeners();

      final response = await repo.granthApi(search: search);

      if (response.isNotEmpty) {
        // API success → Save data
        granthaData = ApiResponse.completed(response);
        // Save to local
        // localGranthaData.saveGranthaDataToLocal(dataList);
      } else {
        // final localDataList = localGranthaData.loadGranthaDataToLocal();
        // if (localDataList.isNotEmpty) {
        //   granthaData = ApiResponse.completed(localDataList);
        // } else {
        //   granthaData = ApiResponse.error(response.message.toString());
        // }
      }
    } catch (e) {
      // final localDataList = localGranthaData.loadGranthaDataToLocal();
      final getAllGranthData = _localService.getAllGranthData();
      final localDataList = getAllGranthData?.data ?? [];
      if (localDataList.isNotEmpty) {
        granthaData = ApiResponse.completed(localDataList);
      } else {
        granthaData = ApiResponse.error(e.toString());
      }
      log(" Error grantha api data loading: $e");
    }
    safeNotifyListeners();
  }

  Future<void> fetchGranthaDataApi({required Map<String, dynamic> data}) async {
    try {
      _isSearchStartedHome = true;
      fetchGranthaData = ApiResponse.loading();
      safeNotifyListeners();
      final localDataList = _localService.loadSearchGranthaData(search: data['search']);
      if (localDataList.isNotEmpty) {
        fetchGranthaData = ApiResponse.completed(localDataList);
      } else {
        fetchGranthaData = ApiResponse.error("Data not found!");
      }
      // final response = await repo.fetchGranthDataApi(data: data);
      // if (response.status == true) {
      //   // API success → Save data
      //   final dataList = response.data ?? [];
      //   fetchGranthaData = ApiResponse.completed(dataList);
      //   // Save to local
      //   localGranthaData.saveFetchGranthaDataToLocal(dataList);
      // } else {
      //   final localDataList = localGranthaData.loadFetchGranthaDataToLocal();
      //   if (localDataList.isNotEmpty) {
      //     fetchGranthaData = ApiResponse.completed(localDataList);
      //   } else {
      //     fetchGranthaData = ApiResponse.error(response.message);
      //   }
      // }
    } catch (e) {
      // final localDataList = localGranthaData.loadFetchGranthaDataToLocal(search: data['search']);
    final localDataList = _localService.loadSearchGranthaData(search: data['search']);
      if (localDataList.isNotEmpty) {
        fetchGranthaData = ApiResponse.completed(localDataList);
      } else {
        fetchGranthaData = ApiResponse.error("Data not found!");
      }
      log(" Error grantha api data loading: $e");
    }
    safeNotifyListeners();
  }

  Future<void> mainIndexApi({required String id, required String search}) async {
    try {
      mainIndexData = ApiResponse.loading();
      _dateTimeFetchMainIndex = Utils.getCurrentDateTime();
      safeNotifyListeners();

      final response = await repo.fetchMainIndex(search: search, id: id, lastTime: localData.read("last_time_fetchMainIndex") != null && localData.read("last_time_fetchMainIndex").toString().isNotEmpty ? localData.read("last_time_fetchMainIndex") : localData.read("last_time"));

      if (response.isNotEmpty) {
        localData.write("last_time_fetchMainIndex", "$dateTimeFetchMainIndex");
        // API success → Save data
        await _localService.syncMainIndexByGranthId(granthId: int.parse(id), apiList: response, );

        // final offlineData = await getMainIndexByGranthId(int.parse(id));
        final offlineData = await _localService.getMainIndexByGranthId(granthId: int.parse(id));
        if(offlineData.isNotEmpty){
          mainIndexData = ApiResponse.completed(offlineData);
        }else{
          mainIndexData = ApiResponse.error("Data Not Found!");
        }

        // id wise save to local
        // localGranthaData.saveMainIndexDataToLocal(id, dataList);
      }else{
        final offlineData = await _localService.getMainIndexByGranthId(granthId: int.parse(id));
        if(offlineData.isNotEmpty){
          mainIndexData = ApiResponse.completed(offlineData);
        }else{
          mainIndexData = ApiResponse.error("Data Not Found!");
        }
      }
    } catch (e) {
      //  ERROR → LOAD LOCAL most
      // final offlineData = localGranthaData.loadMainIndexById(id);
      final offlineData = await _localService.getMainIndexByGranthId(granthId: int.parse(id));
      if (offlineData.isNotEmpty) {
        mainIndexData = ApiResponse.completed(offlineData);
      } else {
        mainIndexData = ApiResponse.error(e.toString());
      }
      log(" Error mainIndex data loading: $e");
    }
    safeNotifyListeners();
  }
  // Future<void> mainIndexApi({
  //   required BuildContext context,
  //   required String id,
  //   required String search,
  // }) async {
  //   try {
  //     mainIndexData = ApiResponse.loading();
  //     safeNotifyListeners();
  //
  //     final response = await repo.fetchMainIndex(search: search, id: id);
  //
  //     if (response.status == true) {
  //       final originalList = response.dataMainIndexModelClass ?? [];
  //
  //       log('Original data count: ${originalList.length}');
  //
  //       final activeMainList = originalList
  //           .where((item) => item.isdelete == 0)
  //           .toList();
  //
  //       final deletedMainList = originalList
  //           .where((item) => item.isdelete == 1)
  //           .toList();
  //
  //       log('Active main index: ${activeMainList.length}');
  //       log('Deleted main index: ${deletedMainList.length}');
  //
  //       // Delete main index items from local storage
  //       for (var delItem in deletedMainList) {
  //         if (delItem.id != null) {
  //           localGranthaData.deleteMainIndexById(delItem.id.toString());
  //         }
  //       }
  //
  //       // Process each main index item's sub_index
  //       final processedList = <MainIndexModelClassData>[];
  //
  //       for (var mainItem in activeMainList) {
  //         if (mainItem.subIndex != null && mainItem.subIndex!.isNotEmpty) {
  //
  //           // Separate active and deleted sub_index items
  //           final activeSubIndex = mainItem.subIndex!
  //               .where((subItem) => subItem.isdelete == 0)
  //               .toList();
  //
  //           final deletedSubIndex = mainItem.subIndex!
  //               .where((subItem) => subItem.isdelete == 1)
  //               .toList();
  //
  //           log('Main Index ${mainItem.id}: Active sub=${activeSubIndex.length}, Deleted sub=${deletedSubIndex.length}');
  //
  //           // Delete sub_index items from local storage
  //           for (var delSubItem in deletedSubIndex) {
  //             if (mainItem.id != null && delSubItem.id != null) {
  //               localGranthaData.deleteSubIndexById(
  //                   id, // grantha ID
  //                   mainItem.id.toString(), // main index ID
  //                   delSubItem.id.toString() // sub index ID
  //               );
  //             }
  //           }
  //
  //           // Only add if has active sub_index
  //           if (activeSubIndex.isNotEmpty) {
  //             // Create new instance with filtered sub_index
  //             final newItem = MainIndexModelClassData(
  //               id: mainItem.id,
  //               granthId: mainItem.granthId,
  //               name: mainItem.name,
  //               isUserSpecific: mainItem.isUserSpecific,
  //               status: mainItem.status,
  //               isdelete: mainItem.isdelete,
  //               createdBy: mainItem.createdBy,
  //               createdAt: mainItem.createdAt,
  //               updatedAt: mainItem.updatedAt,
  //               subIndex: activeSubIndex, // Only active sub_index
  //             );
  //
  //             processedList.add(newItem);
  //             log('Added Main Index ${newItem.id}: "${newItem.name}" with ${activeSubIndex.length} sub_index');
  //           } else {
  //             log('Skipped Main Index ${mainItem.id} - no active sub_index');
  //           }
  //
  //         } else {
  //           log('Skipped Main Index ${mainItem.id}: No sub_index data');
  //         }
  //       }
  //
  //       log('Processed list count: ${processedList.length}');
  //
  //       log('\n========== FINAL PROCESSED LIST ==========');
  //       for (var i = 0; i < processedList.length; i++) {
  //         final item = processedList[i];
  //         log('[$i] ID: ${item.id}, Name: "${item.name}", SubCount: ${item.subIndex?.length ?? 0}');
  //       }
  //       log('=========================================\n');
  //
  //       //  Save only active data to local storage
  //       if (processedList.isNotEmpty) {
  //         localGranthaData.saveMainIndexDataToLocal(id, processedList);
  //         mainIndexData = ApiResponse.completed(processedList);
  //         log('Successfully processed: ${processedList.length} main index items');
  //       } else {
  //         localGranthaData.saveMainIndexDataToLocal(id, []);
  //         mainIndexData = ApiResponse.completed([]);
  //         log('No active main index items with valid sub_index');
  //       }
  //
  //     } else {
  //       log(' API returned status false: ${response.message}');
  //
  //       // API FAIL — load offline data
  //       final offlineData = localGranthaData.loadMainIndexById(id);
  //       if (offlineData.isNotEmpty) {
  //         // Filter offline data
  //         final filteredOfflineData = <MainIndexModelClassData>[];
  //
  //         for (var item in offlineData) {
  //           if (item.isdelete == 0 &&
  //               item.subIndex != null &&
  //               item.subIndex!.isNotEmpty) {
  //
  //             final activeSubIndex = item.subIndex!
  //                 .where((sub) => sub.isdelete == 0)
  //                 .toList();
  //
  //             if (activeSubIndex.isNotEmpty) {
  //               filteredOfflineData.add(
  //                   MainIndexModelClassData(
  //                     id: item.id,
  //                     granthId: item.granthId,
  //                     name: item.name,
  //                     isUserSpecific: item.isUserSpecific,
  //                     status: item.status,
  //                     isdelete: item.isdelete,
  //                     createdBy: item.createdBy,
  //                     createdAt: item.createdAt,
  //                     updatedAt: item.updatedAt,
  //                     subIndex: activeSubIndex,
  //                   )
  //               );
  //             }
  //           }
  //         }
  //
  //         mainIndexData = ApiResponse.completed(filteredOfflineData);
  //         log('Loaded ${filteredOfflineData.length} items from local storage');
  //       } else {
  //         mainIndexData = ApiResponse.error(response.message);
  //         log('No offline data available');
  //       }
  //     }
  //   } catch (e, stackTrace) {
  //     log("Error mainIndex data loading: $e");
  //     log("Stack trace: $stackTrace");
  //
  //     // Error — try to load from local storage
  //     final offlineData = localGranthaData.loadMainIndexById(id);
  //
  //     if (offlineData.isNotEmpty) {
  //       // Filter offline data
  //       final filteredOfflineData = <MainIndexModelClassData>[];
  //
  //       for (var item in offlineData) {
  //         if (item.isdelete == 0 &&
  //             item.subIndex != null &&
  //             item.subIndex!.isNotEmpty) {
  //
  //           final activeSubIndex = item.subIndex!
  //               .where((sub) => sub.isdelete == 0)
  //               .toList();
  //
  //           if (activeSubIndex.isNotEmpty) {
  //             filteredOfflineData.add(
  //                 MainIndexModelClassData(
  //                   id: item.id,
  //                   granthId: item.granthId,
  //                   name: item.name,
  //                   isUserSpecific: item.isUserSpecific,
  //                   status: item.status,
  //                   isdelete: item.isdelete,
  //                   createdBy: item.createdBy,
  //                   createdAt: item.createdAt,
  //                   updatedAt: item.updatedAt,
  //                   subIndex: activeSubIndex,
  //                 )
  //             );
  //           }
  //         }
  //       }
  //
  //       mainIndexData = ApiResponse.completed(filteredOfflineData);
  //       log('Loaded ${filteredOfflineData.length} items from local storage (error fallback)');
  //     } else {
  //       mainIndexData = ApiResponse.error(e.toString());
  //       log('No offline data available on error');
  //     }
  //   }
  //
  //   safeNotifyListeners();
  // }


  Future<void> isFavoriteApi({String granthaId = "", bool isQuery = false, bool isHomeSearchFavorite = false, String mainIndexId = "", String subIndexId = "", BuildContext? context}) async {
    try {
      final response = await repo.isFavoriteApi(mainIndexId: mainIndexId, subIndexId: subIndexId);
      if (response.status == true) {
        if(isQuery){
          await fetchGranthaDataApi(data: {"search": searchController.text});
        }else{
          await mainIndexApi(id: granthaId, search: "");
        }
        await hideDataApi(mainIndexID: int.parse(mainIndexId));

      } else {
        if (context != null) {
          Utils.showToastErrorMessage(response.message.toString(), context);
        }
      }
    } catch (e) {
      log(" Error isFavoriteApi data loading: $e");
    }
    safeNotifyListeners();
  }

  Future<dynamic> toggleVisibilityApi({required int subIndexID, bool isFetchGranthaData = false, required int mainIndexID, required String granthaId})async{
    try {
      final response = await repo.toggleVisibilityApi(subIndexID: subIndexID);
      if (response['status'] == true) {
        if(isFetchGranthaData == true){
          await fetchGranthaDataApi(data: {"search" : searchController.text});
        }else{
          await mainIndexApi(id: granthaId, search: "");  
        }
        
        await hideDataApi(mainIndexID: mainIndexID);
      } else {
        log("Toggle Visibility Api Error: " + response['message'].toString());
      }
    }catch(e){
      log(" Error toggleVisibilityApi data loading: $e");
    }
    safeNotifyListeners();
  }

  Future<dynamic> hideDataApi({required int mainIndexID})async{
    try {
      hideData = ApiResponse.loading();
      safeNotifyListeners();

      final response = await repo.hideDataApi(mainIndexID: mainIndexID);
      if (response.status == true) {
        hideData = ApiResponse.completed(response.dataDataHideList ?? []);
        localGranthaData.saveUnHideDataToLocal(mainIndexID.toString(), response.dataDataHideList ?? []);
      } else {
        final offlineData = localGranthaData.loadInHideById(mainIndexId: mainIndexID.toString());
        if (offlineData.isNotEmpty) {
          hideData = ApiResponse.completed(offlineData);
        } else {
          hideData = ApiResponse.error(response.message);
        }
      }
    }catch(e){
      log(" Error hideDataApi data loading: $e");
      final offlineData = localGranthaData.loadInHideById(mainIndexId: mainIndexID.toString());
      if (offlineData.isNotEmpty) {
        hideData = ApiResponse.completed(offlineData);
      } else {
        hideData = ApiResponse.error("");
      }
    }
    safeNotifyListeners();
  }

}
