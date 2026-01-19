class AppUser {
  final String id;
  final String phone;
  final String? name;
  final bool isVerified;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.phone,
    this.name,
    this.isVerified = false,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? json['_id'] ?? '',
      phone: json['phone'] ?? '',
      name: json['name'],
      isVerified: json['isVerified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'name': name,
      'isVerified': isVerified,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get displayName {
    if (name != null && name!.isNotEmpty) {
      return name!;
    }
    return phone;
  }

  AppUser copyWith({
    String? id,
    String? phone,
    String? name,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
