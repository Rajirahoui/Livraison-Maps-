// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stop_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StopModelAdapter extends TypeAdapter<StopModel> {
  @override
  final int typeId = 0;

  @override
  StopModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }
    return StopModel(
      id: fields[0] as String,
      address: fields[1] as String,
      latitude: fields[2] as double,
      longitude: fields[3] as double,
      customerName: fields[4] as String?,
      customerPhone: fields[5] as String?,
      notes: fields[6] as String?,
      packageInfo: fields[7] as String?,
      orderIndex: fields[8] as int,
      priority: fields[9] as StopPriority,
      status: fields[10] as StopStatus,
      serviceDurationMinutes: fields[11] as int,
      timeWindowStart: fields[12] as String?,
      timeWindowEnd: fields[13] as String?,
      estimatedArrival: fields[14] as DateTime?,
      distanceFromPreviousKm: fields[15] as double?,
      durationFromPreviousMinutes: fields[16] as int?,
      completedAt: fields[17] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, StopModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.address)
      ..writeByte(2)
      ..write(obj.latitude)
      ..writeByte(3)
      ..write(obj.longitude)
      ..writeByte(4)
      ..write(obj.customerName)
      ..writeByte(5)
      ..write(obj.customerPhone)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.packageInfo)
      ..writeByte(8)
      ..write(obj.orderIndex)
      ..writeByte(9)
      ..write(obj.priority)
      ..writeByte(10)
      ..write(obj.status)
      ..writeByte(11)
      ..write(obj.serviceDurationMinutes)
      ..writeByte(12)
      ..write(obj.timeWindowStart)
      ..writeByte(13)
      ..write(obj.timeWindowEnd)
      ..writeByte(14)
      ..write(obj.estimatedArrival)
      ..writeByte(15)
      ..write(obj.distanceFromPreviousKm)
      ..writeByte(16)
      ..write(obj.durationFromPreviousMinutes)
      ..writeByte(17)
      ..write(obj.completedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StopModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StopPriorityAdapter extends TypeAdapter<StopPriority> {
  @override
  final int typeId = 1;

  @override
  StopPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return StopPriority.low;
      case 1:
        return StopPriority.medium;
      case 2:
        return StopPriority.high;
      case 3:
        return StopPriority.urgent;
      default:
        return StopPriority.medium;
    }
  }

  @override
  void write(BinaryWriter writer, StopPriority obj) {
    switch (obj) {
      case StopPriority.low:
        writer.writeByte(0);
        break;
      case StopPriority.medium:
        writer.writeByte(1);
        break;
      case StopPriority.high:
        writer.writeByte(2);
        break;
      case StopPriority.urgent:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StopPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StopStatusAdapter extends TypeAdapter<StopStatus> {
  @override
  final int typeId = 2;

  @override
  StopStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return StopStatus.pending;
      case 1:
        return StopStatus.inProgress;
      case 2:
        return StopStatus.completed;
      case 3:
        return StopStatus.skipped;
      case 4:
        return StopStatus.failed;
      default:
        return StopStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, StopStatus obj) {
    switch (obj) {
      case StopStatus.pending:
        writer.writeByte(0);
        break;
      case StopStatus.inProgress:
        writer.writeByte(1);
        break;
      case StopStatus.completed:
        writer.writeByte(2);
        break;
      case StopStatus.skipped:
        writer.writeByte(3);
        break;
      case StopStatus.failed:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StopStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
