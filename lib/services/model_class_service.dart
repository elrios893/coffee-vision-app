import 'dart:io';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';

class ClassifierService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/coffee_model.tflite');
      _labels = await _loadLabels();
    } catch (e) {
      // Error loading model
    }
  }

  Future<List<String>> _loadLabels() async {
    final labelData = await rootBundle.loadString('assets/labels.txt');
    return labelData.split('\n').where((label) => label.isNotEmpty).toList();
  }

  Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    if (_interpreter == null) {
      await loadModel();
    }

    // Preprocesar imagen
    final imageBytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(imageBytes);
    
    if (image == null) return {'error': 'No se pudo procesar la imagen'};

    // Redimensionar (ajusta según tu modelo)
    img.Image resizedImage = img.copyResize(image, width: 224, height: 224);
    
    // Convertir a tensor
    var input = _imageToByteListFloat32(resizedImage);
    var output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    // Ejecutar inferencia
    _interpreter!.run(input, output);

    // Obtener resultado
    final results = output[0];
    final maxIndex = results.indexOf(results.reduce((a, b) => a > b ? a : b));

    return {
      'label': _labels[maxIndex],
      'confidence': results[maxIndex],
      'allResults': Map.fromIterables(_labels, results),
    };
  }

  List<List<List<List<double>>>> _imageToByteListFloat32(img.Image image) {
    var convertedBytes = List.generate(
      1,
      (i) => List.generate(
        224,
        (j) => List.generate(
          224,
          (k) {
            final pixel = image.getPixel(k, j);
            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    );
    return convertedBytes;
  }

  void dispose() {
    _interpreter?.close();
  }
}