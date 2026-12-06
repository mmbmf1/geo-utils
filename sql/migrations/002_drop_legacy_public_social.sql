-- Remove legacy Vercel Postgres tutorial tables and the old public.generate_geojson

DROP TABLE IF EXISTS public.likes;
DROP TABLE IF EXISTS public.posts;
DROP TABLE IF EXISTS public.users;

DROP FUNCTION IF EXISTS public.generate_geojson(jsonb, text, text, text, text, text[]);