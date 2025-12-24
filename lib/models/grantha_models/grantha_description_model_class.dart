class GranthaDescriptionModelClass {
  bool? status;
  String? message;
  DataGranthaDescriptionModelClass? dataGranthaDescriptionModelClass;

  GranthaDescriptionModelClass({this.status, this.message, this.dataGranthaDescriptionModelClass});

  GranthaDescriptionModelClass.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    dataGranthaDescriptionModelClass = json['data'] != null ? DataGranthaDescriptionModelClass.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (dataGranthaDescriptionModelClass != null) {
      data['data'] = dataGranthaDescriptionModelClass!.toJson();
    }
    return data;
  }
}

class DataGranthaDescriptionModelClass {
  final String? title;
  final List<String>? descriptions;
  final int? isFavourite;
  final String? pdfUrl;

  DataGranthaDescriptionModelClass({this.isFavourite, this.title, this.descriptions, this.pdfUrl});

  factory DataGranthaDescriptionModelClass.fromJson(Map<String, dynamic> json) {
    return DataGranthaDescriptionModelClass(
      title: json['title'],
      descriptions: List<String>.from(json['descriptions'] ?? []),
      isFavourite: json['is_favourite'],
      pdfUrl: json['pdf_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'descriptions': descriptions,
      'is_favourite': isFavourite,
      'pdf_url' : pdfUrl
    };
  }
}
