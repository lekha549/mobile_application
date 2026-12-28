import '../../domain/entities/supplier.dart';

class SupplierModel extends Supplier {
  const SupplierModel({
    required super.id,
    required super.name,
    super.contactPerson,
    super.phone,
    super.email,
    super.address,
    super.leadTimeDays,
    super.notes,
    required super.createdAt,
  });

  factory SupplierModel.fromEntity(Supplier entity) {
    return SupplierModel(
      id: entity.id,
      name: entity.name,
      contactPerson: entity.contactPerson,
      phone: entity.phone,
      email: entity.email,
      address: entity.address,
      leadTimeDays: entity.leadTimeDays,
      notes: entity.notes,
      createdAt: entity.createdAt,
    );
  }

  factory SupplierModel.fromMap(Map<String, dynamic> map) {
    return SupplierModel(
      id: map['id'] as String,
      name: map['name'] as String,
      contactPerson: (map['contact_person'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      leadTimeDays: (map['lead_time_days'] as num?)?.toInt() ?? 3,
      notes: (map['notes'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'contact_person': contactPerson,
      'phone': phone,
      'email': email,
      'address': address,
      'lead_time_days': leadTimeDays,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
