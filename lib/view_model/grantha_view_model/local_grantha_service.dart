import 'dart:developer';

import 'package:hive/hive.dart';

import '../../models/all_grantha/all_fetch_grantha_data_model.dart';
typedef IdGetter<T> = int? Function(T item);
typedef DeleteChecker<T> = bool Function(T item);

List<T> syncById<T>({
  required List<T> localList,
  required List<T> apiList,
  required IdGetter<T> getId,
  required DeleteChecker<T> isDeleted,
}) {
  final Map<int, T> localMap = {
    for (final item in localList)
      if (getId(item) != null) getId(item)!: item,
  };

  for (final apiItem in apiList) {
    final id = getId(apiItem);
    if (id == null) continue;

    /// DELETE
    if (isDeleted(apiItem)) {
      localMap.remove(id);
      continue;
    }

    /// ADD / UPDATE
    localMap[id] = apiItem;
  }

  return localMap.values.toList();
}

class LocalGranthaService {
  static const String _boxName = "granthBox";
  static const String _dataKey = "granthData";

  // Box get karo
  Box _getBox() => Hive.box(_boxName);

  Future<void> syncGranth({required AllFetchGranthaData apiData,}) async {
    final box = _getBox();
    final localData = box.get(_dataKey) as AllFetchGranthaData?;

    /// First time save
    if (localData == null) {
      await box.put(_dataKey, apiData);
      await box.flush();
      return;
    }

    /// Local Map
    final Map<int, GranthData> localMap = {
      for (final g in localData.data ?? [])
        if (g.id != null) g.id!: g
    };

    /// API Map
    final Map<int, GranthData> apiMap = {
      for (final g in apiData.data ?? [])
        if (g.id != null) g.id!: g
    };

    /// START with local data (IMPORTANT)
    final Map<int, GranthData> finalMap = Map.from(localMap);

    for (final entry in apiMap.entries) {
      final id = entry.key;
      final apiGranth = entry.value;

      /// DELETE (API says delete)
      if (apiGranth.isDelete == 1) {
        finalMap.remove(id);
        continue;
      }

      /// UPDATE (id match)
      if (finalMap.containsKey(id)) {
        final localGranth = finalMap[id]!;

        ///  Sync MainIndex only if API sends
        if (apiGranth.mainIndex != null) {
          localGranth.mainIndex = syncMainIndex(
            local: localGranth.mainIndex ?? [],
            api: apiGranth.mainIndex!,
          );
        }

        /// Update scalar fields
        localGranth
          ..title = apiGranth.title
          ..image = apiGranth.image
          ..isUserSpecific = apiGranth.isUserSpecific
          ..updatedAt = apiGranth.updatedAt
          ..isDelete = apiGranth.isDelete;
      }
      ///  ADD NEW
      else {
        finalMap[id] = apiGranth;
      }
    }

    final newData = AllFetchGranthaData(
      status: apiData.status,
      message: apiData.message,
      data: finalMap.values.toList(),
    );

    await box.put(_dataKey, newData);
    await box.flush();

    log("Granth sync completed | Total: ${finalMap.length}");
  }

  //  Get all data
  AllFetchGranthaData? getAllGranthData() {
    try {
      final box = _getBox();
      final data = box.get(_dataKey) as AllFetchGranthaData?;
      log(" Retrieved data. Total Granths: ${data?.data?.length}");
      return data;
    } catch (e) {
      log(" Error getting data: $e");
      return null;
    }
  }

  //  Get Granth by ID
  GranthData? getGranthById({required int granthId}) {
    try {
      final allData = getAllGranthData();
      if (allData?.data == null) return null;

      return allData!.data!.firstWhere(
            (granth) => granth.id == granthId,
        orElse: () => GranthData(),
      );
    } catch (e) {
      log(" Error getting Granth by ID $granthId: $e");
      return null;
    }
  }

  //  Get all Granths list
  List<GranthData> getAllGranths() {
    try {
      final allData = getAllGranthData();
      return allData?.data ?? [];
    } catch (e) {
      log(" Error getting all Granths: $e");
      return [];
    }
  }

