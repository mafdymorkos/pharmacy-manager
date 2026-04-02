class PharmacyModel {
  final String id;
  final String name;
  final String? address;
  final String? phone;
  final DateTime createdAt;

  PharmacyModel({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    required this.createdAt,
  });

  // From Supabase (JSON → Object)
  factory PharmacyModel.fromJson(Map<String, dynamic> json) {
    return PharmacyModel(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      phone: json['phone'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // To Supabase (Object → JSON)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'phone': phone,
    };
  }
}
