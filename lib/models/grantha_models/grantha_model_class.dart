class GranthaModelClass {
  bool? status;
  String? message;
  List<DataGranthaModelClass>? dataDataGranthaModelClass;

  GranthaModelClass({this.status, this.message, this.dataDataGranthaModelClass});

  GranthaModelClass.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      dataDataGranthaModelClass = <DataGranthaModelClass>[];
      json['data'].forEach((v) {
        dataDataGranthaModelClass!.add(DataGranthaModelClass.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (dataDataGranthaModelClass != null) {
      data['data'] = dataDataGranthaModelClass!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DataGranthaModelClass {
  int? id;
  String? title;
  String? image;

  DataGranthaModelClass({this.id, this.title, this.image});

  DataGranthaModelClass.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['image'] = image;
    return data;
  }
}
