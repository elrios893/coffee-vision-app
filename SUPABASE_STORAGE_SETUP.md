# 🔧 Configuración Paso a Paso de Supabase Storage

## Error 403 - Signature Verification Failed

Este error significa que el bucket `coffee-images` no tiene las políticas de seguridad correctas para permitir subidas anónimas.

## Solución: Configurar Políticas del Bucket

### Paso 1: Verificar/Crear el Bucket

1. Ve a tu proyecto en Supabase Dashboard
2. Click en **Storage** en el menú lateral
3. Si NO existe `coffee-images`, créalo:
   - Click en **"New Bucket"**
   - Name: `coffee-images`
   - **✅ MARCA "Public bucket"** (MUY IMPORTANTE)
   - Click en **"Create bucket"**

### Paso 2: Configurar Políticas del Bucket (CRÍTICO)

1. En Storage, click en el bucket `coffee-images`
2. Ve a la pestaña **"Policies"**
3. Deberías ver que dice "No policies created yet" o políticas existentes

### Paso 3: Ejecutar SQL para Políticas

La forma más fácil es ejecutar SQL:

1. Ve a **SQL Editor** en el menú lateral
2. Copia y pega este código:

```sql
-- Eliminar políticas antiguas si existen
DROP POLICY IF EXISTS "allow_anon_insert" ON storage.objects;
DROP POLICY IF EXISTS "allow_public_select" ON storage.objects;
DROP POLICY IF EXISTS "allow_anon_update" ON storage.objects;

-- Política 1: Permitir subir archivos (INSERT)
CREATE POLICY "allow_anon_insert"
ON storage.objects FOR INSERT
TO anon, authenticated
WITH CHECK (bucket_id = 'coffee-images');

-- Política 2: Permitir leer archivos (SELECT)
CREATE POLICY "allow_public_select"
ON storage.objects FOR SELECT
TO anon, authenticated
USING (bucket_id = 'coffee-images');

-- Política 3: Permitir actualizar archivos (UPDATE) - opcional
CREATE POLICY "allow_anon_update"
ON storage.objects FOR UPDATE
TO anon, authenticated
USING (bucket_id = 'coffee-images')
WITH CHECK (bucket_id = 'coffee-images');

-- Verificar que se crearon
SELECT 
    policyname, 
    cmd, 
    qual,
    with_check
FROM pg_policies 
WHERE schemaname = 'storage' 
AND tablename = 'objects';
```

3. Click en **"Run"** (o Ctrl+Enter)
4. Deberías ver 3 filas en el resultado confirmando las políticas

### Paso 4: Verificar Configuración

Ejecuta este SQL para verificar todo:

```sql
-- 1. Verificar que el bucket existe
SELECT * FROM storage.buckets WHERE name = 'coffee-images';

-- 2. Verificar políticas del storage
SELECT policyname, cmd 
FROM pg_policies 
WHERE schemaname = 'storage' 
AND tablename = 'objects'
AND policyname LIKE '%coffee%' OR policyname LIKE '%anon%';

-- 3. Verificar tabla contributions
SELECT COUNT(*) FROM public.contributions;
```

### Paso 5: Probar Manualmente

Para asegurarte de que funciona, prueba subir una imagen manualmente:

1. Ve a **Storage** → `coffee-images`
2. Click en **"Upload file"**
3. Sube cualquier imagen JPG/PNG
4. Si se sube correctamente, las políticas están bien configuradas

### Paso 6: Reinstalar APK y Probar

1. Desinstala la app del dispositivo
2. Instala la última versión: `build\app\outputs\flutter-apk\app-release.apk`
3. Toma una foto
4. Haz una predicción
5. Click en **"Contribuir al Proyecto"**
6. Debería funcionar ahora ✅

## 🔍 Diagnóstico Rápido

Si sigue dando error 403, verifica:

```sql
-- ¿El bucket existe y es público?
SELECT id, name, public 
FROM storage.buckets 
WHERE name = 'coffee-images';
-- Debe mostrar: public = true

-- ¿Las políticas existen?
SELECT COUNT(*) 
FROM pg_policies 
WHERE schemaname = 'storage' 
AND tablename = 'objects'
AND (policyname = 'allow_anon_insert' OR policyname = 'allow_public_select');
-- Debe mostrar: count = 2 o más
```

## ⚠️ Notas Importantes

1. **El bucket DEBE ser público** (`public = true`)
2. **Las políticas DEBEN incluir `anon`** en los roles permitidos
3. **`bucket_id = 'coffee-images'`** debe coincidir exactamente con el nombre del bucket
4. Si cambias el nombre del bucket en el código, debes actualizar las políticas también

## 🎯 Resultado Esperado

Después de esta configuración:
- ✅ La app podrá subir imágenes a `coffee-images`
- ✅ Las imágenes serán accesibles públicamente
- ✅ Verás el mensaje: "¡Gracias por tu contribución! Se ha enviado exitosamente."
- ✅ En Supabase verás las imágenes en Storage y los registros en la tabla `contributions`
