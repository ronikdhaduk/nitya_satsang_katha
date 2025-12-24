class IsFavouriteModelClass {
  bool? status;
  String? message;

  IsFavouriteModelClass({this.status, this.message});

  IsFavouriteModelClass.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    return data;
  }
}
