// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 3;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      themeMode: fields[0] as int? ?? 0,
      accentColorValue: fields[1] as int? ?? 0xFF6C63FF,
      fontFamily: fields[2] as String? ?? 'Poppins',
      isGridView: fields[3] as bool? ?? true,
      isCompactMode: fields[4] as bool? ?? false,
      defaultNoteColor: fields[5] as int? ?? 0x00000000,
      autoSaveEnabled: fields[6] as bool? ?? true,
      sortBy: fields[7] as int? ?? 0,
      sortAscending: fields[8] as bool? ?? false,
      fontSize: fields[9] as double? ?? 16.0,
      spellCheckEnabled: fields[10] as bool? ?? true,
      markdownEnabled: fields[11] as bool? ?? false,
      vaultPin: fields[12] as String?,
      biometricEnabled: fields[13] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.themeMode)
      ..writeByte(1)
      ..write(obj.accentColorValue)
      ..writeByte(2)
      ..write(obj.fontFamily)
      ..writeByte(3)
      ..write(obj.isGridView)
      ..writeByte(4)
      ..write(obj.isCompactMode)
      ..writeByte(5)
      ..write(obj.defaultNoteColor)
      ..writeByte(6)
      ..write(obj.autoSaveEnabled)
      ..writeByte(7)
      ..write(obj.sortBy)
      ..writeByte(8)
      ..write(obj.sortAscending)
      ..writeByte(9)
      ..write(obj.fontSize)
      ..writeByte(10)
      ..write(obj.spellCheckEnabled)
      ..writeByte(11)
      ..write(obj.markdownEnabled)
      ..writeByte(12)
      ..write(obj.vaultPin)
      ..writeByte(13)
      ..write(obj.biometricEnabled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
