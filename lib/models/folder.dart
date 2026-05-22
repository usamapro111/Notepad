import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'folder.g.dart';

@HiveType(typeId: 1)
class Folder extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? parentId;

  @HiveField(3)
  int colorValue;

  @HiveField(4)
  int iconCodePoint;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  int sortOrder;

  Folder({
    String? id,
    required this.name,
    this.parentId,
    this.colorValue = 0xFF6C63FF,
    this.iconCodePoint = 0xe2c7, // folder icon
    DateTime? createdAt,
    this.sortOrder = 0,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  Folder copyWith({
    String? name,
    String? parentId,
    int? colorValue,
    int? iconCodePoint,
    int? sortOrder,
  }) {
    return Folder(
      id: id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      createdAt: createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
