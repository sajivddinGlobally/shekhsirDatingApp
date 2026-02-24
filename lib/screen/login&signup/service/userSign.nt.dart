import 'dart:convert';

import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:shekhdate/config/api.base.dart';
import 'package:shekhdate/screen/login&signup/model/sginUpuser.model.dart';


class UserSignupService {
  static Future<Map<String, dynamic>> createUser(UserModel user) async {
    final response = await http.post(
      Uri.parse("${baseUrl}/users/create"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "uuid": user.uuid,
        "email_address": user.emailAddress,
        "fullName": user.fullName,
        "profilePicture": user.profilePicture,
        "age": user.age,
        "gender": user.gender,
        "password": user.password,
        "sexual_orientation": user.sexualOrientation,
        "location_city": user.locationCity,
        "location_state": user.locationState,
        "firstPrompt": user.firstPrompt,
        "secondPrompt": user.secondPrompt,
        "thirdPrompt": user.thirdPrompt,
        "interests": user.interests,
        "qualities": user.qualities,
      }),
    );

    return jsonDecode(response.body);
  }
}
class UserNotifier extends StateNotifier<UserModel> {
  UserNotifier() : super(UserModel.empty());

  /// Reset / Delete user
  void clearUser() {
    state = UserModel.empty();
  }

  void updateUuid(String value) {
    state = state.copyWith(uuid: value);
  }

  void updateEmail(String value) {
    state = state.copyWith(emailAddress: value);
  }

  void updateFullName(String value) {
    state = state.copyWith(fullName: value);
  }

  void updateProfilePicture(List<String> value) {
    state = state.copyWith(profilePicture: value);
  }

  void updateAge(String value) {
    state = state.copyWith(age: value);
  }

  void updateGender(String value) {
    state = state.copyWith(gender: value);
  }

  void updatePassword(String value) {
    state = state.copyWith(password: value);
  }

  void updateSexualOrientation(String value) {
    state = state.copyWith(sexualOrientation: value);
  }

  void updateLocationCity(String value) {
    state = state.copyWith(locationCity: value);
  }

  void updateLocationState(String value) {
    state = state.copyWith(locationState: value);
  }

  void updateInterests(List<String> value) {
    state = state.copyWith(interests: value);
  }

  void updateQualities(List<String> value) {
    state = state.copyWith(qualities: value);
  }

  void updateFirstPrompt(String value) {
    state = state.copyWith(firstPrompt: value);
  }

  void updateSecondPrompt(String value) {
    state = state.copyWith(secondPrompt: value);
  }

  void updateThirdPrompt(String value) {
    state = state.copyWith(thirdPrompt: value);
  }
}

final userProvider =
    StateNotifierProvider<UserNotifier, UserModel>(
  (ref) => UserNotifier(),
);