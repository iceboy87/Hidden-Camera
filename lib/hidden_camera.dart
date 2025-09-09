import 'dart:io';
import 'package:flutter/material.dart';
import 'camera_service.dart';


class HomeScreen extends StatefulWidget {
  final CameraService cameraService;
  const HomeScreen({super.key, required this.cameraService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> imagePaths = [];

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async  {
    final images = await widget.cameraService.getSavedImages();
    setState(() {
      imagePaths = images;
    });
  }

  Future<void> _captureAndStoreImage() async {
    final imagePath = await widget.cameraService.captureImage();
    if (imagePath != null) {
      await widget.cameraService.saveImagePath(imagePath);
      _loadImages();
    }
  }

  Future<void> _switchCamera() async {
    await widget.cameraService.switchCamera();
    setState(() {}); // Refresh UI after switching
  }

  void _openGallery() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GalleryScreen(imagePaths: imagePaths),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hidden Camera'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: _switchCamera, // Switch camera button
          ),
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: _openGallery, // Open gallery
          ),
        ],
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: _captureAndStoreImage,
          child: const Text('Capture Image'),
        ),
      ),
    );
  }
}

class GalleryScreen extends StatelessWidget {
  final List<String> imagePaths;
  const GalleryScreen({super.key, required this.imagePaths});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Captured Images')),
      body: imagePaths.isEmpty
          ? const Center(child: Text('No images found'))
          : GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: imagePaths.length,
        itemBuilder: (context, index) {
          return Image.file(File(imagePaths[index]), fit: BoxFit.cover);
        },
      ),
    );
  }
}
