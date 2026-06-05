import '../../domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.email,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id:    json['id']    as int,
      name:  json['name']  as String,
      email: json['email'] as String,
    );
  }

  factory ProfileModel.fromEntity(Profile profile) {
    return ProfileModel(
      id:    profile.id,
      name:  profile.name,
      email: profile.email,
    );
  }

  Map<String, dynamic> toJson() => {
        'id':    id,
        'name':  name,
        'email': email,
      };
}
