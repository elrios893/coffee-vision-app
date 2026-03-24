-- Script SQL para configurar Supabase para CoffeeVision
-- Ejecuta este script en el SQL Editor de Supabase

-- 1. Crear tabla contributions
CREATE TABLE IF NOT EXISTS public.contributions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    image_url TEXT NOT NULL,
    prediction TEXT NOT NULL,
    confidence REAL NOT NULL CHECK (confidence >= 0 AND confidence <= 1),
    user_feedback TEXT NOT NULL CHECK (user_feedback IN ('correct', 'incorrect', 'unsure')),
    user_comment TEXT,
    location TEXT,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Crear índices para mejorar rendimiento
CREATE INDEX IF NOT EXISTS idx_contributions_timestamp ON public.contributions(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_contributions_feedback ON public.contributions(user_feedback);
CREATE INDEX IF NOT EXISTS idx_contributions_prediction ON public.contributions(prediction);

-- 3. Habilitar Row Level Security (RLS)
ALTER TABLE public.contributions ENABLE ROW LEVEL SECURITY;

-- 4. Crear políticas de acceso (permitir lectura y escritura para usuarios anónimos)
DROP POLICY IF EXISTS "Permitir INSERT anónimo" ON public.contributions;
CREATE POLICY "Permitir INSERT anónimo"
ON public.contributions
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

DROP POLICY IF EXISTS "Permitir SELECT anónimo" ON public.contributions;
CREATE POLICY "Permitir SELECT anónimo"
ON public.contributions
FOR SELECT
TO anon, authenticated
USING (true);

-- 5. Otorgar permisos
GRANT INSERT, SELECT ON public.contributions TO anon;
GRANT INSERT, SELECT ON public.contributions TO authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated;

-- 6. Verificar que la tabla se creó correctamente
SELECT COUNT(*) as total_registros FROM public.contributions;

-- ========================================
-- IMPORTANTE: Configuración del Storage Bucket
-- ========================================
-- NO SE PUEDE CREAR BUCKETS POR SQL, debes hacerlo manualmente:
-- 
-- PASO 1: Crear el bucket (si no existe)
-- Ve a: Storage → Buckets → New Bucket
-- - Name: coffee-images
-- - Public bucket: ✅ MARCAR (muy importante)
-- - Allowed MIME types: image/jpeg, image/png, image/jpg
-- - File size limit: 10 MB
-- 
-- PASO 2: Configurar políticas del bucket
-- Ve a: Storage → coffee-images → Policies
-- 
-- POLÍTICA 1 - Permitir INSERT (subir archivos):
-- - Click en "New Policy"
-- - Selecciona "For full customization" 
-- - Policy name: allow_anon_insert
-- - Policy definition:
--   
--   CREATE POLICY "allow_anon_insert"
--   ON storage.objects FOR INSERT
--   TO anon, authenticated
--   WITH CHECK (bucket_id = 'coffee-images');
--
-- POLÍTICA 2 - Permitir SELECT (leer archivos):
-- - Click en "New Policy"
-- - Selecciona "For full customization"
-- - Policy name: allow_public_select
-- - Policy definition:
--
--   CREATE POLICY "allow_public_select"
--   ON storage.objects FOR SELECT
--   TO anon, authenticated, public
--   USING (bucket_id = 'coffee-images');
--
-- ========================================
-- Si prefieres SQL para las políticas del Storage:
-- ========================================
-- Ejecuta estos comandos DESPUÉS de crear el bucket manualmente:

-- Eliminar políticas existentes si las hay
DROP POLICY IF EXISTS "allow_anon_insert" ON storage.objects;
DROP POLICY IF EXISTS "allow_public_select" ON storage.objects;

-- Crear política para INSERT (subir archivos)
CREATE POLICY "allow_anon_insert"
ON storage.objects FOR INSERT
TO anon, authenticated
WITH CHECK (bucket_id = 'coffee-images');

-- Crear política para SELECT (leer archivos)
CREATE POLICY "allow_public_select"
ON storage.objects FOR SELECT
TO anon, authenticated
USING (bucket_id = 'coffee-images');

-- Verificar las políticas
SELECT * FROM pg_policies WHERE schemaname = 'storage' AND tablename = 'objects';

