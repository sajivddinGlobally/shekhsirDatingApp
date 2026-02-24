import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shekhdate/config/api.base.dart';
import 'package:shekhdate/screen/login&signup/promt.page.dart';

import 'package:shekhdate/screen/login&signup/searchContactFriends.page.dart';
import 'package:shekhdate/screen/login&signup/service/userSign.nt.dart';

class UploadPhotosPage extends ConsumerStatefulWidget {
  const UploadPhotosPage({Key? key}) : super(key: key);

  @override
  ConsumerState<UploadPhotosPage> createState() => _UploadPhotosPageState();
}

class _UploadPhotosPageState extends ConsumerState<UploadPhotosPage> {
  final List<File?> _images = List.generate(6, (_) => null);
  final List<String> uploadedImageUrls = [];

  final picker = ImagePicker();
  bool isUploading = false;

  final String uploadApi = "${baseUrl}/user/upload-profile";

  /// 📤 PICK IMAGE & UPLOAD
  Future<void> _pickImage(int index) async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _images[index] = File(pickedFile.path);
      });

      await uploadImage(File(pickedFile.path));
    }
  }

  /// 🌐 UPLOAD IMAGE API (ONE BY ONE)
  Future<void> uploadImage(File imageFile) async {
    setState(() => isUploading = true);

    try {
      final request = http.MultipartRequest('POST', Uri.parse(uploadApi));

      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final fileUrl = data['file_url'];

        uploadedImageUrls.add(fileUrl);

        debugPrint("✅ Uploaded: $fileUrl");
      } else {
        debugPrint("❌ Upload failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Upload error: $e");
    } finally {
      setState(() => isUploading = false);
    }
  }

  /// ❌ REMOVE IMAGE
  void _removeImage(int index) {
    setState(() {
      _images[index] = null;
    });
  }

  /// ▶️ CONTINUE
  void onContinue() {
    debugPrint("📸 ALL UPLOADED IMAGE URLS:");
    for (var url in uploadedImageUrls) {
      debugPrint(url);
    }
    if (uploadedImageUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please upload at least one photo to continue."),
        ),
      );
      return;
    }

    if (uploadedImageUrls.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please upload at least three photos to continue."),
        ),
      );
      return;
    }

    ref.read(userProvider.notifier).updateProfilePicture(uploadedImageUrls);

    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => const SearchFriendsScreen()),
    // );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PromptScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Progress
              LinearProgressIndicator(
                value: 0.6,
                color: const Color(0xFFE94057),
                backgroundColor: Colors.grey.shade300,
                minHeight: 5,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(height: 30),

              /// Title
              Text(
                "Show your best self 📸",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),

              Text(
                "Upload up to six of your best photos to make a fantastic first impression.",
                style: GoogleFonts.poppins(fontSize: 14),
              ),
              const SizedBox(height: 25),

              /// GRID
              Expanded(
                child: GridView.builder(
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final imageFile = _images[index];

                    return GestureDetector(
                      onTap: () => _pickImage(index),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.grey.shade100,
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: imageFile != null
                                  ? Image.file(
                                      imageFile,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    )
                                  : const Center(
                                      child: Icon(
                                        Icons.add,
                                        size: 36,
                                        color: Colors.black54,
                                      ),
                                    ),
                            ),
                          ),
                          if (imageFile != null)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: GestureDetector(
                                onTap: () => _removeImage(index),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              /// Uploading indicator
              if (isUploading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFE94057)),
                  ),
                ),

              /// Continue
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE94057),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: onContinue,
                  child: Text(
                    "Continue",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
