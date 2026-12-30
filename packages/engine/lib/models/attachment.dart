/// A file somebody put on a row in Firefly III, without its contents.
class Attachment {
  const Attachment({
    required this.id,
    required this.ownerType,
    required this.ownerId,
    required this.filename,
    this.title,
    this.notes,
    this.size = 0,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] as Map<String, dynamic>? ?? const {};
    return Attachment(
      id: '${json['id']}',
      ownerType: attrs['attachable_type'] as String? ?? '',
      ownerId: '${attrs['attachable_id'] ?? ''}',
      filename: attrs['filename'] as String? ?? '',
      title: attrs['title'] as String?,
      notes: attrs['notes'] as String?,
      size: int.tryParse('${attrs['size'] ?? 0}') ?? 0,
    );
  }

  /// Reads back what [toRow] wrote.
  factory Attachment.fromRow(Map<String, Object?> row) => Attachment(
    id: '${row['id']}',
    ownerType: row['attachable_type'] as String? ?? '',
    ownerId: '${row['attachable_id'] ?? ''}',
    filename: row['name'] as String? ?? '',
    title: row['title'] as String?,
    notes: row['notes'] as String?,
    size: (row['size'] as num?)?.toInt() ?? 0,
  );

  final String id;

  /// What it sits on, as Firefly names it: `TransactionJournal`, `Account`,
  /// `Bill`, `Budget`, `Category`, `PiggyBank` or `Tag`.
  final String ownerType;
  final String ownerId;
  final String filename;
  final String? title;
  final String? notes;

  /// In bytes.
  final int size;

  Map<String, Object?> toRow() => {
    'id': id,
    'name': filename,
    'attachable_type': ownerType,
    'attachable_id': ownerId,
    'title': title,
    'notes': notes,
    'size': size,
  };

  Attachment movedTo(String ownerId) => Attachment(
    id: id,
    ownerType: ownerType,
    ownerId: ownerId,
    filename: filename,
    title: title,
    notes: notes,
    size: size,
  );
}
