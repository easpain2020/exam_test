import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String email;
  final String name;
  final String alias;
  final String address;
  final String dni;
  final String profilePictureUrl;

  UserProfile({
    required this.uid,
    required this.email,
    this.name = '',
    this.alias = '',
    this.address = '',
    this.dni = '',
    this.profilePictureUrl = '',
  });

  // Factory constructor to create a UserProfile from a Firestore DocumentSnapshot
  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      alias: data['alias'] ?? '',
      address: data['address'] ?? '',
      dni: data['dni'] ?? '',
      profilePictureUrl: data['profilePictureUrl'] ?? '',
    );
  }

  // Method to convert UserProfile to a Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'alias': alias,
      'address': address,
      'dni': dni,
      'profilePictureUrl': profilePictureUrl,
    };
  }

  // Helper method to create a new UserProfile with updated values
  UserProfile copyWith({
    String? uid,
    String? email,
    String? name,
    String? alias,
    String? address,
    String? dni,
    String? profilePictureUrl,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      alias: alias ?? this.alias,
      address: address ?? this.address,
      dni: dni ?? this.dni,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
    );
  }
}
