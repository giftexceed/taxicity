import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';

class DriverAvatarUploader extends StatefulWidget {
  const DriverAvatarUploader({super.key});

  @override
  State<DriverAvatarUploader> createState() => _DriverAvatarUploaderState();
}

class _DriverAvatarUploaderState extends State<DriverAvatarUploader> {
  List<File> _selectedFiles = [];
  bool _isUploading = false;
  double _progress = 0.0;

  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

// Inside your state class
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final List<XFile>? images = await _picker.pickMultiImage();
    if (images != null) {
      setState(() {
        _selectedFiles = images.map((xfile) => File(xfile.path)).toList();
      });
    }
  }

  Future<void> _uploadToFirebase() async {
    if (_selectedFiles.isEmpty) return;

    setState(() {
      _isUploading = true;
      _progress = 0.0;
    });

    int uploadedCount = 0;

    for (final file in _selectedFiles) {
      try {
        // Generate a unique filename
        String fileId = _uuid.v4();
        Reference ref = _storage.ref().child('driverAvatars/$fileId.jpg');

        // Upload file
        UploadTask uploadTask = ref.putFile(file);
        await uploadTask;

        // Get download URL
        String downloadUrl = await ref.getDownloadURL();

        // Add Firestore document
        await _firestore.collection('driverAvatars').add({
          'imageUrl': downloadUrl,
          'createdAt': FieldValue.serverTimestamp(),
        });

        uploadedCount++;
        setState(() {
          _progress = uploadedCount / _selectedFiles.length;
        });
      } catch (e) {
        debugPrint('Error uploading file: $e');
      }
    }

    setState(() {
      _isUploading = false;
      _selectedFiles.clear();
      _progress = 0.0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Uploaded $uploadedCount images successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green,
      body: Column(
        children: [
          SizedBox(
            height: 200,
          ),
          ElevatedButton(
            onPressed: _pickImages,
            child: const Text('Pick Images'),
          ),
          const SizedBox(height: 10),
          if (_selectedFiles.isNotEmpty)
            ElevatedButton(
              onPressed: _isUploading ? null : _uploadToFirebase,
              child: _isUploading
                  ? Text(
                      'Uploading... ${(_progress * 100).toStringAsFixed(0)}%')
                  : const Text('Upload to Firebase'),
            ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, crossAxisSpacing: 4, mainAxisSpacing: 4),
              itemCount: _selectedFiles.length,
              itemBuilder: (context, index) {
                return Image.file(_selectedFiles[index], fit: BoxFit.cover);
              },
            ),
          ),
        ],
      ),
    );
  }
}
