import 'package:flutter/material.dart';

import 'camera_service.dart';
import 'hidden_camera.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameraService = CameraService();
  await cameraService.initializeCamera();
  await cameraService.initializeDatabase();

  runApp(MyApp(cameraService: cameraService));
}

class MyApp extends StatelessWidget {
  final CameraService cameraService;
  const MyApp({super.key, required this.cameraService});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hidden Camera App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: HomeScreen(cameraService: cameraService),
    );
  }
}
