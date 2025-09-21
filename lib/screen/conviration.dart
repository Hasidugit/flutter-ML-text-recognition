import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_ml_text_recoganition_dp/service.dart';
import 'package:flutter_application_ml_text_recoganition_dp/widget/image_preview.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  late ImagePicker imagePicker;
  late TextRecognizer textRecognizer;
  String? pickimagePath;
  bool isImagePicked = false;

  String recognizedText = "";
  bool isRecognizing = false;

  /// Process image for text recognition
  void _processImage() async {
    if (pickimagePath == null) {
      return;
    }
    setState(() {
      isRecognizing = true;
      recognizedText = "";
    });

    try {
      final inputImage = InputImage.fromFilePath(pickimagePath!);
      final recognizedTextResult = await textRecognizer.processImage(
        inputImage,
      );

      for (TextBlock block in recognizedTextResult.blocks) {
        for (TextLine line in block.lines) {
          recognizedText += '${line.text}\n';
        }
      }
      print('Recognized text: $recognizedText');
    } catch (e) {
      recognizedText = "Error recognizing text: $e";
    } finally {
      setState(() {
        isRecognizing = false;
      });
    }
  }

  /// Pick image from gallery
  void _pickImage() async {
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        pickimagePath = pickedFile.path;
        isImagePicked = true;
      });
    }
  }

  /// Copy text to clipboard
  void _copyToClipboard() async {
    if (recognizedText.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: recognizedText));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Text copied to clipboard')));
    }
  }

  /// Show image picker bottom sheet
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pick from Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final pickedFile = await imagePicker.pickImage(
                    source: ImageSource.camera,
                  );
                  if (pickedFile != null) {
                    setState(() {
                      pickimagePath = pickedFile.path;
                      isImagePicked = true;
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Cancel'),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    imagePicker = ImagePicker();
    textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Center(
            child: Text(
              'Conversation Tab\nUser ID: ${FirebaseAuth.instance.currentUser?.uid}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),
          ),
          ImagePreview(imagePath: pickimagePath),
          if (isImagePicked)
            ElevatedButton(
              onPressed: isRecognizing
                  ? null
                  : () async {
                      _processImage();
                      await FirebaseService().uploadToFirebase(
                        imagePath: pickimagePath!,
                        recognizedText: recognizedText,
                      );
                    },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Process Image'),
                  if (isRecognizing)
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            )
          else
            ElevatedButton(
              onPressed: _showImagePickerOptions,
              child: const Text('Pick Image'),
            ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Text(
                  'Recognized Text:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                InkWell(
                  onTap: _copyToClipboard,
                  child: const Icon(Icons.copy, color: Colors.black),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (isRecognizing)
            const Center(child: Text('Processing image...'))
          else
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  recognizedText,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
