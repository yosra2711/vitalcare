// Définit les 3 rôles possibles dans l'application
enum UserRole {
  admin,
  specialist,    // Médecin Spécialiste
  anesthetist,   // Médecin Anesthésiste
}

class UserModel {
  final String id;           // UID 
  final String firstName;    // Prénom
  final String lastName;     // Nom
  final String email;
  final UserRole role;       // admin / specialist / anesthetist
  final bool isApproved;     // Approuvé par l'admin ?
  final bool isBlocked;      // Bloqué après 3 tentatives ?
  final int loginAttempts;   // Nombre de tentatives échouées
  final DateTime createdAt;  // Date d'inscription

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.isApproved = false,  // Par défaut : pas encore approuvé
    this.isBlocked = false,   // Par défaut : pas bloqué
    this.loginAttempts = 0,   // Par défaut : 0 tentatives
    required this.createdAt,
  });

  // Convertit un document Firestore → UserModel (pour lire)
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.specialist,
      ),
      isApproved: map['isApproved'] ?? false,
      isBlocked: map['isBlocked'] ?? false,
      loginAttempts: map['loginAttempts'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  // Convertit UserModel → Map (pour sauvegarder dans Firestore)
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'role': role.name,         // stocke "admin", "specialist", etc.
      'isApproved': isApproved,
      'isBlocked': isBlocked,
      'loginAttempts': loginAttempts,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}