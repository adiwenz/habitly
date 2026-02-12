import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int color;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  bool isArchived;

  @HiveField(5)
  int targetCount;

  @HiveField(6)
  int order;

  Habit({
    required this.id,
    required this.name,
    required this.color,
    required this.createdAt,
    this.isArchived = false,
    this.targetCount = 1,
    this.order = 0,
  });
}

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 0;

  @override
  Habit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Habit(
      id: fields[0] as String,
      name: fields[1] as String,
      color: fields[2] as int,
      createdAt: fields[3] as DateTime,
      isArchived: fields[4] as bool? ?? false,
      targetCount: fields[5] as int? ?? 1,
      order: fields[6] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.color)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.isArchived)
      ..writeByte(5)
      ..write(obj.targetCount)
      ..writeByte(6)
      ..write(obj.order);
  }
}
