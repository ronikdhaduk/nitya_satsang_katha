import 'dart:convert';
import 'dart:developer';

import 'package:get_storage/get_storage.dart';
import 'package:nitya_satsang_katha/models/all_grantha/all_fetch_grantha_data_model.dart' as allFetch;
import 'package:shared_preferences/shared_preferences.dart';



final localData = GetStorage();

class StorageHelper {
  static Future<void> saveLastPageData({
    required int nextBtn,
    required String title,
    required List<Map<String, dynamic>> mainIndexData,
    required List<Map<String, dynamic>> subIndexData,
    required int previousIndex,
    required int nextIndex,
    required int currentSubIndexId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("nextBtn", nextBtn);
    await prefs.setString("title", title);
    await prefs.setInt("previousIndex", previousIndex);
    await prefs.setInt("nextIndex", nextIndex);
    await prefs.setInt("currentSubIndexId", currentSubIndexId);
    await prefs.setString("mainIndexData", jsonEncode(mainIndexData));
    await prefs.setString("subIndexData", jsonEncode(subIndexData));
  }

  static Future<Map<String, dynamic>?> getLastPageData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey("nextBtn")) return null;

    return {
      "nextBtn": prefs.getInt("nextBtn"),
      "title": prefs.getString("title"),
      "previousIndex": prefs.getInt("previousIndex"),
      "nextIndex": prefs.getInt("nextIndex"),
      "currentSubIndexId": prefs.getInt("currentSubIndexId"),
      "mainIndexData": prefs.getString("mainIndexData"),
      "subIndexData": prefs.getString("subIndexData"),
    };
  }

  static Future<void> updateDuringNavigation({
    required int nextBtn,
    required String title,
    required List<allFetch.MainIndex> mainIndexData,
    required List<allFetch.SubIndex> subIndexData,
    required int previousIndex,
    required int nextIndex,
    required int currentSubIndexId,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt("nextBtn", nextBtn);
    await prefs.setString("title", title);
    await prefs.setInt("previousIndex", previousIndex);
    await prefs.setInt("nextIndex", nextIndex);
    await prefs.setInt("currentSubIndexId", currentSubIndexId);

    await prefs.setString(
      "mainIndexData",
      jsonEncode(mainIndexData.map((e) => e.toJson()).toList()),
    );

    await prefs.setString(
      "subIndexData",
      jsonEncode(subIndexData.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> clearLastPageData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove("nextBtn");
      await prefs.remove("title");
      await prefs.remove("previousIndex");
      await prefs.remove("nextIndex");
      await prefs.remove("currentSubIndexId");
      await prefs.remove("mainIndexData");
      await prefs.remove("subIndexData");

      log('Cleared last page data');
    } catch (e) {
      log('Error clearing last page data: $e');
    }
  }
}

