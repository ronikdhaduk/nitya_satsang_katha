import 'dart:convert';

import '../../models/grantha_models/grantha_description_model_class.dart';
import '../../utils/local_data.dart';

class LocalDataSearchHomeAllGrantha {
  final storageKeySearchSubIndexDescriptionData = 'searchSubIndexDescriptionData';

  //save data to local
  void saveSearchSubIndexDescriptionData(Map<String, DataGranthaDescriptionModelClass> data) {
    final encoded = jsonEncode(
      data.map((key, value) => MapEntry(key, value.toJson())),
    );

    localData.write(storageKeySearchSubIndexDescriptionData, encoded);
  }

  // load data to local
  Map<String, DataGranthaDescriptionModelClass> loadSearchSubIndexDescriptionData() {
    final jsonString = localData.read(storageKeySearchSubIndexDescriptionData);

    if (jsonString == null) return {};

    final Map decoded = jsonDecode(jsonString);

    return decoded.map((key, value) => MapEntry(key, DataGranthaDescriptionModelClass.fromJson(value)));
  }

}