class IsFavouriteListModelClass {
  bool? status;
  String? message;
  List<IsFavouriteListModelClassData>? dataIsFavouriteListModelClass;

  IsFavouriteListModelClass({this.status, this.message, this.dataIsFavouriteListModelClass});

  IsFavouriteListModelClass.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      dataIsFavouriteListModelClass = <IsFavouriteListModelClassData>[];
      json['data'].forEach((v) {
        dataIsFavouriteListModelClass!.add(IsFavouriteListModelClassData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (dataIsFavouriteListModelClass != null) {
      data['data'] = dataIsFavouriteListModelClass!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class IsFavouriteListModelClassData {
  int? id;
  String? name;
  int? status;
  int? isdelete;
  int? createdBy;
  String? createdAt;
  String? updatedAt;
  List<SubIndex>? subIndex;

  IsFavouriteListModelClassData(
      {this.id,
        this.name,
        this.status,
        this.isdelete,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
        this.subIndex});

  IsFavouriteListModelClassData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    status = json['status'];
    isdelete = json['isdelete'];
    createdBy = json['created_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['sub_index'] != null) {
      subIndex = <SubIndex>[];
      json['sub_index'].forEach((v) {
        subIndex!.add(SubIndex.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['status'] = status;
    data['isdelete'] = isdelete;
    data['created_by'] = createdBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (subIndex != null) {
      data['sub_index'] = subIndex!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubIndex {
  int? id;
  int? mainIndexId;
  String? name;
  String? description;
  int? status;
  int? isdelete;
  int? createdBy;
  String? createdAt;
  String? updatedAt;

  SubIndex(
      {this.id,
        this.mainIndexId,
        this.name,
        this.description,
        this.status,
        this.isdelete,
        this.createdBy,
        this.createdAt,
        this.updatedAt});

  SubIndex.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainIndexId = json['main_index_id'];
    name = json['name'];
    description = json['description'];
    status = json['status'];
    isdelete = json['isdelete'];
    createdBy = json['created_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['main_index_id'] = mainIndexId;
    data['name'] = name;
    data['description'] = description;
    data['status'] = status;
    data['isdelete'] = isdelete;
    data['created_by'] = createdBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