  //  Get MainIndex by Granth ID
  List<MainIndex> getMainIndexByGranthId({required int granthId}) {
    try {
      final granth = getGranthById(granthId: granthId);
      return granth?.mainIndex ?? [];
    } catch (e) {
      log(" Error getting MainIndex for Granth $granthId: $e");
      return [];
    }
  }
  List<MainIndex> syncMainIndex({
    required List<MainIndex> local,
    required List<MainIndex> api,
  }) {
    final Map<int, MainIndex> localMap = {
      for (final m in local)
        if (m.id != null) m.id!: m
    };

    for (final apiMain in api) {
      final id = apiMain.id;
      if (id == null) continue;

      ///  DELETE
      if (apiMain.isDelete == 1) {
        localMap.remove(id);
        continue;
      }

      if (localMap.containsKey(id)) {
        final localMain = localMap[id]!;

        /// SubIndex only if API sends it
        if (apiMain.subIndexData != null) {
          localMain.subIndexData = _syncSubIndex(
            local: localMain.subIndexData ?? [],
            api: apiMain.subIndexData!,
          );
        }

        localMap[id] = localMain;
      } else {
        /// NEW
        localMap[id] = apiMain;
      }
    }

    return localMap.values.toList();
  }





  Future<void> syncMainIndexByGranthId({
    required int granthId,
    required List<MainIndex> apiList,
  }) async {
    try {
      final granth = getGranthById(granthId: granthId);
      if (granth == null) return;

      // final localList = granth.mainIndex ?? [];
      final localList = List<MainIndex>.from(granth.mainIndex ?? []);


      for (final apiItem in apiList) {

        ///  DELETE MAIN INDEX
        if (apiItem.isDelete == 1) {
          localList.removeWhere((l) => l.id == apiItem.id);
          continue;
        }

        final index = localList.indexWhere((l) => l.id == apiItem.id);

        if (index != -1) {
          final localMain = localList[index];

          ///  ONLY sync subIndex if API explicitly sent it
          if (apiItem.subIndexData != null) {
            localMain.subIndexData = _syncSubIndex(
              local: localMain.subIndexData ?? [],
              api: apiItem.subIndexData!,
            );
          }
          //  else → do nothing (local data remains untouched)

          localList[index] = localMain;
        } else {
          /// new main index
          localList.add(apiItem);
        }
      }

      granth.mainIndex = localList;
      await updateGranth(granth);

      log(" MainIndex sync completed for granthId=$granthId");
    } catch (e) {
      log("Sync error: $e");
    }
  }

  List<SubIndex> _syncSubIndex({required List<SubIndex> local, required List<SubIndex> api,}) {
    return syncById<SubIndex>(
      localList: local,
      apiList: api,
      getId: (e) => e.id,
      isDeleted: (e) => e.isdelete == 1,
    );
  }


  Future<void> updateGranth(GranthData updatedGranth) async {
    final box = _getBox();
    final AllFetchGranthaData? stored = box.get(_dataKey);

    if (stored == null || stored.data == null) return;

    final List<GranthData> updatedList = List.from(stored.data!);

    final index = updatedList.indexWhere((g) => g.id == updatedGranth.id);
    if (index != -1) {
      updatedList[index] = updatedGranth;
    }

    final newData = AllFetchGranthaData(
      status: stored.status,
      message: stored.message,
      data: updatedList,
    );

    await box.put(_dataKey, newData);
    await box.flush();
  }





  SubIndex? getSubIndexById({required int subIndexId}) {
    try {
      final allGranths = getAllGranths();

      for (var granth in allGranths) {
        if (granth.mainIndex != null) {
          for (var mainIndex in granth.mainIndex!) {
            if (mainIndex.subIndexData != null) {
              for (var subIndex in mainIndex.subIndexData!) {
                if (subIndex.id == subIndexId) {
                  return subIndex;
                }
              }
            }
          }
        }
      }
      return null;
    } catch (e) {
      log(" Error getting SubIndex by ID $subIndexId: $e");
      return null;
    }
  }

  List<DescriptionData> getDescriptionBySubIndexId({required int subIndexId}) {
    try {
      final subIndex = getSubIndexById(subIndexId: subIndexId);
      return subIndex?.descriptions ?? [];
    } catch (e) {
      log("Error getting Description for SubIndex $subIndexId: $e");
      return [];
    }
  }


  // Check if data exists
  bool hasData() {
    try {
      final data = getAllGranthData();
      return data?.data?.isNotEmpty ?? false;
    } catch (e) {
      log("❌ Error checking data: $e");
      return false;
    }
  }

