// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calorie_log.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CalorieLogAdapter extends TypeAdapter<CalorieLog> {
  @override
  final int typeId = 1;

  @override
  CalorieLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CalorieLog(
      foodName: fields[0] as String,
      totalCalories: fields[1] as int,
      timestamp: fields[2] as DateTime,
      imageUrl: fields[3] as String?,
      protein: fields[4] as double,
      carbs: fields[5] as double,
      fat: fields[6] as double,
      analysisNotes: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CalorieLog obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.foodName)
      ..writeByte(1)
      ..write(obj.totalCalories)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.protein)
      ..writeByte(5)
      ..write(obj.carbs)
      ..writeByte(6)
      ..write(obj.fat)
      ..writeByte(7)
      ..write(obj.analysisNotes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalorieLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
