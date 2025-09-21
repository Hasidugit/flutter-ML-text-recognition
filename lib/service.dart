import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  /// Upload image (base64) and recognized text to Firebase Firestore
  Future<void> uploadToFirebase({
    required String imagePath,
    required String recognizedText,
  }) async {
    if (imagePath.isEmpty || recognizedText.isEmpty) {
      throw Exception("No image or recognized text to upload");
    }

    try {
      // Convert image to base64
      final bytes = File(imagePath).readAsBytesSync();
      final base64Image = base64Encode(bytes);

      final userId = FirebaseAuth.instance.currentUser?.uid ?? "guest";

      await FirebaseFirestore.instance.collection("text_recognitions").add({
        "userId": userId,
        "recognizedText": recognizedText,
        "imageBase64": base64Image,
        "timestamp": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception("Upload failed: $e");
    }
  }
}
