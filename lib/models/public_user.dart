import 'dart:convert';

class PublicUser {
  final String id;
  final String name;
  final String placeOfBirth;
  final DateTime dateOfBirth;
  final String address;
  final DateTime createdAt;

  PublicUser({
    required this.id,
    required this.name,
    required this.placeOfBirth,
    required this.dateOfBirth,
    required this.address,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'placeOfBirth': placeOfBirth,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'address': address,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PublicUser.fromMap(Map<String, dynamic> map) {
    return PublicUser(
      id: map['id'] as String,
      name: map['name'] as String,
      placeOfBirth: map['placeOfBirth'] as String,
      dateOfBirth: DateTime.parse(map['dateOfBirth'] as String),
      address: map['address'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory PublicUser.fromJson(String source) =>
      PublicUser.fromMap(json.decode(source) as Map<String, dynamic>);
}

