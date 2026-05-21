class Address {
  final String id;
  final String title; // e.g., Home, Work
  final String addressLine;
  final String city;
  final String postalCode;
  final bool isDefault;

  Address({
    required this.id,
    required this.title,
    required this.addressLine,
    required this.city,
    required this.postalCode,
    this.isDefault = false,
  });

  factory Address.fromFirestore(Map<String, dynamic> data, String id) {
    return Address(
      id: id,
      title: data['title'] ?? '',
      addressLine: data['addressLine'] ?? '',
      city: data['city'] ?? '',
      postalCode: data['postalCode'] ?? '',
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'addressLine': addressLine,
      'city': city,
      'postalCode': postalCode,
      'isDefault': isDefault,
    };
  }

  Address copyWith({
    String? id,
    String? title,
    String? addressLine,
    String? city,
    String? postalCode,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      title: title ?? this.title,
      addressLine: addressLine ?? this.addressLine,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
