import 'dart:convert';

import '../../models/favorite_models/is_favourite_list_model_class.dart';
import '../../utils/local_data.dart';
import 'package:nitya_satsang_katha/models/grantha_models/grantha_description_model_class.dart';

class LocalFavoriteData {
  final storageKeyIsFavoriteMainIndex = 'isFavoriteMainIndexData';
  final storageKeyIsFavoriteSubIndexDescriptionData = 'isFavoriteSubIndexDescriptionData';


  // save data to local
  void saveFavoriteMainIndexDataToLocal(List<IsFavouriteListModelClassData> data) {
    final encoded = jsonEncode(data.map((e) => e.toJson()).toList());
    localData.write(storageKeyIsFavoriteMainIndex, encoded);
  }

  void saveFavoriteSubIndexDescriptionData(Map<String, DataGranthaDescriptionModelClass> data) {
    final encoded = jsonEncode(
      data.map((key, value) => MapEntry(key, value.toJson())),
    );

    localData.write(storageKeyIsFavoriteSubIndexDescriptionData, encoded);
  }

  // load data to local
  List<IsFavouriteListModelClassData> loadFavoriteMainIndexDataToLocal() {
    final jsonString = localData.read(storageKeyIsFavoriteMainIndex);
    if (jsonString == null) return [];

    final List decoded = jsonDecode(jsonString);
    return decoded.map((e) => IsFavouriteListModelClassData.fromJson(e)).toList();
  }

  Map<String, DataGranthaDescriptionModelClass> loadFavoriteSubIndexDescriptionData() {
    final jsonString = localData.read(storageKeyIsFavoriteSubIndexDescriptionData);

    if (jsonString == null) return {};

    final Map decoded = jsonDecode(jsonString);

    return decoded.map((key, value) => MapEntry(key, DataGranthaDescriptionModelClass.fromJson(value)));
  }

}