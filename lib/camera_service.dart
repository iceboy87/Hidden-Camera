import 'dart:io';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class CameraService {
  late List<CameraDescription> _cameras;
  late CameraController _controller;
  late Database _database;
  int _currentCameraIndex = 0; // 0 - Back, 1 - Front
  bool _isInitialized = false;

  Future<void> initializeCamera() async {
    _cameras = await availableCameras();
    await _startCamera(_cameras[_currentCameraIndex]);
  }

  Future<void> _startCamera(CameraDescription camera) async {
    _controller = CameraController(camera, ResolutionPreset.medium);
    await _controller.initialize();
    _isInitialized = true;
  }

  Future<void> switchCamera() async {
    if (_cameras.length > 1) {
      _currentCameraIndex = (_currentCameraIndex + 1) % _cameras.length;
      await _controller.dispose(); // Dispose the old controller
      await _startCamera(_cameras[_currentCameraIndex]);
    }
  }

  Future<String?> captureImage() async {
    if (!_isInitialized) return null;

    final directory = await getApplicationDocumentsDirectory();
    final imagePath = '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      final XFile imageFile = await _controller.takePicture();
      File(imageFile.path).copy(imagePath);
      return imagePath;
    } catch (e) {
      return null;
    }
  }

  Future<void> initializeDatabase() async {
    final dbPath = await getDatabasesPath();
    _database = await openDatabase(
      join(dbPath, 'images.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE images(id INTEGER PRIMARY KEY, path TEXT)',
        );
      },
      version: 1,
    );
  }

  Future<void> saveImagePath(String path) async {
    await _database.insert('images', {'path': path});
  }

  Future<List<String>> getSavedImages() async {
    final List<Map<String, dynamic>> maps = await _database.query('images');
    return List<String>.from(maps.map((map) => map['path']));
  }
}
