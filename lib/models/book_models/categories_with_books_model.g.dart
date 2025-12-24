// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categories_with_books_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CategoriesWithBooksAdapter extends TypeAdapter<CategoriesWithBooks> {
  @override
  final int typeId = 5;

  @override
  CategoriesWithBooks read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CategoriesWithBooks(
      status: fields[0] as bool,
      message: fields[1] as String,
      data: (fields[2] as List).cast<Category>(),
    );
  }

  @override
  void write(BinaryWriter writer, CategoriesWithBooks obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.status)
      ..writeByte(1)
      ..write(obj.message)
      ..writeByte(2)
      ..write(obj.data);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoriesWithBooksAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CategoryAdapter extends TypeAdapter<Category> {
  @override
  final int typeId = 6;

  @override
  Category read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Category(
      id: fields[0] as int,
      name: fields[1] as String,
      image: fields[2] as String,
      pdf: fields[3] as String,
      isDelete: fields[4] as int,
      books: (fields[5] as List).cast<Book>(),
      children: (fields[6] as List).cast<Category>(),
    );
  }

  @override
  void write(BinaryWriter writer, Category obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.pdf)
      ..writeByte(4)
      ..write(obj.isDelete)
      ..writeByte(5)
      ..write(obj.books)
      ..writeByte(6)
      ..write(obj.children);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BookAdapter extends TypeAdapter<Book> {
  @override
  final int typeId = 7;

  @override
  Book read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Book(
      id: fields[0] as int,
      title: fields[1] as String,
      image: fields[2] as String,
      pdf: fields[3] as String,
      isDelete: fields[4] as int,
      descriptions: (fields[5] as List).cast<Descriptions>(),
    );
  }

  @override
  void write(BinaryWriter writer, Book obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.pdf)
      ..writeByte(4)
      ..write(obj.isDelete)
      ..writeByte(5)
      ..write(obj.descriptions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DescriptionsAdapter extends TypeAdapter<Descriptions> {
  @override
  final int typeId = 8;

  @override
  Descriptions read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Descriptions(
      id: fields[0] as int?,
      content: fields[1] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Descriptions obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DescriptionsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
