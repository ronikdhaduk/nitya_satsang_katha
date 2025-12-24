// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_fetch_grantha_data_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AllFetchGranthaDataAdapter extends TypeAdapter<AllFetchGranthaData> {
  @override
  final int typeId = 0;

  @override
  AllFetchGranthaData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AllFetchGranthaData(
      status: fields[0] as bool?,
      message: fields[1] as String?,
      data: (fields[2] as List?)?.cast<GranthData>(),
    );
  }

  @override
  void write(BinaryWriter writer, AllFetchGranthaData obj) {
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
      other is AllFetchGranthaDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GranthDataAdapter extends TypeAdapter<GranthData> {
  @override
  final int typeId = 1;

  @override
  GranthData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GranthData(
      id: fields[0] as int?,
      title: fields[1] as String?,
      image: fields[2] as String?,
      isUserSpecific: fields[3] as int?,
      createdBy: fields[4] as int?,
      isDelete: fields[5] as int?,
      createdAt: fields[6] as String?,
      updatedAt: fields[7] as String?,
      mainIndex: (fields[8] as List?)?.cast<MainIndex>(),
    );
  }

  @override
  void write(BinaryWriter writer, GranthData obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.image)
      ..writeByte(3)
      ..write(obj.isUserSpecific)
      ..writeByte(4)
      ..write(obj.createdBy)
      ..writeByte(5)
      ..write(obj.isDelete)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt)
      ..writeByte(8)
      ..write(obj.mainIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GranthDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MainIndexAdapter extends TypeAdapter<MainIndex> {
  @override
  final int typeId = 2;

  @override
  MainIndex read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MainIndex(
      id: fields[0] as int?,
      granthId: fields[1] as int?,
      name: fields[2] as String?,
      isUserSpecific: fields[3] as int?,
      orderNo: fields[4] as int?,
      status: fields[5] as int?,
      isDelete: fields[6] as int?,
      createdBy: fields[7] as int?,
      createdAt: fields[8] as String?,
      updatedAt: fields[9] as String?,
      subIndexData: (fields[10] as List?)?.cast<SubIndex>(),
    );
  }

  @override
  void write(BinaryWriter writer, MainIndex obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.granthId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.isUserSpecific)
      ..writeByte(4)
      ..write(obj.orderNo)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.isDelete)
      ..writeByte(7)
      ..write(obj.createdBy)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt)
      ..writeByte(10)
      ..write(obj.subIndexData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MainIndexAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SubIndexAdapter extends TypeAdapter<SubIndex> {
  @override
  final int typeId = 3;

  @override
  SubIndex read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubIndex(
      id: fields[0] as int?,
      mainIndexId: fields[1] as int?,
      name: fields[2] as String?,
      tags: fields[3] as String?,
      descriptions: (fields[4] as List?)?.cast<DescriptionData>(),
      createdAt: fields[5] as String?,
      updatedAt: fields[6] as String?,
      status: fields[7] as int?,
      isdelete: fields[8] as int?,
      createdBy: fields[9] as int?,
      isFavourite: fields[10] as int?,
      pdfUrl: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SubIndex obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.mainIndexId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.tags)
      ..writeByte(4)
      ..write(obj.descriptions)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.isdelete)
      ..writeByte(9)
      ..write(obj.createdBy)
      ..writeByte(10)
      ..write(obj.isFavourite)
      ..writeByte(11)
      ..write(obj.pdfUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubIndexAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DescriptionDataAdapter extends TypeAdapter<DescriptionData> {
  @override
  final int typeId = 4;

  @override
  DescriptionData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DescriptionData(
      id: fields[0] as int?,
      SubIndexDataId: fields[1] as int?,
      title: fields[2] as String?,
      description: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DescriptionData obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.SubIndexDataId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DescriptionDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
