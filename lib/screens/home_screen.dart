import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:coffe_vision_app/services/model_class_service.dart';
import 'package:coffe_vision_app/services/database_service.dart';
import 'package:coffe_vision_app/services/supabase_service.dart';
import 'package:coffe_vision_app/models/prediction_history.dart';
import 'package:coffe_vision_app/models/community_contribution.dart';
import 'package:coffe_vision_app/screens/history_screen.dart';
import 'package:coffe_vision_app/screens/disease_detail_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final ClassifierService _classifier = ClassifierService();
  final DatabaseService _databaseService = DatabaseService();
  final ImagePicker _picker = ImagePicker();
  File? _image;
  Map<String, dynamic>? _result;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _classifier.loadModel();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = null;
        _loading = true;
      });
      await _classifyImage();
    }
  }

  Future<void> _classifyImage() async {
    if (_image == null) return;
    final result = await _classifier.classifyImage(_image!);
    setState(() {
      _result = result;
      _loading = false;
    });

    // Save prediction to database
    if (result['label'] != null && result['confidence'] != null) {
      await _savePredictionToDatabase(result['label'], result['confidence']);
    }
  }

  Future<void> _savePredictionToDatabase(String label, double confidence) async {
    try {
      // Copy image to app's documents directory
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'prediction_$timestamp.jpg';
      final String newPath = path.join(appDocDir.path, 'images', fileName);

      // Create images directory if it doesn't exist
      final Directory imagesDir = Directory(path.join(appDocDir.path, 'images'));
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      // Copy image
      final File newImage = await _image!.copy(newPath);

      // Save to database
      final prediction = PredictionHistory(
        imagePath: newImage.path,
        prediction: label,
        confidence: confidence,
        timestamp: DateTime.now(),
      );

      await _databaseService.insertPrediction(prediction);
    } catch (e) {
      // Error saving prediction
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.brown.shade800, Colors.brown.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: Row(
            children: [
              // Logo
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.asset(
                  'assets/icon/logo_coffevision.png',
                  height: 40,
                  width: 40,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 12),
              // Título
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'CoffeeVision',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'Detector de Enfermedades',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton.icon(
                icon: const Icon(Icons.history, color: Colors.white, size: 20),
                label: const Text(
                  'Historial',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HistoryScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header con logo grande
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.brown.shade50, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.brown.shade200,
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/icon/logo_coffevision.png',
                      height: 80,
                      width: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Bienvenido a CoffeeVision',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Captura una imagen de la hoja de café para empezar',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.brown.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (_image != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_image!, height: 300, fit: BoxFit.cover),
                    ),
                    SizedBox(height: 20),
                  ],
                  if (_loading)
                    CircularProgressIndicator()
                  else if (_result != null) ...[
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                      children: [
                        Text(
                          'Resultado:',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Text(
                          _result!['label'] ?? 'Sin resultado',
                          style: TextStyle(fontSize: 24, color: Colors.brown, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Confianza: ${(_result!['confidence'] * 100).toStringAsFixed(2)}%',
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DiseaseDetailScreen(
                                  diseaseName: _result!['label'] ?? '',
                                ),
                              ),
                            );
                          },
                          icon: Icon(Icons.info_outline, color: Colors.white),
                          label: Text('Ver Detalles', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.brown[700],
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                        SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _showContributionDialog,
                          icon: Icon(Icons.upload, color: Colors.white),
                          label: Text('Contribuir al Proyecto', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[700],
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
                  SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: Icon(Icons.camera),
                        label: Text('Cámara', style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: Icon(Icons.photo_library),
                        label: Text('Galería', style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _image = null;
                            _result = null;
                          });
                        },
                        icon: Icon(Icons.refresh),
                        label: Text('Reiniciar', style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                      ),
                    ],
                  ),
                  SizedBox(height: 30),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.brown.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.brown.shade200),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.tips_and_updates, color: Colors.brown, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Consejos para mejores resultados',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.brown.shade800,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        _buildTipItem(Icons.wb_sunny, 'Toma la foto en un lugar con buena iluminación'),
                        _buildTipItem(Icons.center_focus_strong, 'Asegúrate de que la hoja esté enfocada y visible'),
                        _buildTipItem(Icons.highlight_off, 'Evita sombras o reflejos en la imagen'),
                        SizedBox(height: 16),
                        // Ejemplos visuales
                        Text(
                          'Ejemplos de buenas fotos:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.brown.shade700,
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      'assets/images/cercosphora.png',
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Ejemplo: Cercospora',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      'assets/images/ROYAA.jpg',
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Ejemplo: Roya',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange.shade300, width: 1),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Importante: Esta predicción es solo una guía. Consulta a un experto agrónomo para un diagnóstico definitivo.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.orange.shade900,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mostrar diálogo de contribución
  void _showContributionDialog() {
    if (_image == null || _result == null) return;

    String? selectedFeedback;
    final TextEditingController commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.volunteer_activism, color: Colors.green[700]),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Contribuir al Proyecto',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tu contribución ayudará a mejorar el modelo de detección. ¿La predicción fue correcta?',
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Predicción: ${_result!['label']}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 16),
                    Text(
                      '¿Es correcta esta predicción?',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    RadioListTile<String>(
                      title: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Text('Correcta'),
                        ],
                      ),
                      value: 'correct',
                      groupValue: selectedFeedback,
                      onChanged: (value) {
                        setState(() {
                          selectedFeedback = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    RadioListTile<String>(
                      title: Row(
                        children: [
                          Icon(Icons.cancel, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Incorrecta'),
                        ],
                      ),
                      value: 'incorrect',
                      groupValue: selectedFeedback,
                      onChanged: (value) {
                        setState(() {
                          selectedFeedback = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    RadioListTile<String>(
                      title: Row(
                        children: [
                          Icon(Icons.help_outline, color: Colors.orange, size: 20),
                          SizedBox(width: 8),
                          Text('No estoy seguro/a'),
                        ],
                      ),
                      value: 'unsure',
                      groupValue: selectedFeedback,
                      onChanged: (value) {
                        setState(() {
                          selectedFeedback = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Comentario adicional (opcional):',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Ej: La enfermedad real es...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue[700], size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tu contribución es anónima y ayudará a mejorar el modelo.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('Cancelar'),
                ),
                ElevatedButton.icon(
                  onPressed: selectedFeedback == null
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          _saveContribution(
                            selectedFeedback!,
                            commentController.text.trim().isEmpty
                                ? null
                                : commentController.text.trim(),
                          );
                        },
                  icon: Icon(Icons.send, color: Colors.white, size: 18),
                  label: Text('Enviar', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    disabledBackgroundColor: Colors.grey,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Guardar contribución
  Future<void> _saveContribution(String feedback, String? comment) async {
    if (_image == null || _result == null) return;

    try {
      // Crear contribución
      final contribution = CommunityContribution(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imagePath: _image!.path,
        prediction: _result!['label'],
        confidence: _result!['confidence'],
        userFeedback: feedback,
        userComment: comment,
        timestamp: DateTime.now(),
        location: null,
        uploaded: false,
      );

      // Guardar en base de datos local
      await _databaseService.insertContribution(contribution);

      // Intentar subir a Supabase
      var uploadResult = await SupabaseService.uploadContribution(
        imagePath: contribution.imagePath,
        prediction: contribution.prediction,
        confidence: contribution.confidence,
        userFeedback: contribution.userFeedback,
        userComment: contribution.userComment,
        location: contribution.location,
      );

      // Si se subió exitosamente, marcar como subida
      if (uploadResult.success) {
        await _databaseService.markContributionAsUploaded(contribution.id);
      }

      // Mostrar mensaje de confirmación
      if (mounted) {
        String message;
        Color backgroundColor;
        IconData icon;

        if (uploadResult.success) {
          message = '¡Gracias por tu contribución! Se ha enviado exitosamente.';
          backgroundColor = Colors.green[700]!;
          icon = Icons.cloud_done;
        } else if (uploadResult.errorType == 'connectivity') {
          message = 'Sin conexión. Se enviará cuando haya internet.';
          backgroundColor = Colors.orange[700]!;
          icon = Icons.cloud_off;
        } else {
          // Mostrar error específico para storage o database
          message = 'Error: ${uploadResult.errorMessage ?? "Desconocido"}. Guardado localmente.';
          backgroundColor = Colors.red[700]!;
          icon = Icons.error_outline;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(icon, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: backgroundColor,
            duration: Duration(seconds: uploadResult.success ? 3 : 5),
            action: uploadResult.errorType != null && uploadResult.errorType != 'connectivity'
                ? SnackBarAction(
                    label: 'Ver detalles',
                    textColor: Colors.white,
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Detalles del Error'),
                          content: Text('Tipo: ${uploadResult.errorType}\n\n${uploadResult.errorMessage}'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : null,
          ),
        );
      }

      // Intentar sincronizar contribuciones pendientes si hay conexión
      if (uploadResult.success) {
        _syncPendingContributions();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar contribución: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Sincronizar contribuciones pendientes
  Future<void> _syncPendingContributions() async {
    try {
      final pending = await _databaseService.getPendingContributions();
      if (pending.isEmpty) return;

      final pendingMaps = pending.map((c) => c.toMap()).toList();
      int synced = await SupabaseService.syncPendingContributions(pendingMaps);

      // Marcar las contribuciones sincronizadas
      for (int i = 0; i < synced && i < pending.length; i++) {
        await _databaseService.markContributionAsUploaded(pending[i].id);
      }

      if (synced > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$synced contribución(es) pendiente(s) sincronizada(s)'),
            backgroundColor: Colors.blue[700],
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Error silencioso en sincronización en segundo plano
    }
  }

  Widget _buildTipItem(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.brown.shade600),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.brown.shade700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }
}