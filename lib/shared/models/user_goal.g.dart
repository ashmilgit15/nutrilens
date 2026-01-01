// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_goal.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserGoalAdapter extends TypeAdapter<UserGoal> {
  @override
  final int typeId = 7;

  @override
  UserGoal read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserGoal(
      goalType: fields[0] as GoalType,
      targetWeight: fields[1] as double,
      currentWeight: fields[2] as double,
      targetWeeks: fields[3] as int,
      age: fields[4] as int,
      height: fields[5] as double,
      gender: fields[6] as String,
      activityLevel: fields[7] as String,
      createdAt: fields[8] as DateTime,
      updatedAt: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserGoal obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.goalType)
      ..writeByte(1)
      ..write(obj.targetWeight)
      ..writeByte(2)
      ..write(obj.currentWeight)
      ..writeByte(3)
      ..write(obj.targetWeeks)
      ..writeByte(4)
      ..write(obj.age)
      ..writeByte(5)
      ..write(obj.height)
      ..writeByte(6)
      ..write(obj.gender)
      ..writeByte(7)
      ..write(obj.activityLevel)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserGoalAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GoalTypeAdapter extends TypeAdapter<GoalType> {
  @override
  final int typeId = 2;

  @override
  GoalType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return GoalType.loseWeight;
      case 1:
        return GoalType.maintainWeight;
      case 2:
        return GoalType.gainWeight;
      default:
        return GoalType.loseWeight;
    }
  }

  @override
  void write(BinaryWriter writer, GoalType obj) {
    switch (obj) {
      case GoalType.loseWeight:
        writer.writeByte(0);
        break;
      case GoalType.maintainWeight:
        writer.writeByte(1);
        break;
      case GoalType.gainWeight:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
