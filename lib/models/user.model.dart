class UserModel {
  final String? id;

  final String email, firstname, lastname, gender;

  UserModel({
    required this.id,
    required this.email,
    required this.firstname,
    required this.lastname,
    required this.gender,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    email: map["email"],
    firstname: map["firstname"],
    lastname: map["lastname"],
    id: map["id"],
    gender: map["gender"],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'email': email,
    'firstname': firstname,
    'lastname': lastname,
    'gender': gender,
  };
}
