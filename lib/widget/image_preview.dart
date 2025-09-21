// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:io';

import 'package:flutter/material.dart';

class ImagePreview extends StatelessWidget {
  final String? imagePath;
  const ImagePreview({super.key, this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black12,
        border: Border(bottom: BorderSide(color: Colors.black12, width: 1)),
      ),
      child: imagePath != null
          ? Image.file(File(imagePath!), fit: BoxFit.contain)
          : const Center(
              child: Icon(Icons.image, size: 80, color: Colors.black26),
            ),
    );
  }
}
