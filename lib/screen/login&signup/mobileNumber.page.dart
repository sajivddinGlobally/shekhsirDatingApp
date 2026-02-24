import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import 'package:http/http.dart' as http;
import 'package:shekhdate/config/api.base.dart';
import 'package:shekhdate/screen/login&signup/signupOtpVerfiy.page.dart';

class MobileNumberPage extends StatefulWidget {
  const MobileNumberPage({Key? key}) : super(key: key);

  @override
  State<MobileNumberPage> createState() => _MobileNumberPageState();
}

class _MobileNumberPageState extends State<MobileNumberPage> {
  bool isLoading = false;
  String phoneNumber = "";
  bool isPhoneValid = false;

  /// 🎨 Theme color
  final Color themeColor = const Color(0xFFEA4C5E);

  /// 🔥 TOAST FUNCTION
  void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: themeColor,
      textColor: Colors.white,
      fontSize: 14,
    );
  }

  /// 📞 PHONE VALIDATION
  bool validatePhoneNumber() {
    if (phoneNumber.isEmpty) {
      showToast("Please enter phone number");
      return false;
    }

    if (!isPhoneValid) {
      showToast("Please enter a valid phone number");
      return false;
    }

    return true;
  }

  /// 🌐 API CALL
  Future<void> checkEmailApi() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${baseUrl}/check-email"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": phoneNumber, // abhi example ke liye phone bhej rahe ho
        }),
      );

      final data = jsonDecode(response.body);
      print("API RESPONSE 👉 $data");

      if (response.statusCode == 200) {
        if (data['exists'] == false) {
          showToast("Phone number already registered. use diffrent number.");
          setState(() {
            isLoading = false;
          });
          return;
        } else {
          showToast("OTP sent to $phoneNumber");
          await sendOtpApi();
        }
      } else {
        showToast("Something went wrong. Try again");
      }
    } catch (e) {
      showToast("Server error. Please try later");
      print("API ERROR ❌ $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> sendOtpApi() async {
    try {
      final response = await http.post(
        Uri.parse("${baseUrl}/signup/send"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"mobile": phoneNumber}),
      );

      final data = jsonDecode(response.body);
      print("SEND OTP 👉 $data");

      if (response.statusCode == 200 && data['success'] == true) {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (_) => OtpSignupVerfication(mobile: phoneNumber),
          ),
        );
      } else {
        showToast("Failed to send OTP");
      }
    } catch (e) {
      showToast("OTP service error");
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 100),

              /// 🏷️ Title
              Text(
                "My mobile",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              /// 📝 Subtitle
              Text(
                "Please enter your valid phone number. We will send you a 4-digit code to verify your account.",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.black.withOpacity(0.7),
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 35),

              /// 📱 Phone Input
              IntlPhoneField(
                initialCountryCode: 'US',
                decoration: InputDecoration(
                  hintText: 'Phone number',
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                /// 🔥 VALIDATION LOGIC
                onChanged: (phone) {
                  phoneNumber = phone.completeNumber;
                  isPhoneValid = phone.number.length >= 10;
                },

                onCountryChanged: (country) {
                  isPhoneValid = false;
                },
              ),

              const SizedBox(height: 40),

              /// 🔘 Continue Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: isLoading
                      ? null
                      : () {
                          if (validatePhoneNumber()) {
                            checkEmailApi();
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          "Continue",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
