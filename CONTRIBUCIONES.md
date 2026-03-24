# Sistema de Contribuciones Comunitarias - CoffeeVision

## 📋 Descripción

El sistema de contribuciones comunitarias permite a los usuarios (campesinos y productores de café) contribuir con sus propias imágenes y retroalimentación para mejorar el modelo de detección de enfermedades.

## 🎯 Objetivo

Crear una base de datos colaborativa que permita:
- Recopilar imágenes reales de enfermedades del café
- Obtener retroalimentación sobre la precisión del modelo
- Mejorar y reentrenar el modelo con datos del mundo real
- Construcción comunitaria de conocimiento

## 🏗️ Arquitectura

### Dual Database System

1. **Base de Datos Local (SQLite)**
   - Tabla: `predictions` - Historial personal de predicciones
   - Tabla: `contributions` - Cola de contribuciones pendientes
   - Funciona offline
   - Almacenamiento personal y privado

2. **Base de Datos en la Nube (Supabase)**
   - Tabla: `contributions` - Contribuciones compartidas de toda la comunidad
   - Bucket: `coffee-images` - Almacenamiento de imágenes (1GB gratis)
   - Sincronización automática cuando hay internet
   - Datos anónimos y públicos

### Flujo de Datos

```
Usuario toma foto → Predicción → Contribuir → 
  ↓
  ├─ Guardar en SQLite local (siempre)
  ↓
  ├─ ¿Hay internet?
  │   ├─ Sí → Subir a Supabase → Marcar como "uploaded"
  │   └─ No → Queda en cola local
  ↓
  └─ Próxima vez con internet → Sincronizar pendientes
```

## 💾 Estructura de Datos

### Modelo CommunityContribution

```dart
{
  id: String,              // Timestamp único
  imagePath: String,       // Ruta local de la imagen
  prediction: String,      // Enfermedad predicha
  confidence: double,      // Confianza del modelo (0-1)
  userFeedback: String,    // 'correct' | 'incorrect' | 'unsure'
  userComment: String?,    // Comentario opcional del usuario
  timestamp: DateTime,     // Fecha y hora de la contribución
  location: String?,       // Ubicación GPS (futuro)
  uploaded: bool          // Estado de sincronización
}
```

### Tabla Supabase

```sql
CREATE TABLE contributions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  image_url TEXT NOT NULL,           -- URL pública de la imagen
  prediction TEXT NOT NULL,
  confidence REAL NOT NULL,
  user_feedback TEXT NOT NULL,       -- 'correct' | 'incorrect' | 'unsure'
  user_comment TEXT,
  location TEXT,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

## 🔧 Configuración

### Credenciales Supabase

- **URL**: `https://ojrklqfssgxynxhqdbih.supabase.co`
- **Anon Key**: Almacenada en `lib/services/supabase_service.dart`
- **Bucket**: `coffee-images` (público, 1GB)

### Dependencias

```yaml
dependencies:
  supabase_flutter: ^2.5.0      # Cliente de Supabase
  connectivity_plus: ^5.0.2      # Detección de conectividad
  sqflite: ^2.3.0                # Base de datos local
```

## 🚀 Uso

### Para el Usuario

1. Tomar foto de hoja de café
2. Ver predicción del modelo
3. Presionar botón **"Contribuir al Proyecto"**
4. Seleccionar si la predicción fue:
   - ✅ Correcta
   - ❌ Incorrecta
   - ❓ No estoy seguro/a
5. (Opcional) Agregar comentario
6. Enviar

### Estados de Contribución

- **Con Internet**: Se sube inmediatamente a Supabase
- **Sin Internet**: Se guarda localmente y se sincroniza después
- **Sincronización**: Automática al recuperar conexión

## 📊 Estadísticas (Futuro)

El servicio incluye método para obtener estadísticas:

```dart
Map<String, dynamic> stats = await SupabaseService.getContributionStats();
// {
//   'total': 1543,
//   'correct': 1120,
//   'incorrect': 312,
//   'unsure': 111
// }
```

Esto permitirá crear un dashboard para:
- Ver total de contribuciones
- Calcular precisión del modelo
- Identificar áreas de mejora

## 🔐 Privacidad y Seguridad

- ✅ Contribuciones **anónimas** (sin autenticación)
- ✅ No se recopila información personal
- ✅ Ubicación GPS opcional (actualmente no implementada)
- ✅ Bucket público solo para lectura/escritura de imágenes
- ✅ Base de datos local encriptada por el sistema

## 🔄 Métodos del Servicio

### SupabaseService

```dart
// Inicializar Supabase (llamar en main.dart)
await SupabaseService.initialize();

// Verificar conectividad
bool online = await SupabaseService.isOnline();

// Subir contribución
bool success = await SupabaseService.uploadContribution(
  imagePath: '/path/to/image.jpg',
  prediction: 'Roya',
  confidence: 0.95,
  userFeedback: 'correct',
  userComment: 'La predicción fue acertada',
  location: null,
);

// Sincronizar pendientes
int synced = await SupabaseService.syncPendingContributions(pendingList);

// Obtener estadísticas
Map<String, dynamic>? stats = await SupabaseService.getContributionStats();
```

### DatabaseService

```dart
// Insertar contribución local
await db.insertContribution(contribution);

// Obtener pendientes (no subidas)
List<CommunityContribution> pending = await db.getPendingContributions();

// Marcar como subida
await db.markContributionAsUploaded(contributionId);

// Obtener todas las contribuciones
List<CommunityContribution> all = await db.getAllContributions();

// Contar pendientes
int count = await db.getPendingContributionCount();
```

## 🧪 Testing

Para probar la funcionalidad:

1. **Modo Offline**: Activar modo avión y hacer contribuciones
2. **Modo Online**: Desactivar modo avión y verificar sincronización
3. **Verificar en Supabase**: 
   - Storage → coffee-images (ver imágenes)
   - Table Editor → contributions (ver metadata)

## 📝 Próximos Pasos

- [ ] Agregar captura de ubicación GPS (con permiso del usuario)
- [ ] Dashboard de estadísticas en la app
- [ ] Exportar datos para reentrenamiento del modelo
- [ ] Sistema de validación por múltiples usuarios
- [ ] Categorización de imágenes por calidad
- [ ] Notificaciones cuando se alcancen hitos de contribuciones

## 🤝 Beneficios para la Comunidad

1. **Mejora del Modelo**: Más datos = mejor precisión
2. **Conocimiento Local**: Captura variaciones regionales
3. **Validación Cruzada**: Múltiples usuarios confirman predicciones
4. **Ciencia Ciudadana**: Campesinos contribuyen a la investigación
5. **Datos Abiertos**: Base de datos pública para investigación

## ⚠️ Limitaciones

- Free Tier Supabase: 1GB storage, 2GB transfer/mes
- Sincronización requiere internet
- Sin autenticación = sin control de spam (por ahora)
- Imágenes públicas (considerar privacidad)

## 📚 Referencias

- [Supabase Documentation](https://supabase.com/docs)
- [Connectivity Plus](https://pub.dev/packages/connectivity_plus)
- [SQLite Flutter](https://pub.dev/packages/sqflite)
