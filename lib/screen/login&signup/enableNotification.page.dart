import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shekhdate/screen/home/home.page.dart';
import 'package:shekhdate/screen/login&signup/service/userSign.nt.dart';

import 'package:uuid/uuid.dart';

class EnableNotificationsScreen extends ConsumerStatefulWidget {
  const EnableNotificationsScreen({super.key});

  @override
  ConsumerState<EnableNotificationsScreen> createState() =>
      _EnableNotificationsScreenState();
}

class _EnableNotificationsScreenState
    extends ConsumerState<EnableNotificationsScreen> {
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _initPermissionsAndLocation();
  }

  Future<void> _initPermissionsAndLocation() async {
    await [
      Permission.location,
      Permission.storage,
      Permission.contacts,
    ].request();

    await _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final notifier = ref.read(userProvider.notifier);

        notifier.updateLocationCity(placemarks.first.locality ?? '');
        notifier.updateLocationState(placemarks.first.administrativeArea ?? '');
        notifier.updatePassword("14322005");
        notifier.updateUuid(const Uuid().v4());
      }
    } catch (e) {
      debugPrint("Location error ❌ $e");
    }
  }

  /// 🚀 CREATE USER + SAVE TOKEN
  Future<void> _createUser() async {
    setState(() => isLoading = true);

    try {
      final user = ref.read(userProvider);
      final result = await UserSignupService.createUser(user);

      if (result['access_token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("access_token", result['access_token']);

        // clear state
        ref.read(userProvider.notifier).clearUser();
        /// replace current route and remove all previous routes
        Navigator.pushAndRemoveUntil(
          context,
          CupertinoPageRoute(builder: (_) => const DiscoverScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint("Signup error ❌ $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFFD44C54);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Skip
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Skip",
                    style: GoogleFonts.poppins(
                      color: primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              /// Illustration
              Column(
                children: [
                  const SizedBox(height: 40),
                  Image.asset('assets/onboarding/chat.png', height: 220),
                  const SizedBox(height: 50),
                  Text(
                    "Enable notification’s",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Get push-notification when you get the match\n"
                    "or receive a message.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),

              /// Button
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _createUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "I want to be notified",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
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
