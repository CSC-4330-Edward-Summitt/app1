class JournalEntry {
  final String id;
  final String accountId;
  final String name;
  final DateTime timestamp;
  final String imagePath;

  JournalEntry({
    required this.id,
    required this.accountId,
    required this.name,
    required this.timestamp,
    required this.imagePath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'accountId': accountId,
    'name': name,
    'timestamp': timestamp.toIso8601String(),
    'imagePath': imagePath,
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    accountId: json['accountId'] as String,
    name: json['name'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    imagePath: json['imagePath'] as String,
  );
}
