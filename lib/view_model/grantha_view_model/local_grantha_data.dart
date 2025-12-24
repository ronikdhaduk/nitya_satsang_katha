import 'dart:convert';
import 'dart:developer';

import 'package:nitya_satsang_katha/models/grantha_models/hide_data_list_model.dart';

// import '../../models/grantha_models/fetch_grantha_data_model_class.dart' as fetch;
// import '../../models/grantha_models/grantha_model_class.dart';
// import '../../models/grantha_models/grantha_description_model_class.dart';

import '../../utils/local_data.dart';

class LocalGranthaData {
  // final storageKeyMainIndexData = 'mainIndexData';
  // final storageKeyGranthaData = 'granthData';
  // final storageKeyFetchGranthaData = 'fetchGranthData';
  // final storageKeySubIndexDescriptionData = 'subIndexDescriptionData';
  final storageKeyUnHideData = 'unhideDataData';

  void saveUnHideDataToLocal(String id, List<DataHideList> dataList) {
    try {
      final existing = loadUnHideData();
      existing[id] = dataList.map((e) => e.toJson()).toList();
      localData.write(storageKeyUnHideData, jsonEncode(existing));
    } catch (e) {
      log(' Error saving main_index data: $e');
    }
  }

  Map<String, dynamic> loadUnHideData() {
    try {
      final jsonString = localData.read(storageKeyUnHideData);

      if (jsonString == null) {
        log(' No data found in local storage');
        return {};
      }

      return jsonDecode(jsonString);
    } catch (e) {
      log(' Error loading main_index map: $e');
      return {};
    }
  }
  List<DataHideList> loadInHideById({required String mainIndexId}) {
    try {
      final map = loadUnHideData();

      if (!map.containsKey(mainIndexId)) {
        return [];
      }

      final List<DataHideList> result = (map[mainIndexId] as List)
          .map((e) => DataHideList.fromJson(e))
          .toList();
      return result;
    } catch (e) {
      return [];
    }
  }

  // void saveGranthaDataToLocal(List<DataGranthaModelClass> data) {
  //   final encoded = jsonEncode(data.map((e) => e.toJson()).toList());
  //   localData.write(storageKeyGranthaData, encoded);
  // }

  // // SAVE ID-WISE
  // void saveMainIndexDataToLocal(String id, List<fetch.MainIndex> dataList) {
  //   try {
  //     final existing = loadMainIndexDataFromLocalMap();
  //     existing[id] = dataList.map((e) => e.toJson()).toList();
  //     localData.write(storageKeyMainIndexData, jsonEncode(existing));
  //     log('Saved ${dataList.length} main_index items for grantha: $id');
  //   } catch (e) {
  //     log(' Error saving main_index data: $e');
  //   }
  // }


  // void saveFetchGranthaDataToLocal(List<fetch.DataFetchGranthaDataModelClass> data) {
  //   final encoded = jsonEncode(data.map((e) => e.toJson()).toList());
  //   localData.write(storageKeyFetchGranthaData, encoded);
  // }
  //
  // void saveSubIndexDescriptionData(Map<String, DataGranthaDescriptionModelClass> data) {
  //   final encoded = jsonEncode(
  //     data.map((key, value) => MapEntry(key, value.toJson())),
  //   );
  //
  //   localData.write(storageKeySubIndexDescriptionData, encoded);
  // }




  // load data

  // List<DataGranthaModelClass> loadGranthaDataToLocal() {
  //   final jsonString = localData.read(storageKeyGranthaData);
  //   if (jsonString == null) return [];
  //
  //   final List decoded = jsonDecode(jsonString);
  //   return decoded.map((e) => DataGranthaModelClass.fromJson(e)).toList();
  // }
  //
  // // Load complete map from local storage
  // Map<String, dynamic> loadMainIndexDataFromLocalMap() {
  //   try {
  //     final jsonString = localData.read(storageKeyMainIndexData);
  //
  //     if (jsonString == null) {
  //       log(' No data found in local storage');
  //       return {};
  //     }
  //
  //     return jsonDecode(jsonString);
  //   } catch (e) {
  //     log(' Error loading main_index map: $e');
  //     return {};
  //   }
  // }


