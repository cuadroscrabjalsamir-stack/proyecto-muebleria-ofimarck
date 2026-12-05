# Scripts de base de datos

- **`ofimarck-ddl-datos.sql`** — script consolidado vigente. Contiene el DDL completo
  (13 tablas, 3 vistas, triggers y funciones) y los datos de prueba. Se genera
  aplicando en orden las migraciones Flyway `V1` a `V7`.
- **`01-schema.sql`** y **`02-seed.sql`** — versiones iniciales conservadas como
  referencia histórica. No incluyen las tablas `producto_imagen` ni
  `password_reset_token`, ni los campos de reserva agregados en `V4`–`V7`.

## Uso

```bash
createdb -U postgres muebles_ofimarck
psql -U postgres -d muebles_ofimarck -f database/ofimarck-ddl-datos.sql
```
