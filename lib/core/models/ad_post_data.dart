import 'dart:io';

class AdPostData {
  // Step 1: Category
  String? category;
  String? categoryBn;

  // Step 2: Location
  String? divisionId;
  String? divisionName;
  String? divisionBnName;
  String? districtId;
  String? districtName;
  String? districtBnName;
  String? upazilaId;
  String? upazilaName;
  String? upazilaBnName;
  String? areaDetails;

  // Step 3: Property Details
  int? bedrooms;
  int? bathrooms;
  int? size; // in square feet
  List<String> amenities = [];

  // Step 4: Images & Pricing
  List<File> imageFiles = [];
  List<String> uploadedImageUrls = [];
  int? price;
  String? title;
  String? description;

  // User info (from Firebase Auth)
  String? userId;
  String? userPhone;

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userPhone': userPhone,
      'title': title,
      'description': description,
      'price': price,
      'location': {
        'area': areaDetails ?? upazilaBnName,
        'upazila': upazilaBnName,
        'district': districtBnName,
        'division': divisionBnName,
      },
      'propertyType': category,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'size': size,
      'images': uploadedImageUrls,
    };
  }

  bool get isCategorySelected => category != null;
  bool get isLocationSelected => districtId != null;
  bool get isDetailsComplete => bedrooms != null && bathrooms != null;
  bool get isPricingComplete => price != null && title != null && imageFiles.isNotEmpty;
}

class AdCategory {
  final String id;
  final String name;
  final String bnName;
  final String icon;

  const AdCategory({
    required this.id,
    required this.name,
    required this.bnName,
    required this.icon,
  });

  static const List<AdCategory> categories = [
    AdCategory(id: 'family', name: 'Family', bnName: 'ফ্যামিলি', icon: 'family'),
    AdCategory(id: 'bachelor', name: 'Bachelor', bnName: 'ব্যাচেলর', icon: 'bachelor'),
    AdCategory(id: 'sublet', name: 'Sublet', bnName: 'সাবলেট', icon: 'sublet'),
    AdCategory(id: 'hostel', name: 'Hostel', bnName: 'হোস্টেল', icon: 'hostel'),
    AdCategory(id: 'shop', name: 'Shop', bnName: 'দোকান', icon: 'shop'),
    AdCategory(id: 'office', name: 'Office', bnName: 'অফিস', icon: 'office'),
  ];
}
