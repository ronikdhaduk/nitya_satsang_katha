import 'package:hive/hive.dart';

part 'categories_with_books_model.g.dart';

@HiveType(typeId: 5)
class CategoriesWithBooks extends HiveObject {

  @HiveField(0)
  final bool status;

  @HiveField(1)
  final String message;

  @HiveField(2)
  final List<Category> data;

  CategoriesWithBooks({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CategoriesWithBooks.fromJson(Map<String, dynamic> json) {
    return CategoriesWithBooks(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] == null
          ? []
          : List<Category>.from(json['data'].map((x) => Category.fromJson(x))),
    );
  }
}

@HiveType(typeId: 6)
class Category extends HiveObject {

  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final String pdf;

  @HiveField(4)
  final int isDelete;

  @HiveField(5)
  final List<Book> books;

  @HiveField(6)
  final List<Category> children;

  Category({
    required this.id,
    required this.name,
    required this.image,
    required this.pdf,
    required this.isDelete,
    required this.books,
    required this.children,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      image: json['image'] ?? "",
      pdf: json['pdf'] ?? "",
      isDelete: json['is_delete'] ?? 0,
      books: json['books'] == null
          ? []
          : List<Book>.from(json['books'].map((x) => Book.fromJson(x))),
      children: json['children'] == null
          ? []
          : List<Category>.from(json['children'].map((x) => Category.fromJson(x))),
    );
  }
}

@HiveType(typeId: 7)
class Book extends HiveObject {

  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final String pdf;

  @HiveField(4)
  final int isDelete;

  @HiveField(5)
  final List<Descriptions> descriptions;

  Book({
    required this.id,
    required this.title,
    required this.image,
    required this.pdf,
    required this.isDelete,
    required this.descriptions,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? 0,
      title: json['title'] ?? "",
      image: json['image'] ?? "",
      pdf: json['pdf'] ?? "",
      isDelete: json['is_delete'] ?? 0,
      descriptions: json['descriptions'] == null
          ? []
          : List<Descriptions>.from(
          json['descriptions'].map((x) => Descriptions.fromJson(x))),
    );
  }
}

@HiveType(typeId: 8)
class Descriptions extends HiveObject {

  @HiveField(0)
  int? id;

  @HiveField(1)
  String? content;

  Descriptions({this.id, this.content});

  factory Descriptions.fromJson(Map<String, dynamic> json) {
    return Descriptions(
      id: json['id'],
      content: json['content'],
    );
  }
}