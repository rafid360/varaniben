class Ad {
  final String id;
  final String userId;
  final String? userPhone;
  final String title;
  final String? description;
  final int price;
  final AdLocation location;
  final String propertyType;
  final int? bedrooms;
  final int? bathrooms;
  final int? size;
  final List<String> images;
  final DateTime createdAt;
  final bool isActive;

  Ad({
    required this.id,
    required this.userId,
    this.userPhone,
    required this.title,
    this.description,
    required this.price,
    required this.location,
    required this.propertyType,
    this.bedrooms,
    this.bathrooms,
    this.size,
    required this.images,
    required this.createdAt,
    this.isActive = true,
  });

  factory Ad.fromJson(Map<String, dynamic> json) {
    return Ad(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      userPhone: json['userPhone'],
      title: json['title'] ?? '',
      description: json['description'],
      price: json['price'] ?? 0,
      location: AdLocation.fromJson(json['location'] ?? {}),
      propertyType: json['propertyType'] ?? '',
      bedrooms: json['bedrooms'],
      bathrooms: json['bathrooms'],
      size: json['size'],
      images: List<String>.from(json['images'] ?? []),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      isActive: json['isActive'] ?? true,
    );
  }

  String get propertyTypeBn {
    switch (propertyType) {
      case 'family':
        return 'ফ্যামিলি';
      case 'bachelor':
        return 'ব্যাচেলর';
      case 'sublet':
        return 'সাবলেট';
      case 'hostel':
        return 'হোস্টেল';
      case 'shop':
        return 'দোকান';
      case 'office':
        return 'অফিস';
      default:
        return propertyType;
    }
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months মাস আগে';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} দিন আগে';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ঘন্টা আগে';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} মিনিট আগে';
    } else {
      return 'এইমাত্র';
    }
  }
}

class AdLocation {
  final String? area;
  final String? upazila;
  final String? district;
  final String? division;

  AdLocation({
    this.area,
    this.upazila,
    this.district,
    this.division,
  });

  factory AdLocation.fromJson(Map<String, dynamic> json) {
    return AdLocation(
      area: json['area'],
      upazila: json['upazila'],
      district: json['district'],
      division: json['division'],
    );
  }

  String get displayText {
    final parts = <String>[];
    if (area != null && area!.isNotEmpty) parts.add(area!);
    if (district != null && district!.isNotEmpty) parts.add(district!);
    return parts.isEmpty ? 'অজানা' : parts.join(', ');
  }

  String get shortText {
    return area ?? district ?? upazila ?? division ?? 'অজানা';
  }
}
