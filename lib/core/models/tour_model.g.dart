// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tour_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TourModelAdapter extends TypeAdapter<TourModel> {
  @override
  final int typeId = 4;

  @override
  TourModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }
    return TourModel(
      id: fields[0] as String,
      name: fields[1] as String,
      createdAt: fields[2] as DateTime,
      scheduledDate: fields[3] as DateTime?,
      status: fields[4] as TourStatus,
      stops: (fields[5] as List).cast<StopModel>(),
      startLatitude: fields[6] as double?,
      startLongitude: fields[7] as double?,
      startAddress: fields[8] as String?,
      totalDistanceKm: fields[9] as double?,
      totalDurationMinutes: fields[10] as int?,
      isOptimized: fields[11] as bool,
      startedAt: fields[12] as DateTime?,
      completedAt: fields[13] as DateTime?,
      notes: fields[14] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TourModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.scheduledDate)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.stops)
      ..writeByte(6)
      ..write(obj.startLatitude)
      ..writeByte(7)
      ..write(obj.startLongitude)
      ..writeByte(8)
      ..write(obj.startAddress)
      ..writeByte(9)
      ..write(obj.totalDistanceKm)
      ..writeByte(10)
      ..write(obj.totalDurationMinutes)
      ..writeByte(11)
      ..write(obj.isOptimized)
      ..writeByte(12)
      ..write(obj.startedAt)
      ..writeByte(13)
      ..write(obj.completedAt)
      ..writeByte(14)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TourModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TourStatusAdapter extends TypeAdapter<TourStatus> {
  @override
  final int typeId = 3;

  @override
  TourStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TourStatus.draft;
      case 1:
        return TourStatus.optimized;
      case 2:
        return TourStatus.inProgress;
      case 3:
        return TourStatus.completed;
      case 4:
        return TourStatus.archived;
      default:
        return TourStatus.draft;
    }
  }

  @override
  void write(BinaryWriter writer, TourStatus obj) {
    switch (obj) {
      case TourStatus.draft:
        writer.writeByte(0);
        break;
      case TourStatus.optimized:
        writer.writeByte(1);
        break;
      case TourStatus.inProgress:
        writer.writeByte(2);
        break;
      case TourStatus.completed:
        writer.writeByte(3);
        break;
      case TourStatus.archived:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TourStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
