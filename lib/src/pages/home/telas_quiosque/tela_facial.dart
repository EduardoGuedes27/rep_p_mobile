import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class CameraApp extends StatefulWidget {
  const CameraApp({super.key});

  @override
  State<CameraApp> createState() => _CameraAppState();
}

class _CameraAppState extends State<CameraApp> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  bool _isTakingPhoto = false;
  File? _photoFile;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(frontCamera, ResolutionPreset.medium);
      _initializeControllerFuture = _controller!.initialize();

      if (mounted) setState(() {});
    } catch (e) {
      print('Erro ao inicializar câmera: $e');
    }
  }

  Future<void> _tirarFoto() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    setState(() => _isTakingPhoto = true);

    await Future.delayed(const Duration(seconds: 3));

    try {
      await _initializeControllerFuture;
      final foto = await _controller!.takePicture();

      final directory = await getTemporaryDirectory();
      final imagePath = path.join(directory.path, '${DateTime.now()}.jpg');
      final savedImage = await File(foto.path).copy(imagePath);

      setState(() {
        _photoFile = savedImage;
        _isTakingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📸 Foto capturada com sucesso!')),
      );
    } catch (e) {
      print('Erro ao tirar foto: $e');
      setState(() => _isTakingPhoto = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initializeControllerFuture == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Câmera Frontal')),
      body: FutureBuilder(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Stack(
                    alignment: AlignmentGeometry.center,
                    children: [
                      Container(
                        height: MediaQuery.sizeOf(context).height * 0.4,
                        width: MediaQuery.sizeOf(context).width * 0.5,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CameraPreview(_controller!),
                        ),
                      ),
                      _isTakingPhoto
                          ? FaceCircleMask(
                              width: MediaQuery.sizeOf(context).width * 0.5,
                              height: MediaQuery.sizeOf(context).height * 0.4,
                              circleRadius:
                                  MediaQuery.sizeOf(context).width * 0.15,
                            )
                          : SizedBox(),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Botão para tirar foto
                ElevatedButton.icon(
                  onPressed: _isTakingPhoto ? null : _tirarFoto,
                  icon: const Icon(Icons.camera_alt),
                  label: _isTakingPhoto
                      ? const Text("Capturando em 2s...")
                      : const Text("Tirar Foto"),
                ),

                const SizedBox(height: 20),

                // Mostra a miniatura da foto tirada
                if (_photoFile != null)
                  Column(
                    children: [
                      const Text("Última foto:"),
                      const SizedBox(height: 10),
                      Image.file(
                        _photoFile!,
                        height: 120,
                      ),
                    ],
                  ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}

class FaceCircleMask extends StatelessWidget {
  final double width;
  final double height;
  final double circleRadius;
  final Color overlayColor;

  const FaceCircleMask({
    super.key,
    required this.width,
    required this.height,
    required this.circleRadius,
    this.overlayColor =
        const Color.fromARGB(180, 255, 255, 255), // branco com transparência
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _FaceCircleMaskPainter(
        circleRadius: circleRadius,
        overlayColor: overlayColor,
      ),
    );
  }
}

class _FaceCircleMaskPainter extends CustomPainter {
  final double circleRadius;
  final Color overlayColor;

  _FaceCircleMaskPainter({
    required this.circleRadius,
    required this.overlayColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final paint = Paint();
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.saveLayer(rect, paint);

    final overlayPaint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    canvas.drawRect(rect, overlayPaint);

    final clearPaint = Paint()..blendMode = BlendMode.clear; // limpa essa área

    canvas.drawCircle(center, circleRadius, clearPaint);

    canvas.restore();

    final ovalRect = Rect.fromCenter(
      center: center,
      width: circleRadius * 2, // largura do oval
      height: circleRadius * 3, // altura do oval
    );
    canvas.drawOval(ovalRect, clearPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawOval(ovalRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
