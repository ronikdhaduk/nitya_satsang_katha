import '../../view/search_home_all_granth/search_sub_index_listing_page.dart';

class FetchGranthaDataModelClass {
  bool? status;
  String? message;
  List<DataFetchGranthaDataModelClass>? data;

  FetchGranthaDataModelClass({this.status, this.message, this.data});

  FetchGranthaDataModelClass.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <DataFetchGranthaDataModelClass>[];
      json['data'].forEach((v) {
        data!.add(new DataFetchGranthaDataModelClass.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DataFetchGranthaDataModelClass {
  int? id;
  String? title;
  String? image;
  int? isUserSpecific;
  int? createdBy;
  int? isDelete;
  String? createdAt;
  String? updatedAt;
  List<MainIndex>? mainIndex;

  DataFetchGranthaDataModelClass(
      {this.id,
        this.title,
        this.image,
        this.isUserSpecific,
        this.createdBy,
        this.isDelete,
        this.createdAt,
        this.updatedAt,
        this.mainIndex});

  DataFetchGranthaDataModelClass.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    image = json['image'];
    isUserSpecific = json['is_user_specific'];
    createdBy = json['created_by'];
    isDelete = json['is_delete'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['main_index'] != null) {
      mainIndex = <MainIndex>[];
      json['main_index'].forEach((v) {
        mainIndex!.add(new MainIndex.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['image'] = this.image;
    data['is_user_specific'] = this.isUserSpecific;
    data['created_by'] = this.createdBy;
    data['is_delete'] = this.isDelete;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.mainIndex != null) {
      data['main_index'] = this.mainIndex!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MainIndex {
  int? id;
  int? granthId;
  String? name;
  int? isUserSpecific;
  int? status;
  int? isdelete;
  int? createdBy;
  String? createdAt;
  String? updatedAt;
  List<SubIndex>? subIndex;

  MainIndex(
      {this.id,
        this.granthId,
        this.name,
        this.isUserSpecific,
        this.status,
        this.isdelete,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
        this.subIndex});

  MainIndex.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    granthId = json['granth_id'];
    name = json['name'];
    isUserSpecific = json['is_user_specific'];
    status = json['status'];
    isdelete = json['isdelete'];
    createdBy = json['created_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['sub_index'] != null) {
      subIndex = <SubIndex>[];
      json['sub_index'].forEach((v) {
        subIndex!.add(new SubIndex.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['granth_id'] = this.granthId;
    data['name'] = this.name;
    data['is_user_specific'] = this.isUserSpecific;
    data['status'] = this.status;
    data['isdelete'] = this.isdelete;
    data['created_by'] = this.createdBy;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.subIndex != null) {
      data['sub_index'] = this.subIndex!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubIndex extends BaseIndex{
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

  SubIndex(
      {this.id,
        this.mainIndexId,
        this.name,
        this.tags,
        this.description,
        this.status,
        this.isdelete,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
        this.isFavourite});

  SubIndex.fromJson(Map<String, dynamic> json) {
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
