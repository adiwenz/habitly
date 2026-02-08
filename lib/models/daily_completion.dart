import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class DailyCompletion extends HiveObject {
  @HiveField(0)
  final String dateKey;

  @HiveField(1)
  List<String> completedHabitIds;

  DailyCompletion({
    required this.dateKey,
    required this.completedHabitIds,
  });
}

class DailyCompletionAdapter extends TypeAdapter<DailyCompletion> {
  @override
  final int typeId = 1;

  @override
  DailyCompletion read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyCompletion(
      dateKey: fields[0] as String,
      completedHabitIds: (fields[1] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyCompletion obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.dateKey)
      ..writeByte(1)
      ..write(obj.completedHabitIds);
  }
}
