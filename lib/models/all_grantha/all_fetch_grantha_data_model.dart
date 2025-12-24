import 'package:hive/hive.dart';

part 'all_fetch_grantha_data_model.g.dart';

@HiveType(typeId: 0)
class AllFetchGranthaData {
  @HiveField(0)
  bool? status;

  @HiveField(1)
  String? message;

  @HiveField(2)
  List<GranthData>? data;

  AllFetchGranthaData({this.status, this.message, this.data});

  factory AllFetchGranthaData.fromJson(Map<String, dynamic> json) {
    return AllFetchGranthaData(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null
          ? List<GranthData>.from(
          json['data'].map((x) => GranthData.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data?.map((x) => x.toJson()).toList(),
  };
}

@HiveType(typeId: 1)
class GranthData {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? title;

  @HiveField(2)
  String? image;

  @HiveField(3)
  int? isUserSpecific;

  @HiveField(4)
  int? createdBy;

  @HiveField(5)
  int? isDelete;

  @HiveField(6)
  String? createdAt;

  @HiveField(7)
  String? updatedAt;

  @HiveField(8)
  List<MainIndex>? mainIndex;

  GranthData({
    this.id,
    this.title,
    this.image,
    this.isUserSpecific,
    this.createdBy,
    this.isDelete,
    this.createdAt,
    this.updatedAt,
    this.mainIndex,
  });

  factory GranthData.fromJson(Map<String, dynamic> json) {
    return GranthData(
      id: json['id'],
      title: json['title'],
      image: json['image'],
      isUserSpecific: json['is_user_specific'],
      createdBy: json['created_by'],
      isDelete: json['is_delete'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      mainIndex: json['main_index'] != null
          ? List<MainIndex>.from(
          json['main_index'].map((x) => MainIndex.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "image": image,
    "is_user_specific": isUserSpecific,
    "created_by": createdBy,
    "is_delete": isDelete,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "main_index": mainIndex?.map((x) => x.toJson()).toList(),
  };
}

@HiveType(typeId: 2)
class MainIndex {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int? granthId;

  @HiveField(2)
  String? name;

  @HiveField(3)
  int? isUserSpecific;

  @HiveField(4)
  int? orderNo;

  @HiveField(5)
  int? status;

  @HiveField(6)
  int? isDelete;

  @HiveField(7)
  int? createdBy;

  @HiveField(8)
  String? createdAt;

  @HiveField(9)
  String? updatedAt;

  @HiveField(10)
  List<SubIndex>? subIndexData;

  MainIndex({
    this.id,
    this.granthId,
    this.name,
    this.isUserSpecific,
    this.orderNo,
    this.status,
    this.isDelete,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.subIndexData,
  });

  factory MainIndex.fromJson(Map<String, dynamic> json) {
    return MainIndex(
      id: json['id'],
      granthId: json['granth_id'],
      name: json['name'],
      isUserSpecific: json['is_user_specific'],
      orderNo: json['order_no'],
      status: json['status'],
      isDelete: json['isdelete'],
      createdBy: json['created_by'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      subIndexData: json['sub_index'] != null
          ? List<SubIndex>.from(
          json['sub_index'].map((x) => SubIndex.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "granth_id": granthId,
    "name": name,
    "is_user_specific": isUserSpecific,
    "order_no": orderNo,
    "status": status,
    "isdelete": isDelete,
    "created_by": createdBy,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "sub_index": subIndexData?.map((x) => x.toJson()).toList(),
  };
}

@HiveType(typeId: 3)
class SubIndex {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int? mainIndexId;

  @HiveField(2)
  String? name;

  @HiveField(3)
  String? tags;

  @HiveField(4)
  List<DescriptionData>? descriptions;

  @HiveField(5)
  String? createdAt;

  @HiveField(6)
  String? updatedAt;

  @HiveField(7)
  int? status;

  @HiveField(8)
  int? isdelete;

  @HiveField(9)
  int? createdBy;

  @HiveField(10)
  int? isFavourite;

  @HiveField(11)
  String? pdfUrl;


  SubIndex({
    this.id,
    this.mainIndexId,
    this.name,
    this.tags,
    this.descriptions,
    this.createdAt,
    this.updatedAt,
    this.status,
    this.isdelete,
    this.createdBy,
    this.isFavourite,
    this.pdfUrl,
  });

  factory SubIndex.fromJson(Map<String, dynamic> json) {
    return SubIndex(
      id: json['id'],
      mainIndexId: json['main_index_id'],
      name: json['name'],
      tags: json['tags'],
      descriptions: json['descriptions'] != null
          ? List<DescriptionData>.from(
          json['descriptions'].map((x) => DescriptionData.fromJson(x)))
          : [],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      status: json['status'],
      isdelete: json['isdelete'],
      createdBy: json['created_by'],
      isFavourite: json['is_favourite'],
      pdfUrl: json['pdf_url'],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "main_index_id": mainIndexId,
    "name": name,
    "tags": tags,
    "descriptions": descriptions?.map((x) => x.toJson()).toList(),
    "created_at": createdAt,
    "updated_at": updatedAt,
    "status": status,
    "isdelete": isdelete,
    "created_by": createdBy,
    "is_favourite": isFavourite,
    "pdf_url": pdfUrl,
  };
}

@HiveType(typeId: 4)
class DescriptionData {
  @HiveField(0)
  int? id;

  @HiveField(1)
  int? SubIndexDataId;

  @HiveField(2)
  String? title;

  @HiveField(3)
  String? description;

  DescriptionData({this.id, this.SubIndexDataId, this.title, this.description});

  factory DescriptionData.fromJson(Map<String, dynamic> json) {
    return DescriptionData(
      id: json['id'],
      SubIndexDataId: json['sub_index_id'],
      title: json['title'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "sub_index_id": SubIndexDataId,
    "title": title,
    "description": description,
  };
}