  // List<fetch.MainIndex> loadMainIndexById(String id) {
  //   try {
  //     final map = loadMainIndexDataFromLocalMap();
  //
  //     if (!map.containsKey(id)) {
  //       log('No data found for grantha ID: $id');
  //       return [];
  //     }
  //
  //     final List<fetch.MainIndex> result = (map[id] as List)
  //         .map((e) => fetch.MainIndex.fromJson(e))
  //         .toList();
  //
  //     log('Loaded ${result.length} main_index items for ID: $id');
  //     return result;
  //   } catch (e) {
  //     log('Error loading main_index by ID: $e');
  //     return [];
  //   }
  // }



  // // Delete main index by ID completely
  // void deleteMainIndexById(String mainIndexId) {
  //   try {
  //     final map = loadMainIndexDataFromLocalMap();
  //     bool deleted = false;
  //
  //     // Remove main index from all grantha IDs
  //     map.forEach((granthaId, value) {
  //       if (value is List) {
  //         final initialLength = value.length;
  //         value.removeWhere((item) => item['id'].toString() == mainIndexId);
  //         if (value.length < initialLength) {
  //           deleted = true;
  //         }
  //       }
  //     });
  //
  //     if (deleted) {
  //       localData.write(storageKeyMainIndexData, jsonEncode(map));
  //       log('Deleted main_index: $mainIndexId from local storage');
  //     }
  //   } catch (e) {
  //     log('Error deleting main_index: $e');
  //   }
  // }

  // // Delete specific sub_index from a main_index
  // void deleteSubIndexById(String granthaId, String mainIndexId, String subIndexId) {
  //   try {
  //     final map = loadMainIndexDataFromLocalMap();
  //
  //     if (!map.containsKey(granthaId)) {
  //       log(' Grantha ID $granthaId not found in local storage');
  //       return;
  //     }
  //
  //     final mainIndexList = map[granthaId] as List;
  //     bool deleted = false;
  //
  //     // Find the main index and remove sub_index
  //     for (var i = 0; i < mainIndexList.length; i++) {
  //       final mainItem = mainIndexList[i];
  //
  //       if (mainItem['id'].toString() == mainIndexId) {
  //         if (mainItem['sub_index'] != null && mainItem['sub_index'] is List) {
  //           final subIndexList = mainItem['sub_index'] as List;
  //           final initialLength = subIndexList.length;
  //
  //           // Remove the deleted sub_index
  //           subIndexList.removeWhere((subItem) =>
  //           subItem['id'].toString() == subIndexId
  //           );
  //
  //           if (subIndexList.length < initialLength) {
  //             deleted = true;
  //             mainItem['sub_index'] = subIndexList;
  //             mainIndexList[i] = mainItem;
  //           }
  //           break;
  //         }
  //       }
  //     }
  //
  //     if (deleted) {
  //       map[granthaId] = mainIndexList;
  //       localData.write(storageKeyMainIndexData, jsonEncode(map));
  //       log('Deleted sub_index: $subIndexId from main_index: $mainIndexId');
  //     }
  //   } catch (e) {
  //     log(' Error deleting sub_index: $e');
  //   }
  // }

