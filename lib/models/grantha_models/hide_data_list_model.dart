import '../../view/search_home_all_granth/search_sub_index_listing_page.dart';

class HideDataListModel {
  bool? status;
  String? message;
  List<DataHideList>? dataDataHideList;

  HideDataListModel({this.status, this.message, this.dataDataHideList});

  HideDataListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      dataDataHideList = <DataHideList>[];
      json['data'].forEach((v) {
        dataDataHideList!.add(new DataHideList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.dataDataHideList != null) {
      data['data'] = this.dataDataHideList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DataHideList extends BaseIndex{
  int? id;
  int? mainIndexId;
  String? name;
  String? tags;
  List<Description>? description;
  int? status;
  int? isdelete;
  int? createdBy;
  String? createdAt;
  String? updatedAt;
  int? isFavourite;

  DataHideList(
      {this.id,
        this.mainIndexId,
        this.name,
        this.tags,
        this.description,
        this.status,
        this.isdelete,
        this.createdBy,
        this.createdAt,
        this.isFavourite,
        this.updatedAt});

  DataHideList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainIndexId = json['main_index_id'];
    name = json['name'];
    tags = json['tags'];
    if (json['description'] != null) {
      description = <Description>[];
      json['description'].forEach((v) {
        description!.add(new Description.fromJson(v));
      });
    }
    status = json['status'];
    isdelete = json['isdelete'];
    createdBy = json['created_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    isFavourite = json['is_favourite'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['main_index_id'] = this.mainIndexId;
    data['name'] = this.name;
    data['tags'] = this.tags;
    if (this.description != null) {
      data['description'] = this.description!.map((v) => v.toJson()).toList();
    }
    data['status'] = this.status;
    data['isdelete'] = this.isdelete;
    data['created_by'] = this.createdBy;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['is_favourite'] = this.isFavourite;
    return data;
  }
}

class Description {
  int? id;
  int? subIndexId;
  String? title;
  String? description;
  String? createdAt;
  String? updatedAt;

  Description(
      {this.id,
        this.subIndexId,
        this.title,
        this.description,
        this.createdAt,
        this.updatedAt});

  Description.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    subIndexId = json['sub_index_id'];
    title = json['title'];
    description = json['description'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['sub_index_id'] = this.subIndexId;
    data['title'] = this.title;
    data['description'] = this.description;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
