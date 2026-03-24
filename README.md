# CoffeeVision App

Aplicacion movil desarrollada con Flutter para detectar enfermedades comunes del cafe a partir de imagenes de hojas usando un modelo TensorFlow Lite.

Este proyecto fue creado como practica academica y portafolio estudiantil.

## Contexto del proyecto

CoffeeVision fue pensado para personas del campo que tienen cafetales y un movil, pero que no siempre cuentan con buena conexion a internet.

Por eso, la aplicacion prioriza funcionamiento local: el modelo de IA esta embebido en la app y es ligero, para que la prediccion principal pueda ejecutarse en el dispositivo sin depender del servidor.

## Objetivo

- Capturar o seleccionar una imagen de hoja de cafe.
- Ejecutar una prediccion local en el dispositivo (on-device ML).
- Mostrar informacion de la enfermedad detectada.
- Guardar historial local de predicciones.
- Permitir contribuciones anonimas para mejorar el proyecto y construir mejores datasets (Supabase).

## Enfoque tecnico para conectividad limitada

- Modelo embebido y ligero (`.tflite`) para inferencia local.
- Respuesta rapida sin depender de internet para el flujo principal.
- Registro local de historial para no perder datos en campo.
- Sincronizacion de contribuciones cuando hay conectividad disponible.

## Tecnologias utilizadas

- Flutter (Dart)
- TensorFlow Lite (`tflite_flutter`)
- Procesamiento de imagen (`image`)
- Base de datos local SQLite (`sqflite`)
- Backend y Storage en Supabase (`supabase_flutter`)
- Camara y galeria (`image_picker`)

## Caracteristicas principales

- Clasificacion de imagenes de hojas de cafe con modelo `.tflite`.
- Vista de resultado con porcentaje de confianza.
- Pantalla de detalle con informacion agronomica de enfermedades.
- Historial de predicciones guardado localmente.
- Flujo de contribucion comunitaria con subida de imagen y metadata a Supabase.
- Arquitectura preparada para trabajar en escenarios rurales con internet intermitente.

## Contribuciones y bucket de Supabase

El bucket de Supabase no solo guarda imagenes: tambien representa una fuente de datos para mejorar el modelo en futuras versiones.

Flujo general:

1. El usuario realiza una prediccion local.
2. Si desea, envia una contribucion anonima (imagen + etiqueta predicha + feedback del usuario).
3. La app sube la imagen al bucket `coffee-images` y guarda metadata en la tabla `contributions`.
4. Ese conjunto de datos puede revisarse, limpiarse y usarse para reentrenar el modelo con mas ejemplos reales del campo.

Con esto se busca un ciclo de mejora continua:

- Mas contribuciones de usuarios.
- Mejor dataset de entrenamiento.
- Mejor precision del modelo en contextos reales.

## Estructura del proyecto

```
lib/
	main.dart
	models/
	screens/
	services/
assets/
	coffee_model.tflite
	labels.txt
	images/
	icon/
```

## Requisitos

- Flutter SDK 3.x
- Dart SDK 3.x
- Android Studio o VS Code
- Dispositivo Android/iOS o emulador

## Configuracion local

1. Clona el repositorio.
2. Instala dependencias:

```bash
flutter pub get
```

3. Configura Supabase (tabla y bucket):

- Ejecuta [supabase_setup.sql](supabase_setup.sql) en el SQL Editor de Supabase.
- Sigue la guia de [SUPABASE_STORAGE_SETUP.md](SUPABASE_STORAGE_SETUP.md) para politicas de Storage.

Nota sobre el bucket:

- Bucket esperado por la app: `coffee-images`.
- Este bucket almacena las imagenes que luego pueden servir para curacion de datos y reentrenamiento del modelo.

4. Ejecuta la app pasando las variables de Supabase por compilacion:

```bash
flutter run --dart-define=SUPABASE_URL=TU_SUPABASE_URL --dart-define=SUPABASE_ANON_KEY=TU_SUPABASE_ANON_KEY
```

Ejemplo PowerShell (Windows):

```powershell
flutter run --dart-define="SUPABASE_URL=https://tu-proyecto.supabase.co" --dart-define="SUPABASE_ANON_KEY=tu_anon_key"
```

Nota:
- No incluyas claves reales en el codigo ni en commits.
- `SUPABASE_ANON_KEY` es publica, pero igual debe manejarse fuera del repositorio para evitar abuso de cuota.

## Build de release (ejemplo Android)

```bash
flutter build apk --release --dart-define=SUPABASE_URL=TU_SUPABASE_URL --dart-define=SUPABASE_ANON_KEY=TU_SUPABASE_ANON_KEY
```

## Capturas o demo

Puedes agregar aqui:

- GIF corto del flujo (captura -> prediccion -> detalle).
- Capturas de pantalla de Home, Resultado e Historial.

## Estado del proyecto

Proyecto en desarrollo academico. Funcional para demostracion de:

- Integracion de IA en app movil
- Manejo de almacenamiento local y remoto
- Flujo de contribucion de datos
- Diseño orientado a uso en campo con conectividad limitada

## Consideraciones

- La prediccion es orientativa y no reemplaza diagnostico profesional.
- Para decisiones agronomicas, consultar a un especialista.

## Autor

Juan Pablo Rios Ortiz