  // Clear all data
  Future<void> clearAllData() async {
    try {
      final box = _getBox();
      await box.clear();
      log("All data cleared");
    } catch (e) {
      log("Error clearing data: $e");
    }
  }

  //  Update favourite status
  Future<bool> updateFavouriteStatus({
    required int subIndexId,
    required int isFavourite,
  }) async {
    try {
      final allData = getAllGranthData();
      if (allData?.data == null) return false;

      bool updated = false;
      for (var granth in allData!.data!) {
        if (granth.mainIndex != null) {
          for (var mainIndex in granth.mainIndex!) {
            if (mainIndex.subIndexData != null) {
              for (var subIndex in mainIndex.subIndexData!) {
                if (subIndex.id == subIndexId) {
                  subIndex.isFavourite =  subIndex.isFavourite == 1 ? 0: 1 ;//isFavourite;
                  updated = true;
                  break;
                }
              }
            }
          }
        }
      }

      if (updated) {
        await syncGranth(apiData: allData);
        log("Favourite status updated for SubIndex $subIndexId");
        return true;
      }
      return false;
    } catch (e) {
      log("Error updating favourite: $e");
      return false;
    }
  }

  List<GranthData> loadSearchGranthaData({String? search}) {
    final box = _getBox();
    final offlineData = box.get(_dataKey) as AllFetchGranthaData?;

    if (offlineData == null) return [];

    final allData = offlineData.data ?? [];

    // If search empty → return full data (NO filtering)
    if (search == null || search.trim().isEmpty) {
      // return allData;
      return [];
    }

    final query = search.toLowerCase().trim();

    List<GranthData> result = [];

    for (var grantha in allData) {
      // Filtered MainIndex list (new)
      List<MainIndex> matchedMainIndexes = [];

      if (grantha.mainIndex != null) {
        for (var main in grantha.mainIndex!) {
          bool mainMatch = false;

          // Search inside MainIndex.name
          if ((main.name ?? "").toLowerCase().contains(query)) {
            mainMatch = true;
          }else{
            mainMatch = false;
          }

          // Filter subIndex inside this mainIndex
          List<SubIndex> matchedSubIndexes = [];

          if (main.subIndexData != null) {
            for (var sub in main.subIndexData!) {
              bool subMatch = false;

              // Search in subIndex fields
              if ((sub.name ?? "").toLowerCase().contains(query) ||
                  (sub.tags ?? "").toLowerCase().contains(query)) {
                subMatch = true;
              }else{
                subMatch = false;
              }

              // Filter description
              List<DescriptionData> matchedDescriptions = [];

              if (sub.descriptions != null) {
                for (var desc in sub.descriptions!) {
                  if ((desc.description ?? "").toLowerCase().contains(query)) {
                    matchedDescriptions.add(desc);
                  }
                }
              }

              // If description matched → include subIndex
              if (matchedDescriptions.isNotEmpty) {
                subMatch = true;
              }else{
                subMatch = false;
              }

              // If subIndex matched → include it but with filtered descriptions
              if (subMatch) {
                matchedSubIndexes.add(
                  SubIndex(
                    id: sub.id,
                    mainIndexId: sub.mainIndexId,
                    name: sub.name,
                    tags: sub.tags,
                    status: sub.status,
                    // descriptions: sub.descriptions

                    descriptions: matchedDescriptions.isEmpty
                        ? sub.descriptions // no desc filtering
                        : matchedDescriptions, // filtered desc
                  ),
                );
              }
            }
          }

          // If mainIndex matched OR has any subIndex matched → include it
          if (mainMatch || matchedSubIndexes.isNotEmpty) {
            matchedMainIndexes.add(
              MainIndex(
                id: main.id,
                granthId: main.granthId,
                name: main.name,
                status: main.status,
                subIndexData: matchedSubIndexes.isEmpty ? main.subIndexData : matchedSubIndexes,
              ),
            );
          }
        }
      }

      // If grantha matched OR any mainIndex matched
      bool granthaTitleMatch = (grantha.title ?? "").toLowerCase().contains(query);

      if (granthaTitleMatch || matchedMainIndexes.isNotEmpty) {
        result.add(
          GranthData(
            id: grantha.id,
            title: grantha.title,
            image: grantha.image,
            mainIndex: matchedMainIndexes.isEmpty ? grantha.mainIndex : matchedMainIndexes,
          ),
        );
      }
    }

    return result;
  }
}