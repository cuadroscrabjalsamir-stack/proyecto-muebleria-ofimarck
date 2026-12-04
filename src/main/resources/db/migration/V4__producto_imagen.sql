-- V4__producto_imagen.sql
-- Imágenes de producto almacenadas en PostgreSQL.
-- Se guardan en una tabla aparte para que los listados de productos no
-- carguen los bytes de la imagen en cada consulta.

SET search_path TO muebleria, public;

CREATE TABLE IF NOT EXISTS producto_imagen (
    id_producto INTEGER PRIMARY KEY,
    contenido BYTEA NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    actualizado_en TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_producto_imagen_producto FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto) ON DELETE CASCADE
);
