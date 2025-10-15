class Fingerprint {
  final String id;
  final String name;
  final DateTime createdAt;
  final bool isActive;

  Fingerprint({
    required this.id,
    required this.name,
    required this.createdAt,
    this.isActive = true,
  });

  factory Fingerprint.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'] ?? json['fingerId'] ?? json['finger_id'] ?? json['index'];
    final String parsedId = rawId != null ? rawId.toString() : '';

    final String parsedName = (json['name'] ?? json['label'] ?? json['username'] ?? json['user'] ?? json['title'] ?? '').toString();

    DateTime parsedCreatedAt = DateTime.now();
    final dynamic createdAtRaw = json['createdAt'] ?? json['created_at'] ?? json['timestamp'] ?? json['time'];
    if (createdAtRaw is String) {
      try {
        parsedCreatedAt = DateTime.parse(createdAtRaw);
      } catch (_) {}
    } else if (createdAtRaw is int) {
      // Heuristic: treat as ms if large, else seconds
      if (createdAtRaw > 1000000000000) {
        parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(createdAtRaw);
      } else if (createdAtRaw > 1000000000) {
        parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(createdAtRaw * 1000);
      }
    }

    final dynamic activeRaw = json['isActive'] ?? json['active'] ?? json['enabled'];
    final bool parsedActive = activeRaw is bool
        ? activeRaw
        : (activeRaw is num ? activeRaw != 0 : (activeRaw is String ? activeRaw.toLowerCase() == 'true' : true));

    return Fingerprint(
      id: parsedId,
      name: parsedName,
      createdAt: parsedCreatedAt,
      isActive: parsedActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  Fingerprint copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Fingerprint(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
