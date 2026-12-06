-- geo-utils: move generate_geojson into geo schema (behavior matches legacy public.generate_geojson)

CREATE SCHEMA IF NOT EXISTS geo;

CREATE OR REPLACE FUNCTION geo.generate_geojson(
  data_json jsonb,
  geometry_type text,
  lat_field text DEFAULT NULL::text,
  lng_field text DEFAULT NULL::text,
  geometry_field text DEFAULT NULL::text,
  properties_fields text[] DEFAULT NULL::text[]
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $function$
DECLARE
  result JSONB;
BEGIN
  IF geometry_type = 'points' THEN
    WITH data_rows AS (
      SELECT jsonb_array_elements(data_json) AS row_data
    ),
    processed_geometries AS (
      SELECT
        row_data,
        ST_Point(
          (row_data->>lng_field)::float,
          (row_data->>lat_field)::float
        ) AS geom,
        row_data - lat_field - lng_field AS properties
      FROM data_rows
    )
    SELECT jsonb_build_object(
      'type', 'FeatureCollection',
      'features', jsonb_agg(
        jsonb_build_object(
          'type', 'Feature',
          'geometry', ST_AsGeoJSON(geom)::jsonb,
          'properties', properties
        )
      )
    ) INTO result
    FROM processed_geometries;

  ELSIF geometry_type = 'wkt' THEN
    WITH data_rows AS (
      SELECT jsonb_array_elements(data_json) AS row_data
    ),
    processed_geometries AS (
      SELECT
        row_data,
        ST_GeomFromText(row_data->>geometry_field) AS geom,
        row_data - geometry_field AS properties
      FROM data_rows
    )
    SELECT jsonb_build_object(
      'type', 'FeatureCollection',
      'features', jsonb_agg(
        jsonb_build_object(
          'type', 'Feature',
          'geometry', ST_AsGeoJSON(geom)::jsonb,
          'properties', properties
        )
      )
    ) INTO result
    FROM processed_geometries;
  END IF;

  RETURN result;
END;
$function$;

GRANT USAGE ON SCHEMA geo TO PUBLIC;

GRANT EXECUTE ON FUNCTION geo.generate_geojson(
  jsonb,
  text,
  text,
  text,
  text,
  text[]
) TO PUBLIC;