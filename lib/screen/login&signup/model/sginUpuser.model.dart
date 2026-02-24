class UserModel {
  final String uuid;
  final String emailAddress;
  final String fullName;
  final List<String> profilePicture;
  final String age;
  final String gender;
  final String password;
  final String sexualOrientation;
  final String locationCity;
  final String locationState;
  final List<String> interests;
  final List<String> qualities;
  final String firstPrompt;
  final String secondPrompt;
  final String thirdPrompt;

  UserModel({
    required this.uuid,
    required this.emailAddress,
    required this.fullName,
    required this.profilePicture,
    required this.age,
    required this.gender,
    required this.password,
    required this.sexualOrientation,
    required this.locationCity,
    required this.locationState,
    required this.interests,
    required this.qualities,
    required this.firstPrompt,
    required this.secondPrompt,
    required this.thirdPrompt,
  });

  /// Empty user (delete/reset ke liye)
  factory UserModel.empty() {
    return UserModel(
      uuid: '',
      emailAddress: '',
      fullName: '',
      profilePicture: [],
      age: '',
      gender: '',
      password: '',
      sexualOrientation: '',
      locationCity: '',
      locationState: '',
      interests: [],
      qualities: [],
      firstPrompt: '',
      secondPrompt: '',
      thirdPrompt: '',
    );
  }

  /// copyWith (direct update ke liye)
  UserModel copyWith({
    String? uuid,
    String? emailAddress,
    String? fullName,
    List<String>? profilePicture,
    String? age,
    String? gender,
    String? password,
    String? sexualOrientation,
    String? locationCity,
    String? locationState,
    List<String>? interests,
    List<String>? qualities,
    String? firstPrompt,
    String? secondPrompt,
    String? thirdPrompt,
  }) {
    return UserModel(
      uuid: uuid ?? this.uuid,
      emailAddress: emailAddress ?? this.emailAddress,
      fullName: fullName ?? this.fullName,
      profilePicture: profilePicture ?? this.profilePicture,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      password: password ?? this.password,
      sexualOrientation: sexualOrientation ?? this.sexualOrientation,
      locationCity: locationCity ?? this.locationCity,
      locationState: locationState ?? this.locationState,
      interests: interests ?? this.interests,
      qualities: qualities ?? this.qualities,
      firstPrompt: firstPrompt ?? this.firstPrompt,
      secondPrompt: secondPrompt ?? this.secondPrompt,
      thirdPrompt: thirdPrompt ?? this.thirdPrompt,
    );
  }
}