  // List<fetch.DataFetchGranthaDataModelClass> loadFetchGranthaDataToLocal({String? search}) {
  //   final jsonString = localData.read(storageKeyFetchGranthaData);
  //   if (jsonString == null) return [];
  //
  //   final List decoded = jsonDecode(jsonString);
  //   final List<fetch.DataFetchGranthaDataModelClass> allData =
  //   decoded.map((e) => fetch.DataFetchGranthaDataModelClass.fromJson(e)).toList();
  //
  //   // If search empty → return full data (NO filtering)
  //   if (search == null || search.trim().isEmpty) {
  //     return allData;
  //   }
  //
  //   final query = search.toLowerCase().trim();
  //
  //   List<fetch.DataFetchGranthaDataModelClass> result = [];
  //
  //   for (var grantha in allData) {
  //     // Filtered MainIndex list (new)
  //     List<fetch.MainIndex> matchedMainIndexes = [];
  //
  //     if (grantha.mainIndex != null) {
  //       for (var main in grantha.mainIndex!) {
  //         bool mainMatch = false;
  //
  //         // Search inside MainIndex.name
  //         if ((main.name ?? "").toLowerCase().contains(query)) {
  //           mainMatch = true;
  //         }
  //
  //         // Filter subIndex inside this mainIndex
  //         List<fetch.SubIndex> matchedSubIndexes = [];
  //
  //         if (main.subIndex != null) {
  //           for (var sub in main.subIndex!) {
  //             bool subMatch = false;
  //
  //             // Search in subIndex fields
  //             if ((sub.name ?? "").toLowerCase().contains(query) ||
  //                 (sub.tags ?? "").toLowerCase().contains(query)) {
  //               subMatch = true;
  //             }
  //
  //             // Filter description
  //             List<fetch.Description> matchedDescriptions = [];
  //
  //             if (sub.description != null) {
  //               for (var desc in sub.description!) {
  //                 if ((desc.description ?? "").toLowerCase().contains(query)) {
  //                   matchedDescriptions.add(desc);
  //                 }
  //               }
  //             }
  //
  //             // If description matched → include subIndex
  //             if (matchedDescriptions.isNotEmpty) {
  //               subMatch = true;
  //             }
  //
  //             // If subIndex matched → include it but with filtered descriptions
  //             if (subMatch) {
  //               matchedSubIndexes.add(
  //                 fetch.SubIndex(
  //                   id: sub.id,
  //                   mainIndexId: sub.mainIndexId,
  //                   name: sub.name,
  //                   tags: sub.tags,
  //                   status: sub.status,
  //                   description: matchedDescriptions.isEmpty
  //                       ? sub.description // no desc filtering
  //                       : matchedDescriptions, // filtered desc
  //                 ),
  //               );
  //             }
  //           }
  //         }
  //
  //         // If mainIndex matched OR has any subIndex matched → include it
  //         if (mainMatch || matchedSubIndexes.isNotEmpty) {
  //           matchedMainIndexes.add(
  //             fetch.MainIndex(
  //               id: main.id,
  //               granthId: main.granthId,
  //               name: main.name,
  //               status: main.status,
  //               subIndex: matchedSubIndexes.isEmpty ? main.subIndex : matchedSubIndexes,
  //             ),
  //           );
  //         }
  //       }
  //     }
  //
  //     // If grantha matched OR any mainIndex matched
  //     bool granthaTitleMatch = (grantha.title ?? "").toLowerCase().contains(query);
  //
  //     if (granthaTitleMatch || matchedMainIndexes.isNotEmpty) {
  //       result.add(
  //         fetch.DataFetchGranthaDataModelClass(
  //           id: grantha.id,
  //           title: grantha.title,
  //           image: grantha.image,
  //           mainIndex: matchedMainIndexes.isEmpty ? grantha.mainIndex : matchedMainIndexes,
  //         ),
  //       );
  //     }
  //   }
  //
  //   return result;
  // }
  //
  //
  // Map<String, DataGranthaDescriptionModelClass> loadSubIndexDescriptionData() {
  //   final jsonString = localData.read(storageKeySubIndexDescriptionData);
  //
  //   if (jsonString == null) return {};
  //
  //   final Map decoded = jsonDecode(jsonString);
  //
  //   return decoded.map((key, value) => MapEntry(key, DataGranthaDescriptionModelClass.fromJson(value)));
  // }

}