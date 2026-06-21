import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class FaceLoginPage extends StatefulWidget {
  const FaceLoginPage({super.key});

  @override
  State<FaceLoginPage> createState() => _FaceLoginPageState();
}

class _FaceLoginPageState extends State<FaceLoginPage> {
  CameraController? _cameraController;
  bool _isProcessing = false;
  String _statusMessage = "Arahkan wajah ke kamera";
  bool _isCameraReady = false;

  static const String _dashboardRoute = '/dashboard';

  // Warna tema makanan modern
  static const Color _bgColor = Color(0xFFFFF8F0);
  static const Color _primaryOrange = Color(0xFFFF6B35);

  static const Color _accentGreen = Color(0xFF2D936C);
  static const Color _textDark = Color(0xFF2D2D2D);

  static const Color _cardColor = Color(0xFFFFFFFF);
  static const Color _borderSubtle = Color(0xFFEEE6DD);

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _statusMessage = "Kamera tidak ditemukan.";
          });
        }
        return;
      }

      final CameraDescription frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraReady = true;
        _statusMessage = "Arahkan wajah ke kamera";
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isCameraReady = false;
        _statusMessage = "Gagal membuka kamera: $e";
      });
    }
  }

  Future<void> _captureAndRecognize() async {
    if (_isProcessing) return;

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      setState(() {
        _statusMessage = "Kamera belum siap.";
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = "Memproses wajah...";
    });

    File? tempFile;

    try {
      final XFile photo = await _cameraController!.takePicture();

      final directory = await getTemporaryDirectory();
      final String path =
          '${directory.path}/face_login_${DateTime.now().millisecondsSinceEpoch}.jpg';

      tempFile = await File(photo.path).copy(path);

      final result = await ApiService().recognizeFace(tempFile);

      if (!mounted) return;

      if (result == null) {
        setState(() {
          _isProcessing = false;
          _statusMessage = "❌ Wajah tidak dikenali. Coba lagi.";
        });
        return;
      }

      final faceResult = _parseFaceResult(result);

      if (faceResult == null) {
        setState(() {
          _isProcessing = false;
          _statusMessage = "❌ Wajah tidak dikenali. Coba lagi.";
        });
        return;
      }

      if (faceResult.token == null || faceResult.token!.isEmpty) {
        setState(() {
          _isProcessing = false;
          _statusMessage =
              "Wajah dikenali, tetapi token login tidak diterima dari server.";
        });
        return;
      }

      await _saveFaceLoginSession(
        token: faceResult.token!,
        name: faceResult.name,
      );

      setState(() {
        _statusMessage =
            "✅ Dikenali: ${faceResult.name} (${faceResult.confidence}%)";
      });

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Selamat datang, ${faceResult.name}! 🍽",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: _accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        _dashboardRoute,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _statusMessage = "Error: $e";
      });
    } finally {
      if (tempFile != null && await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  _FaceLoginResult? _parseFaceResult(Map<String, dynamic> result) {
    /*
      Mendukung 2 bentuk response:

      1. Kalau ApiService sudah merapikan data:
      {
        "name": "dosen_andi",
        "confidence": "87.25",
        "token": "xxxxx"
      }

      2. Kalau response masih langsung dari Flask:
      {
        "status": "success",
        "faces": [
          {
            "label": "dosen_andi",
            "confidence": 0.8725
          }
        ],
        "token": "xxxxx"
      }
    */

    if (result['name'] != null) {
      final name = result['name'].toString();
      final confidence = result['confidence']?.toString() ?? "0";
      final token = result['token']?.toString();

      if (name.toLowerCase() == "unknown") {
        return null;
      }

      return _FaceLoginResult(
        name: name,
        confidence: confidence,
        token: token,
      );
    }

    if (result['status'] == 'success' &&
        result['faces'] is List &&
        (result['faces'] as List).isNotEmpty) {
      final face = (result['faces'] as List).first;

      final name = face['label']?.toString() ?? "Unknown";

      if (name.toLowerCase() == "unknown") {
        return null;
      }

      final rawConfidence = face['confidence'];
      String confidenceText = "0";

      if (rawConfidence is num) {
        final value = rawConfidence <= 1
            ? rawConfidence * 100
            : rawConfidence;
        confidenceText = value.toStringAsFixed(2);
      } else if (rawConfidence != null) {
        confidenceText = rawConfidence.toString();
      }

      final token = result['token']?.toString();

      return _FaceLoginResult(
        name: name,
        confidence: confidenceText,
        token: token,
      );
    }

    return null;
  }

  Future<void> _saveFaceLoginSession({
    required String token,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('token', token);
    await prefs.setString('user_name', name);
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('login_method', 'face');
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _borderSubtle, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded, color: _textDark, size: 16),
            ),
            onPressed: _isProcessing ? null : () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          "Face Login",
          style: TextStyle(
            color: _textDark,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // Camera preview
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: _isCameraReady && _cameraController != null
                        ? CameraPreview(_cameraController!)
                        : Center(
                            child: CircularProgressIndicator(
                              color: _primaryOrange,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Status message
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                decoration: BoxDecoration(
                  color: _cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _borderSubtle, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _statusMessage.contains("✅")
                          ? Icons.check_circle_rounded
                          : _statusMessage.contains("❌")
                              ? Icons.error_rounded
                              : Icons.info_outline_rounded,
                      size: 18,
                      color: _statusMessage.contains("✅")
                          ? _accentGreen
                          : _statusMessage.contains("❌")
                              ? const Color(0xFFE84855)
                              : _primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        _statusMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Capture button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: GestureDetector(
                  onTap: (_isProcessing || !_isCameraReady)
                      ? null
                      : _captureAndRecognize,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isProcessing
                            ? [_primaryOrange.withValues(alpha: 0.5), const Color(0xFFFF8F5E).withValues(alpha: 0.5)]
                            : [_primaryOrange, const Color(0xFFFF8F5E)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _isProcessing
                          ? []
                          : [
                              BoxShadow(
                                color: _primaryOrange.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                    child: Center(
                      child: _isProcessing
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.face_rounded, color: Colors.white, size: 22),
                                SizedBox(width: 10),
                                Text(
                                  "Kenali Wajah",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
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

class _FaceLoginResult {
  final String name;
  final String confidence;
  final String? token;

  _FaceLoginResult({
    required this.name,
    required this.confidence,
    required this.token,
  });
}