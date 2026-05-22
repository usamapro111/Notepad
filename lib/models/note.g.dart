// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 0;

  @override
  Note read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Note(
      id: fields[0] as String?,
      title: fields[1] as String? ?? '',
      content: fields[2] as String? ?? '',
      plainText: fields[3] as String? ?? '',
      createdAt: fields[4] as DateTime?,
      modifiedAt: fields[5] as DateTime?,
      folderId: fields[6] as String?,
      tagIds: (fields[7] as List?)?.cast<String>(),
      colorValue: fields[8] as int? ?? 0x00000000,
      isPinned: fields[9] as bool? ?? false,
      isFavorite: fields[10] as bool? ?? false,
      isArchived: fields[11] as bool? ?? false,
      isDeleted: fields[12] as bool? ?? false,
      isLocked: fields[13] as bool? ?? false,
      isHidden: fields[14] as bool? ?? false,
      isChecklist: fields[15] as bool? ?? false,
      deletedAt: fields[16] as DateTime?,
      reminderAt: fields[17] as DateTime?,
      isReminderRecurring: fields[18] as bool? ?? false,
      recurringType: fields[19] as String?,
      attachments: (fields[20] as List?)?.cast<String>(),
      versionHistory: (fields[21] as List?)?.cast<String>(),
      lockPin: fields[22] as String?,
      wordCount: fields[23] as int? ?? 0,
      characterCount: fields[24] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer
      ..writeByte(25)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.plainText)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.modifiedAt)
      ..writeByte(6)
      ..write(obj.folderId)
      ..writeByte(7)
      ..write(obj.tagIds)
      ..writeByte(8)
      ..write(obj.colorValue)
      ..writeByte(9)
      ..write(obj.isPinned)
      ..writeByte(10)
      ..write(obj.isFavorite)
      ..writeByte(11)
      ..write(obj.isArchived)
      ..writeByte(12)
      ..write(obj.isDeleted)
      ..writeByte(13)
      ..write(obj.isLocked)
      ..writeByte(14)
      ..write(obj.isHidden)
      ..writeByte(15)
      ..write(obj.isChecklist)
      ..writeByte(16)
      ..write(obj.deletedAt)
      ..writeByte(17)
      ..write(obj.reminderAt)
      ..writeByte(18)
      ..write(obj.isReminderRecurring)
      ..writeByte(19)
      ..write(obj.recurringType)
      ..writeByte(20)
      ..write(obj.attachments)
      ..writeByte(21)
      ..write(obj.versionHistory)
      ..writeByte(22)
      ..write(obj.lockPin)
      ..writeByte(23)
      ..write(obj.wordCount)
      ..writeByte(24)
      ..write(obj.characterCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
