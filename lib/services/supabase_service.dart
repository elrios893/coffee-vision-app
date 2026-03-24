import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

class UploadResult {
  final bool success;
  final String? errorMessage;
  final String? errorType; // 'connectivity', 'storage', 'database', 'unknown'

  UploadResult({
    required this.success,
    this.errorMessage,
    this.errorType,
  });
}

class SupabaseService {
  static SupabaseClient? _client;
  
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('SupabaseService no ha sido inicializado. Llama a initialize() primero.');
    }
    return _client!;
  }

  // Inicializar Supabase
  static Future<void> initialize() async {
    if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
      throw Exception(
        'Falta configurar SUPABASE_URL y SUPABASE_ANON_KEY con --dart-define.',
      );
    }

    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  // Verificar conectividad a Internet
  static Future<bool> isOnline() async {
    try {
      final ConnectivityResult connectivityResult = await Connectivity().checkConnectivity();
      print('Conectividad detectada: $connectivityResult');
      
      bool hasConnection = connectivityResult != ConnectivityResult.none;
      print('Estado online: $hasConnection');
      return hasConnection;
    } catch (e) {
      print('Error al verificar conectividad: $e');
      // En caso de error, asumir que hay conexión e intentar subir
      return true;
    }
  }

  // Subir imagen a Supabase Storage y metadata a la tabla contributions
  static Future<UploadResult> uploadContribution({
    required String imagePath,
    required String prediction,
    required double confidence,
    required String userFeedback,
    String? userComment,
    String? location,
  }) async {
    try {
      print('Iniciando subida de contribución a Supabase...');

      // 1. Verificar que el archivo existe
      final File imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        print('Error: El archivo de imagen no existe: $imagePath');
        return UploadResult(
          success: false,
          errorMessage: 'El archivo de imagen no existe',
          errorType: 'storage',
        );
      }

      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split(Platform.pathSeparator).last}';
      print('📤 Intentando subir: $fileName');
      
      // 2. Leer el archivo como bytes
      final bytes = await imageFile.readAsBytes();
      print('✓ Archivo leído: ${bytes.length} bytes');
      
      // 3. Intentar subir imagen a Supabase Storage
      try {
        final response = await client.storage
            .from('coffee-images')
            .uploadBinary(
              fileName,
              bytes,
              fileOptions: FileOptions(
                contentType: 'image/jpeg',
                upsert: false,
              ),
            );

        print('✓ Imagen subida exitosamente: $response');
      } catch (storageError) {
        print('❌ ERROR COMPLETO: $storageError');
        print('❌ Tipo: ${storageError.runtimeType}');
        
        String errorMsg = storageError.toString().toLowerCase();
        
        // Verificar si es un error de DNS/conectividad
        if (errorMsg.contains('socketexception') || 
            errorMsg.contains('failed host lookup') ||
            errorMsg.contains('no address associated')) {
          return UploadResult(
            success: false,
            errorMessage: 'Sin conexión a Supabase',
            errorType: 'connectivity',
          );
        }
        
        // Error 403 - problema de permisos
        if (errorMsg.contains('403') || errorMsg.contains('unauthorized') || errorMsg.contains('forbidden')) {
          return UploadResult(
            success: false,
            errorMessage: 'Permisos de Storage incorrectos. El bucket debe ser público y tener políticas correctas.',
            errorType: 'storage',
          );
        }
        
        return UploadResult(
          success: false,
          errorMessage: 'Error Storage: ${storageError.toString()}',
          errorType: 'storage',
        );
      }

      // 4. Obtener URL pública de la imagen
      final String imageUrl = client.storage
          .from('coffee-images')
          .getPublicUrl(fileName);

      print('✓ URL pública: $imageUrl');

      // 5. Guardar metadata en la tabla contributions
      try {
        print('📝 Insertando en BD...');
        
        await client.from('contributions').insert({
          'image_url': imageUrl,
          'prediction': prediction,
          'confidence': confidence,
          'user_feedback': userFeedback,
          'user_comment': userComment,
          'location': location,
          'timestamp': DateTime.now().toIso8601String(),
        });

        print('✅ ¡ÉXITO TOTAL! Contribución completa');
        return UploadResult(success: true);
      } catch (dbError) {
        print('❌ Error BD: $dbError');
        return UploadResult(
          success: false,
          errorMessage: 'Error BD: ${dbError.toString()}',
          errorType: 'database',
        );
      }

    } catch (e, stackTrace) {
      print('❌ Error al subir contribución a Supabase: $e');
      print('Stack trace: $stackTrace');
      return UploadResult(
        success: false,
        errorMessage: 'Error: ${e.toString()}',
        errorType: 'unknown',
      );
    }
  }

  // Sincronizar contribuciones pendientes (que están en la cola local)
  static Future<int> syncPendingContributions(List<Map<String, dynamic>> pendingContributions) async {
    if (!await isOnline()) {
      print('No hay conexión a Internet. No se pueden sincronizar contribuciones.');
      return 0;
    }

    int syncedCount = 0;

    for (var contribution in pendingContributions) {
      UploadResult result = await uploadContribution(
        imagePath: contribution['imagePath'],
        prediction: contribution['prediction'],
        confidence: contribution['confidence'],
        userFeedback: contribution['userFeedback'],
        userComment: contribution['userComment'],
        location: contribution['location'],
      );

      if (result.success) {
        syncedCount++;
      }
    }

    print('$syncedCount de ${pendingContributions.length} contribuciones sincronizadas');
    return syncedCount;
  }

  // Obtener estadísticas de contribuciones (para un futuro dashboard)
  static Future<Map<String, dynamic>?> getContributionStats() async {
    try {
      if (!await isOnline()) {
        return null;
      }

      // Contar total de contribuciones
      final totalResponse = await client
          .from('contributions')
          .select()
          .count();

      // Contar por tipo de feedback
      final correctResponse = await client
          .from('contributions')
          .select()
          .eq('user_feedback', 'correct')
          .count();

      final incorrectResponse = await client
          .from('contributions')
          .select()
          .eq('user_feedback', 'incorrect')
          .count();

      final unsureResponse = await client
          .from('contributions')
          .select()
          .eq('user_feedback', 'unsure')
          .count();

      return {
        'total': totalResponse.count,
        'correct': correctResponse.count,
        'incorrect': incorrectResponse.count,
        'unsure': unsureResponse.count,
      };

    } catch (e) {
      print('Error al obtener estadísticas: $e');
      return null;
    }
  }
}
