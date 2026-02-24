import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:shekhdate/screen/login/otpVerifyLogin.page.dart';
import 'package:shekhdate/screen/login/service/auth_service.dart';

class MobileNumberPageLogin extends StatefulWidget {
  const MobileNumberPageLogin({Key? key}) : super(key: key);

  @override
  State<MobileNumberPageLogin> createState() => _MobileNumberPageLoginState();
}

class _MobileNumberPageLoginState extends State<MobileNumberPageLogin> {
  String fullMobile = ""; // 👉 will contain +91xxxxxxxxxx
  bool isLoading = false;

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

              /// Title
              Text(
                "My mobile",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              /// Subtitle
              Text(
                "Please enter your valid phone number. We will send you a 4-digit code to verify your account.",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.black.withOpacity(0.7),
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 35),

              /// Phone input
              IntlPhoneField(
                initialCountryCode: 'IN',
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
                onChanged: (phone) {
                  // ✅ KEEP + SIGN
                  fullMobile = phone.completeNumber;
                  debugPrint("FULL MOBILE 👉 $fullMobile");
                },
              ),

              const SizedBox(height: 40),

              /// Continue Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA4C5E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (fullMobile.isEmpty) return;

                          try {
                            setState(() => isLoading = true);

                            // 🔥 SEND OTP API
                            await AuthService.sendOtp("${fullMobile}");

                            // 🔥 NAVIGATE TO OTP PAGE
                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => OtpVerificationPageLogin(
                                  mobile: fullMobile,
                                ),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                              ),
                            );
                          } finally {
                            setState(() => isLoading = false);
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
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
