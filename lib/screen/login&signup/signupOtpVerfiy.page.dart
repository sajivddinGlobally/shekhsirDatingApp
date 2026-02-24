import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:pinput/pinput.dart';
import 'package:shekhdate/config/api.base.dart';
import 'package:shekhdate/screen/login&signup/profileDetails.page.dart';
import 'package:shekhdate/screen/login&signup/service/userSign.nt.dart';

class OtpSignupVerfication extends ConsumerStatefulWidget {
  final String mobile;

  const OtpSignupVerfication({Key? key, required this.mobile})
    : super(key: key);

  @override
  ConsumerState<OtpSignupVerfication> createState() =>
      _OtpSignupVerficationState();
}

class _OtpSignupVerficationState extends ConsumerState<OtpSignupVerfication> {
  final TextEditingController _pinController = TextEditingController();
  late Timer _timer;
  int _seconds = 60;
  bool isVerifying = false;

  final Color themeColor = const Color(0xFFEA4C5E);

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    _seconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds == 0) {
        timer.cancel();
      } else {
        setState(() {
          _seconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pinController.dispose();
    super.dispose();
  }

  /// 🔔 Toast
  void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: themeColor,
      textColor: Colors.white,
      gravity: ToastGravity.BOTTOM,
      fontSize: 14,
    );
  }

  /// 🔐 VERIFY OTP API
  Future<void> verifyOtpApi(String otp) async {
    if (isVerifying) return;

    setState(() => isVerifying = true);

    try {
      final response = await http.post(
        Uri.parse("${baseUrl}/signup/verify"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"mobile": widget.mobile, "otp": otp}),
      );

      final data = jsonDecode(response.body);
      print("VERIFY OTP 👉 $data");

      if (response.statusCode == 200 && data['success'] == true) {
        final notifier = ref.read(userProvider.notifier);
        notifier.updateEmail(widget.mobile);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ProfileDetailsPage()),
        );
      } else {
        showToast(data['message'] ?? "Invalid OTP");
        _pinController.clear();
      }
    } catch (e) {
      showToast("OTP verification failed");
      print("VERIFY ERROR ❌ $e");
    } finally {
      setState(() => isVerifying = false);
    }
  }

  /// 🔢 Keypad input
  void _onKeyPressed(String value) {
    if (value == 'back') {
      if (_pinController.text.isNotEmpty) {
        setState(() {
          _pinController.text = _pinController.text.substring(
            0,
            _pinController.text.length - 1,
          );
        });
      }
    } else if (_pinController.text.length < 4) {
      setState(() {
        _pinController.text += value;
      });

      if (_pinController.text.length == 4) {
        _onOtpComplete(_pinController.text);
      }
    }
  }

  /// ✅ OTP complete → backend verify
  void _onOtpComplete(String otp) async {
    await Future.delayed(const Duration(milliseconds: 300));
    verifyOtpApi(otp);
  }

  /// 🔁 Resend OTP
  Future<void> resendOtp() async {
    try {
      await http.post(
        Uri.parse("${baseUrl}/signup/send"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"mobile": widget.mobile}),
      );
      showToast("OTP resent");
      startTimer();
    } catch (e) {
      showToast("Failed to resend OTP");
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 65,
      height: 65,
      textStyle: GoogleFonts.poppins(
        fontSize: 22,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: themeColor,
        borderRadius: BorderRadius.circular(14),
      ),
    );

    final emptyTheme = defaultPinTheme.copyWith(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
      ),
      textStyle: GoogleFonts.poppins(
        fontSize: 22,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 25),

              /// Back
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: themeColor,
                      size: 18,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 50),

              /// Timer
              Text(
                "00:${_seconds.toString().padLeft(2, '0')}",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Type the verification code\nwe’ve sent you",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: Colors.black.withOpacity(0.7),
                ),
              ),

              const SizedBox(height: 40),

              /// OTP boxes
              IgnorePointer(
                child: Pinput(
                  controller: _pinController,
                  length: 4,
                  defaultPinTheme: emptyTheme,
                  focusedPinTheme: defaultPinTheme,
                  submittedPinTheme: defaultPinTheme,
                  showCursor: false,
                  separatorBuilder: (_) => const SizedBox(width: 16),
                ),
              ),

              const SizedBox(height: 40),

              /// Keypad
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildKeypadRow(['1', '2', '3']),
                    _buildKeypadRow(['4', '5', '6']),
                    _buildKeypadRow(['7', '8', '9']),
                    _buildKeypadRow(['', '0', 'back']),
                  ],
                ),
              ),

              /// Resend
              TextButton(
                onPressed: _seconds == 0 ? resendOtp : null,
                child: Text(
                  "Send again",
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: themeColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: keys.map((key) {
          if (key == '') return const SizedBox(width: 70);

          if (key == 'back') {
            return _buildKey(
              icon: Icons.backspace_outlined,
              onTap: () => _onKeyPressed('back'),
            );
          }

          return _buildKey(label: key, onTap: () => _onKeyPressed(key));
        }).toList(),
      ),
    );
  }

  Widget _buildKey({
    String? label,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: onTap,
      child: Container(
        width: 70,
        height: 70,
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, size: 26, color: Colors.black)
            : Text(
                label!,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }
}
