import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'note.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content; // JSON string of Quill Delta

  @HiveField(3)
  String plainText; // Plain text for search

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime modifiedAt;

  @HiveField(6)
  String? folderId;

  @HiveField(7)
  List<String> tagIds;

  @HiveField(8)
  int colorValue; // Color as int

  @HiveField(9)
  bool isPinned;

  @HiveField(10)
  bool isFavorite;

  @HiveField(11)
  bool isArchived;

  @HiveField(12)
  bool isDeleted;

  @HiveField(13)
  bool isLocked;

  @HiveField(14)
  bool isHidden;

  @HiveField(15)
  bool isChecklist;

  @HiveField(16)
  DateTime? deletedAt;

  @HiveField(17)
  DateTime? reminderAt;

  @HiveField(18)
  bool isReminderRecurring;

  @HiveField(19)
  String? recurringType; // daily, weekly, monthly

  @HiveField(20)
  List<String> attachments; // File paths

  @HiveField(21)
  List<String> versionHistory; // JSON strings of previous content

  @HiveField(22)
  String? lockPin;

  @HiveField(23)
  int wordCount;

  @HiveField(24)
  int characterCount;

  Note({
    String? id,
    this.title = '',
    this.content = '',
    this.plainText = '',
    DateTime? createdAt,
    DateTime? modifiedAt,
    this.folderId,
    List<String>? tagIds,
    this.colorValue = 0x00000000,
    this.isPinned = false,
    this.isFavorite = false,
    this.isArchived = false,
    this.isDeleted = false,
    this.isLocked = false,
    this.isHidden = false,
    this.isChecklist = false,
    this.deletedAt,
    this.reminderAt,
    this.isReminderRecurring = false,
    this.recurringType,
    List<String>? attachments,
    List<String>? versionHistory,
    this.lockPin,
    this.wordCount = 0,
    this.characterCount = 0,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        modifiedAt = modifiedAt ?? DateTime.now(),
        tagIds = tagIds ?? [],
        attachments = attachments ?? [],
        versionHistory = versionHistory ?? [];

  Note copyWith({
    String? title,
    String? content,
    String? plainText,
    DateTime? modifiedAt,
    String? folderId,
    List<String>? tagIds,
    int? colorValue,
    bool? isPinned,
    bool? isFavorite,
    bool? isArchived,
    bool? isDeleted,
    bool? isLocked,
    bool? isHidden,
    bool? isChecklist,
    DateTime? deletedAt,
    DateTime? reminderAt,
    bool? isReminderRecurring,
    String? recurringType,
    List<String>? attachments,
    List<String>? versionHistory,
    String? lockPin,
    int? wordCount,
    int? characterCount,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      plainText: plainText ?? this.plainText,
      createdAt: createdAt,
      modifiedAt: modifiedAt ?? DateTime.now(),
      folderId: folderId ?? this.folderId,
      tagIds: tagIds ?? this.tagIds,
      colorValue: colorValue ?? this.colorValue,
      isPinned: isPinned ?? this.isPinned,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
      isLocked: isLocked ?? this.isLocked,
      isHidden: isHidden ?? this.isHidden,
      isChecklist: isChecklist ?? this.isChecklist,
      deletedAt: deletedAt ?? this.deletedAt,
      reminderAt: reminderAt ?? this.reminderAt,
      isReminderRecurring: isReminderRecurring ?? this.isReminderRecurring,
      recurringType: recurringType ?? this.recurringType,
      attachments: attachments ?? this.attachments,
      versionHistory: versionHistory ?? this.versionHistory,
      lockPin: lockPin ?? this.lockPin,
      wordCount: wordCount ?? this.wordCount,
      characterCount: characterCount ?? this.characterCount,
    );
  }

  int get readingTimeMinutes {
    if (wordCount == 0) return 0;
    return (wordCount / 200).ceil();
  }

  String get preview {
    if (plainText.isEmpty) return 'No content';
    return plainText.length > 100 ? '${plainText.substring(0, 100)}...' : plainText;
  }
}
