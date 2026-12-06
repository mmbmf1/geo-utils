# Database migrations (PostGIS / geo-utils)

geo-utils expects these objects in the **`geo`** schema:

- `geo.calculate_distance`
- `geo.generate_geojson`

Apply migrations with a **non-pooling** connection (DDL on Neon's pooler can fail or behave oddly). Locally, use `POSTGRES_URL_NON_POOLING` from `apps/api/.env.local`.

```bash
PSQLURL="$(grep '^POSTGRES_URL_NON_POOLING=' apps/api/.env.local | cut -d= -f2-)"
psql "$PSQLURL" -v ON_ERROR_STOP=1 -f sql/migrations/001_geo_generate_geojson.sql
# After deploying API code that calls geo.generate_geojson:
psql "$PSQLURL" -v ON_ERROR_STOP=1 -f sql/migrations/002_drop_legacy_public_social.sql
```

**Recommended deploy order**

1. Run `001_geo_generate_geojson.sql` (adds `geo.generate_geojson`; keeps legacy `public.generate_geojson` until step 3).
2. Deploy the API.
3. Run `002_drop_legacy_public_social.sql`.

**Verification**

```sql
\df geo.*

SELECT geo.generate_geojson(
  '[{"lat":39.1,"lng":-94.5,"name":"KC"}]'::jsonb,
  'points', 'lat', 'lng', NULL, NULL
);
```

After `002`, `public` should no longer have `users`, `posts`, `likes`, or `generate_geojson`. PostGIS objects in `public` are unchanged.