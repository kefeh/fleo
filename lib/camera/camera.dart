import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';

class FleoCamera {
  final CameraDescription cameraDescription;
  final ResolutionPreset resolutionPreset;
  final ImageFormatGroup imageFormatGroup;

  CameraController? _cameraController;
  final StreamController<Uint8List> _imageStreamController =
      StreamController<Uint8List>.broadcast();
  Timer? _captureTimer;

  FleoCamera({
    required this.cameraDescription,
    this.resolutionPreset = ResolutionPreset.veryHigh,
    this.imageFormatGroup = ImageFormatGroup.jpeg,
  });

  Stream<Uint8List> get imageStream => _imageStreamController.stream;

  Future<void> initialize() async {
    _cameraController = CameraController(
      cameraDescription,
      resolutionPreset,
      imageFormatGroup: imageFormatGroup,
    );
    await _cameraController!.initialize();
  }

  void startCapture({Duration interval = const Duration(seconds: 1)}) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      throw StateError(
          'CameraController is not initialized. Call initialize() first.');
    }

    _captureTimer = Timer.periodic(interval, (timer) async {
      try {
        final XFile imageFile = await _cameraController!.takePicture();
        final Uint8List imageBytes = await imageFile.readAsBytes();
        _imageStreamController.add(imageBytes);
      } catch (e, st) {
        _imageStreamController.addError(e, st);
      }
    });
  }

  Future<void> stopCapture() async {
    _captureTimer?.cancel();
    _captureTimer = null;
  }

  Future<void> dispose() async {
    await stopCapture();
    if (!_imageStreamController.isClosed) {
      await _imageStreamController.close();
    }
    await _cameraController?.dispose();
    _cameraController = null;
  }
}
