# Guía de Solución de Problemas - Contribuciones Supabase

## 🔧 Problema: "Se enviará cuando haya conexión a internet"

Este mensaje aparece aunque tengas internet. Aquí está cómo diagnosticar y resolver:

### Paso 1: Verificar que la tabla `contributions` existe

1. Ve a Supabase Dashboard → tu proyecto
2. Ir a **Table Editor** en el menú lateral
3. Buscar tabla llamada `contributions`
4. Si NO existe, ejecutar el script `supabase_setup.sql`:
   - Ve a **SQL Editor**
   - Copia y pega todo el contenido de `supabase_setup.sql`
   - Click en **Run**

### Paso 2: Verificar que el bucket `coffee-images` existe y tiene permisos

1. Ve a **Storage** en el menú lateral
2. Deberías ver un bucket llamado `coffee-images`
3. Si NO existe, créalo:
   - Click en **New Bucket**
   - Name: `coffee-images`
   - **Public bucket**: ✅ Marcar como público
   - Click en **Create bucket**

### Paso 3: Configurar políticas del bucket `coffee-images`

1. En Storage, click en `coffee-images`
2. Ve a la pestaña **Policies**
3. Deberías tener 2 políticas:

#### Política 1: Permitir subida (INSERT)
```
Name: Permitir subida de imágenes anónimas
Operation: INSERT
Target roles: anon
Policy definition: true
```

Para crear:
- Click en **New Policy**
- Select **Custom** policy
- Name: `Permitir subida de imágenes anónimas`
- Policy Command: `INSERT`
- Target roles: `anon` (seleccionar de la lista)
- En USING expression: `true`
- En WITH CHECK expression: `true`
- Click **Create policy**

#### Política 2: Permitir lectura (SELECT)
```
Name: Permitir lectura pública de imágenes
Operation: SELECT
Target roles: anon, authenticated
Policy definition: true
```

Para crear:
- Click en **New Policy**
- Select **Custom** policy
- Name: `Permitir lectura pública de imágenes`
- Policy Command: `SELECT`
- Target roles: `anon` y `authenticated` (seleccionar ambos)
- En USING expression: `true`
- Click **Create policy**

### Paso 4: Verificar Row Level Security (RLS) de la tabla

1. Ve a **Table Editor** → tabla `contributions`
2. Click en los 3 puntos (...) → **View policies**
3. Deberías ver 2 políticas:
   - `Permitir INSERT anónimo`
   - `Permitir SELECT anónimo`
4. Si no existen, el script SQL las creará

### Paso 5: Probar manualmente desde Supabase

En **SQL Editor**, ejecuta:

```sql
-- Probar INSERT
INSERT INTO contributions (image_url, prediction, confidence, user_feedback)
VALUES ('https://test.com/image.jpg', 'Roya', 0.95, 'correct');

-- Verificar que se insertó
SELECT * FROM contributions ORDER BY timestamp DESC LIMIT 5;
```

Si esto funciona, el problema está en la app, no en Supabase.

### Paso 6: Interpretar los mensajes de error de la app

La nueva versión de la app muestra mensajes específicos:

| Mensaje | Causa | Solución |
|---------|-------|----------|
| "Sin conexión. Se enviará cuando haya internet." | No hay WiFi/datos móviles | Verifica tu conexión |
| "Error en Storage: ..." | Problema al subir imagen al bucket | Revisa permisos del bucket |
| "Error en BD: ..." | Problema al guardar metadata en tabla | Revisa políticas de la tabla |
| "Error: ..." | Error desconocido | Click en "Ver detalles" para más info |

### Paso 7: Revisar credenciales en la app

Verifica que las credenciales en `lib/services/supabase_service.dart` sean correctas:

```dart
url: 'https://ojrklqfssgxynxhqdbih.supabase.co',
anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
```

Puedes obtener estas credenciales en:
- Supabase Dashboard → Settings → API
- URL: Project URL
- anon key: anon public (key pública anónima)

## 🧪 Prueba Rápida

Para probar si todo funciona, ejecuta en SQL Editor:

```sql
-- Verificar tabla
SELECT COUNT(*) FROM contributions;

-- Verificar permisos
SELECT * FROM pg_policies WHERE tablename = 'contributions';

-- Insertar dato de prueba
INSERT INTO contributions (image_url, prediction, confidence, user_feedback, user_comment)
VALUES (
  'https://test.com/test.jpg',
  'Cercospora',
  0.89,
  'correct',
  'Prueba desde SQL'
);

-- Ver datos
SELECT * FROM contributions ORDER BY timestamp DESC LIMIT 5;
```

Si todos los comandos funcionan sin error, Supabase está configurado correctamente.

## 📊 Verificar Bucket desde la app

Puedes probar subir una imagen manualmente:

1. Ve a Storage → `coffee-images`
2. Click en **Upload file**
3. Sube cualquier imagen de prueba
4. Si funciona, el bucket está bien configurado

## 🔍 Mensajes de Error Comunes

### Error: "row-level security policy for table..."
**Causa**: Falta crear las políticas RLS
**Solución**: Ejecutar el script SQL completo

### Error: "new row violates row-level security policy"
**Causa**: Las políticas no permiten INSERT anónimo
**Solución**: Verificar que la política `Permitir INSERT anónimo` tenga `TO anon` y `WITH CHECK (true)`

### Error: "permission denied for table contributions"
**Causa**: No se otorgaron permisos a usuario anónimo
**Solución**: Ejecutar `GRANT INSERT, SELECT ON public.contributions TO anon;`

### Error: "bucket not found"
**Causa**: El bucket `coffee-images` no existe
**Solución**: Crear el bucket en Storage

### Error: "storage/unauthorized"
**Causa**: El bucket no tiene políticas de acceso
**Solución**: Crear las 2 políticas del bucket (INSERT y SELECT)

## ✅ Checklist de Configuración

Marca cada item cuando lo hayas verificado:

- [ ] Tabla `contributions` creada en Table Editor
- [ ] Bucket `coffee-images` creado en Storage
- [ ] Bucket marcado como **Public**
- [ ] 2 políticas creadas en el bucket (INSERT y SELECT)
- [ ] 2 políticas RLS creadas en la tabla (INSERT y SELECT anónimo)
- [ ] RLS habilitado en la tabla contributions
- [ ] Permisos GRANT ejecutados para usuario `anon`
- [ ] Prueba manual de INSERT en SQL Editor exitosa
- [ ] Credenciales correctas en la app (URL y anon key)
- [ ] APK recompilado con la última versión

## 🎯 Después de Configurar

1. Reinstala la APK en el emulador
2. Toma una foto
3. Haz una predicción
4. Click en **"Contribuir al Proyecto"**
5. Selecciona feedback
6. Click en **"Enviar"**
7. Deberías ver: **"¡Gracias por tu contribución! Se ha enviado exitosamente."**
8. Verifica en Supabase → Table Editor → contributions que apareció el registro
9. Verifica en Supabase → Storage → coffee-images que apareció la imagen

## 📞 Información de Diagnóstico

Si el problema persiste, la app ahora muestra:
- Tipo de error específico (connectivity, storage, database, unknown)
- Mensaje de error detallado
- Botón "Ver detalles" para errores técnicos

Esto te ayudará a identificar exactamente qué parte está fallando.
