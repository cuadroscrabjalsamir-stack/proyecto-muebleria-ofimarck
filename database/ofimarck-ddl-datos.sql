-- V1__schema.sql
-- Esquema inicial del sistema Mueblería Ofimarck
-- Schema: muebleria

CREATE SCHEMA IF NOT EXISTS muebleria;

SET search_path TO muebleria, public;

-- Tabla: rol
CREATE TABLE rol (
    id_rol SMALLINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    nombre_rol VARCHAR(30) NOT NULL UNIQUE,
    descripcion VARCHAR(150),
    estado BOOLEAN NOT NULL DEFAULT TRUE
);

-- Tabla: categoria
CREATE TABLE categoria (
    id_categoria INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    nombre VARCHAR(80) NOT NULL UNIQUE,
    slug VARCHAR(90) NOT NULL UNIQUE,
    descripcion VARCHAR(255),
    estado BOOLEAN NOT NULL DEFAULT TRUE
);

-- Tabla: usuario
CREATE TABLE usuario (
    id_usuario INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL,
    telefono VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    id_rol SMALLINT NOT NULL,
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_registro TIMESTAMP WITH TIME ZONE,
    ultimo_acceso TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol) REFERENCES rol(id_rol)
);

-- Tabla: producto
CREATE TABLE producto (
    id_producto INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    sku VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    material VARCHAR(100),
    dimensiones VARCHAR(100),
    precio NUMERIC(10, 2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    stock_minimo INTEGER NOT NULL DEFAULT 0,
    id_categoria INTEGER NOT NULL,
    url_imagen VARCHAR(255),
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion TIMESTAMP WITH TIME ZONE,
    fecha_actualizacion TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria)
);

-- Tabla: direccion_envio
CREATE TABLE direccion_envio (
    id_direccion INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    id_usuario INTEGER NOT NULL,
    alias VARCHAR(50) NOT NULL,
    destinatario VARCHAR(150) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    departamento VARCHAR(80) NOT NULL,
    provincia VARCHAR(80) NOT NULL,
    distrito VARCHAR(80) NOT NULL,
    linea_direccion VARCHAR(200) NOT NULL,
    referencia VARCHAR(200),
    codigo_postal VARCHAR(10),
    predeterminada BOOLEAN NOT NULL DEFAULT FALSE,
    estado BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_creacion TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_direccion_envio_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

-- Tabla: pedido
CREATE TABLE pedido (
    id_pedido BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    codigo VARCHAR(25) NOT NULL UNIQUE,
    id_usuario INTEGER NOT NULL,
    id_direccion_envio INTEGER,
    direccion_snapshot JSONB NOT NULL,
    subtotal NUMERIC(12, 2) NOT NULL,
    costo_envio NUMERIC(10, 2) NOT NULL DEFAULT 0,
    total NUMERIC(12, 2) NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
    observaciones VARCHAR(300),
    fecha_pedido TIMESTAMP WITH TIME ZONE,
    fecha_actualizacion TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_pedido_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
    CONSTRAINT fk_pedido_direccion_envio FOREIGN KEY (id_direccion_envio) REFERENCES direccion_envio(id_direccion)
);

-- Tabla: detalle_pedido
CREATE TABLE detalle_pedido (
    id_detalle BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    id_pedido BIGINT NOT NULL,
    id_producto INTEGER NOT NULL,
    nombre_producto VARCHAR(150) NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario NUMERIC(10, 2) NOT NULL,
    subtotal NUMERIC(12, 2) NOT NULL,
    CONSTRAINT fk_detalle_pedido_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_detalle_pedido_producto FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
);

-- Tabla: pago
CREATE TABLE pago (
    id_pago BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    id_pedido BIGINT NOT NULL UNIQUE,
    metodo VARCHAR(20) NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
    monto NUMERIC(12, 2) NOT NULL,
    referencia VARCHAR(80),
    fecha_pago TIMESTAMP WITH TIME ZONE,
    creado_en TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_pago_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE
);

-- Tabla: envio
CREATE TABLE envio (
    id_envio BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    id_pedido BIGINT NOT NULL UNIQUE,
    transportista VARCHAR(100),
    tracking VARCHAR(80) UNIQUE,
    estado VARCHAR(20) NOT NULL DEFAULT 'PENDIENTE',
    fecha_estimada DATE,
    fecha_entrega TIMESTAMP WITH TIME ZONE,
    costo NUMERIC(10, 2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_envio_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE
);

-- Tabla: movimiento_inventario
CREATE TABLE movimiento_inventario (
    id_movimiento BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    id_producto INTEGER NOT NULL,
    tipo VARCHAR(10) NOT NULL,
    cantidad INTEGER NOT NULL,
    stock_anterior INTEGER NOT NULL,
    stock_nuevo INTEGER NOT NULL,
    motivo VARCHAR(200) NOT NULL,
    id_pedido BIGINT,
    id_usuario INTEGER NOT NULL,
    fecha TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_movimiento_producto FOREIGN KEY (id_producto) REFERENCES producto(id_producto),
    CONSTRAINT fk_movimiento_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    CONSTRAINT fk_movimiento_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

-- Tabla: historial_estado_pedido
CREATE TABLE historial_estado_pedido (
    id_historial BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    id_pedido BIGINT NOT NULL,
    estado_anterior VARCHAR(20),
    estado_nuevo VARCHAR(20) NOT NULL,
    comentario VARCHAR(250),
    id_usuario INTEGER NOT NULL,
    fecha TIMESTAMP WITH TIME ZONE,
    CONSTRAINT fk_historial_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_historial_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

-- Tabla: password_reset_token
CREATE TABLE password_reset_token (
    id INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    id_usuario INTEGER NOT NULL,
    token VARCHAR(255) NOT NULL UNIQUE,
    expiracion TIMESTAMP WITH TIME ZONE NOT NULL,
    usado BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_password_reset_token_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario) ON DELETE CASCADE
);

-- Índices para rendimiento
CREATE INDEX idx_usuario_correo ON usuario(correo);
CREATE INDEX idx_producto_sku ON producto(sku);
CREATE INDEX idx_producto_categoria ON producto(id_categoria);
CREATE INDEX idx_pedido_usuario ON pedido(id_usuario);
CREATE INDEX idx_pedido_codigo ON pedido(codigo);
CREATE INDEX idx_pedido_estado ON pedido(estado);
CREATE INDEX idx_envio_tracking ON envio(tracking);
CREATE INDEX idx_password_reset_token ON password_reset_token(token);
-- V2__seed.sql
-- Datos semilla para pruebas del sistema Mueblería Ofimarck
-- Incluye roles, categorías, productos y usuarios de prueba con contraseñas BCrypt

SET search_path TO muebleria, public;

-- Insertar roles
INSERT INTO rol (nombre_rol, descripcion) VALUES
    ('CLIENTE', 'Cliente del portal web'),
    ('ADMIN', 'Administrador del panel de gestión')
ON CONFLICT (nombre_rol) DO NOTHING;

-- Sincronizar secuencia de rol (por si acaso)
SELECT setval('rol_id_rol_seq', (SELECT MAX(id_rol) FROM rol));

-- Insertar usuarios de prueba
-- Hashes BCrypt generados con BCryptPasswordEncoder de Spring Security.
-- Contraseñas: admin123 (admin) y cliente123 (cliente)
INSERT INTO usuario (nombres, apellidos, correo, telefono, password_hash, id_rol, estado)
SELECT 'Administrador', 'Ofimarck', 'admin@ofimarck.pe', '987654321',
       '$2a$12$EG6YV1gljb6ji4FxsD2d/uRq2No4N0QjmqmR5R7d2RobvJry8B6Me',
       (SELECT id_rol FROM rol WHERE nombre_rol = 'ADMIN'), TRUE
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE correo = 'admin@ofimarck.pe');

INSERT INTO usuario (nombres, apellidos, correo, telefono, password_hash, id_rol, estado)
SELECT 'Carlos', 'Mendoza', 'carlos.mendoza@gmail.com', '991234567',
       '$2a$12$92PNR.nI06TY0/FzsU6GKexouqzryssg1IBEsQ1Gpl563W6Q71qEa',
       (SELECT id_rol FROM rol WHERE nombre_rol = 'CLIENTE'), TRUE
WHERE NOT EXISTS (SELECT 1 FROM usuario WHERE correo = 'carlos.mendoza@gmail.com');

-- Insertar categorías
INSERT INTO categoria (nombre, slug, descripcion) VALUES
    ('Salas', 'salas', 'Sofás, sillones y mesas de sala'),
    ('Comedores', 'comedores', 'Mesas y sillas de comedor'),
    ('Dormitorios', 'dormitorios', 'Camas, armarios y veladores'),
    ('Oficina', 'oficina', 'Escritorios y sillas ergonómicas')
ON CONFLICT (nombre) DO NOTHING;

-- Insertar productos de ejemplo
INSERT INTO producto (sku, nombre, descripcion, material, dimensiones, precio, stock, stock_minimo, id_categoria, url_imagen, estado) VALUES
    ('SOF-001', 'Sofá Seccional Cuero', 'Sofá de tres cuerpos en cuero sintético de alta resistencia.', 'Cuero sintético', '220 x 95 x 85 cm', 4200.00, 12, 3,
     (SELECT id_categoria FROM categoria WHERE slug = 'salas'), '/img/sofa-seccional.jpg', TRUE),
    ('COM-001', 'Mesa de Comedor 6 sillas', 'Mesa de madera de 6 sillas con acabado natural.', 'Madera', '180 x 90 x 76 cm', 3800.00, 5, 3,
     (SELECT id_categoria FROM categoria WHERE slug = 'comedores'), '/img/comedor-6.jpg', TRUE),
    ('SIL-001', 'Silla Director', 'Silla de oficina con tapiz de cuero y base metálica.', 'Cuero y metal', '60 x 60 x 110 cm', 350.00, 18, 5,
     (SELECT id_categoria FROM categoria WHERE slug = 'oficina'), '/img/silla-director.jpg', TRUE),
    ('ARM-001', 'Armario Blanco', 'Armario de dos puertas con estantes y acabado mate.', 'Melamina', '100 x 50 x 190 cm', 1350.00, 4, 2,
     (SELECT id_categoria FROM categoria WHERE slug = 'dormitorios'), '/img/armario-blanco.jpg', TRUE),
    ('TV-001', 'Mueble para TV', 'Mueble de sala para TV de hasta 65 pulgadas.', 'Madera', '160 x 40 x 50 cm', 2800.00, 6, 2,
     (SELECT id_categoria FROM categoria WHERE slug = 'salas'), '/img/mueble-tv.jpg', TRUE)
ON CONFLICT (sku) DO NOTHING;
-- V3__triggers_views.sql
-- Triggers de negocio, valores por defecto de auditoría y vistas de reportes.
--
-- Motivo: estos objetos solo existían en database/01-schema.sql (script manual),
-- por lo que una base creada únicamente con Flyway no tenía:
--   * generación del código de pedido (pedido.codigo es NOT NULL),
--   * descuento/restauración de stock,
--   * historial automático de estados,
--   * vistas usadas por ReporteService (dashboard/reportes).
-- Al faltar, el checkout fallaba y los reportes devolvían error SQL.

SET search_path TO muebleria, public;

-- ------------------------------------------------------------
-- 0. Valores por defecto para columnas de auditoría
-- ------------------------------------------------------------
-- Las entidades JPA marcan estas columnas como insertable=false/updatable=false,
-- esperando que la base de datos las genere.
ALTER TABLE usuario ALTER COLUMN fecha_registro SET DEFAULT now();
ALTER TABLE producto ALTER COLUMN fecha_creacion SET DEFAULT now();
ALTER TABLE producto ALTER COLUMN fecha_actualizacion SET DEFAULT now();
ALTER TABLE direccion_envio ALTER COLUMN fecha_creacion SET DEFAULT now();
ALTER TABLE pedido ALTER COLUMN fecha_pedido SET DEFAULT now();
ALTER TABLE pedido ALTER COLUMN fecha_actualizacion SET DEFAULT now();
ALTER TABLE pago ALTER COLUMN creado_en SET DEFAULT now();
ALTER TABLE movimiento_inventario ALTER COLUMN fecha SET DEFAULT now();
ALTER TABLE historial_estado_pedido ALTER COLUMN fecha SET DEFAULT now();

-- Rellenar filas existentes que hayan quedado con NULL
UPDATE producto SET fecha_creacion = now() WHERE fecha_creacion IS NULL;
UPDATE producto SET fecha_actualizacion = now() WHERE fecha_actualizacion IS NULL;
UPDATE usuario SET fecha_registro = now() WHERE fecha_registro IS NULL;
UPDATE pedido SET fecha_pedido = now() WHERE fecha_pedido IS NULL;
UPDATE pedido SET fecha_actualizacion = now() WHERE fecha_actualizacion IS NULL;

-- ------------------------------------------------------------
-- 1. Código de pedido y timestamps
-- ------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS pedido_codigo_seq;

CREATE OR REPLACE FUNCTION fn_pedido_codigo() RETURNS trigger AS $$
BEGIN
    IF NEW.fecha_pedido IS NULL THEN
        NEW.fecha_pedido := now();
    END IF;

    IF NEW.codigo IS NULL OR NEW.codigo = '' THEN
        NEW.codigo := 'ORD-' || to_char(NEW.fecha_pedido, 'YYYYMMDD')
                      || '-' || lpad(nextval('muebleria.pedido_codigo_seq')::text, 4, '0');
    END IF;

    IF NEW.fecha_actualizacion IS NULL THEN
        NEW.fecha_actualizacion := now();
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_pedido_codigo ON pedido;
CREATE TRIGGER trg_pedido_codigo
BEFORE INSERT ON pedido
FOR EACH ROW EXECUTE FUNCTION fn_pedido_codigo();

-- JPA no incluye estas columnas en el UPDATE (insertable/updatable=false);
-- el trigger conserva el código y actualiza la marca de tiempo.
CREATE OR REPLACE FUNCTION fn_pedido_actualizado() RETURNS trigger AS $$
BEGIN
    IF NEW.codigo IS NULL OR NEW.codigo = '' THEN
        NEW.codigo := OLD.codigo;
    END IF;
    IF NEW.fecha_pedido IS NULL THEN
        NEW.fecha_pedido := OLD.fecha_pedido;
    END IF;
    NEW.fecha_actualizacion := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_pedido_actualizado ON pedido;
CREATE TRIGGER trg_pedido_actualizado
BEFORE UPDATE ON pedido
FOR EACH ROW EXECUTE FUNCTION fn_pedido_actualizado();

-- ------------------------------------------------------------
-- 2. Validación de stock al registrar el detalle
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_stock_detalle() RETURNS trigger AS $$
DECLARE
    v_stock  INT;
    v_estado BOOLEAN;
BEGIN
    SELECT stock, estado INTO v_stock, v_estado
    FROM muebleria.producto WHERE id_producto = NEW.id_producto FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto % no existe', NEW.id_producto;
    END IF;
    IF NOT v_estado THEN
        RAISE EXCEPTION 'El producto % está inactivo', NEW.id_producto;
    END IF;
    IF v_stock < NEW.cantidad THEN
        RAISE EXCEPTION 'Stock insuficiente para el producto %: disponible %, solicitado %',
            NEW.id_producto, v_stock, NEW.cantidad;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validar_stock_detalle ON detalle_pedido;
CREATE TRIGGER trg_validar_stock_detalle
BEFORE INSERT ON detalle_pedido
FOR EACH ROW EXECUTE FUNCTION fn_validar_stock_detalle();

-- ------------------------------------------------------------
-- 3. Confirmación de pago: descuenta stock y registra movimiento
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_confirmar_pago() RETURNS trigger AS $$
DECLARE
    r         RECORD;
    v_stock   INT;
    v_usuario INT;
BEGIN
    IF NEW.estado = 'APROBADO'
       AND (TG_OP = 'INSERT' OR OLD.estado IS DISTINCT FROM 'APROBADO') THEN

        -- El movimiento de inventario se atribuye al dueño del pedido,
        -- porque movimiento_inventario.id_usuario es NOT NULL.
        SELECT id_usuario INTO v_usuario
        FROM muebleria.pedido WHERE id_pedido = NEW.id_pedido;

        FOR r IN SELECT id_producto, cantidad
                 FROM muebleria.detalle_pedido WHERE id_pedido = NEW.id_pedido LOOP
            SELECT stock INTO v_stock FROM muebleria.producto
            WHERE id_producto = r.id_producto FOR UPDATE;

            IF v_stock < r.cantidad THEN
                RAISE EXCEPTION 'Stock insuficiente al confirmar el pago del producto %', r.id_producto;
            END IF;

            UPDATE muebleria.producto
            SET stock = stock - r.cantidad
            WHERE id_producto = r.id_producto;

            INSERT INTO muebleria.movimiento_inventario
                (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
            VALUES
                (r.id_producto, 'SALIDA', r.cantidad, v_stock, v_stock - r.cantidad,
                 'Venta en línea confirmada', NEW.id_pedido, v_usuario);
        END LOOP;

        UPDATE muebleria.pedido
        SET estado = 'PAGADO', fecha_actualizacion = now()
        WHERE id_pedido = NEW.id_pedido AND estado = 'PENDIENTE';

        UPDATE muebleria.pago SET fecha_pago = COALESCE(fecha_pago, now())
        WHERE id_pago = NEW.id_pago;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Se elimina el trigger antiguo (script manual) y se separa en INSERT/UPDATE
-- para evitar doble descuento si ambos coexistieran.
DROP TRIGGER IF EXISTS trg_confirmar_pago ON pago;

DROP TRIGGER IF EXISTS trg_confirmar_pago_insert ON pago;
CREATE TRIGGER trg_confirmar_pago_insert
AFTER INSERT ON pago
FOR EACH ROW EXECUTE FUNCTION fn_confirmar_pago();

DROP TRIGGER IF EXISTS trg_confirmar_pago_update ON pago;
CREATE TRIGGER trg_confirmar_pago_update
AFTER UPDATE OF estado ON pago
FOR EACH ROW EXECUTE FUNCTION fn_confirmar_pago();

-- ------------------------------------------------------------
-- 4. Historial automático de estados del pedido
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_historial_pedido() RETURNS trigger AS $$
BEGIN
    IF NEW.estado IS DISTINCT FROM OLD.estado THEN
        INSERT INTO muebleria.historial_estado_pedido
            (id_pedido, estado_anterior, estado_nuevo, comentario, id_usuario)
        VALUES
            (NEW.id_pedido, OLD.estado, NEW.estado, 'Cambio de estado a ' || NEW.estado,
             NEW.id_usuario);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_historial_pedido ON pedido;
CREATE TRIGGER trg_historial_pedido
AFTER UPDATE OF estado ON pedido
FOR EACH ROW EXECUTE FUNCTION fn_historial_pedido();

-- ------------------------------------------------------------
-- 5. Restauración de stock al cancelar un pedido pagado
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_restaurar_stock() RETURNS trigger AS $$
DECLARE
    r       RECORD;
    v_stock INT;
BEGIN
    IF NEW.estado = 'CANCELADO' AND OLD.estado IN ('PAGADO','EN_PREPARACION','EN_TRANSITO') THEN
        FOR r IN SELECT id_producto, cantidad
                 FROM muebleria.detalle_pedido WHERE id_pedido = NEW.id_pedido LOOP
            SELECT stock INTO v_stock FROM muebleria.producto
            WHERE id_producto = r.id_producto FOR UPDATE;

            UPDATE muebleria.producto
            SET stock = stock + r.cantidad
            WHERE id_producto = r.id_producto;

            INSERT INTO muebleria.movimiento_inventario
                (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
            VALUES
                (r.id_producto, 'ENTRADA', r.cantidad, v_stock, v_stock + r.cantidad,
                 'Restauración por cancelación de pedido', NEW.id_pedido,
                 NEW.id_usuario);
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_restaurar_stock ON pedido;
CREATE TRIGGER trg_restaurar_stock
AFTER UPDATE OF estado ON pedido
FOR EACH ROW EXECUTE FUNCTION fn_restaurar_stock();

-- ------------------------------------------------------------
-- 6. Fecha de actualización de producto
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_producto_actualizado() RETURNS trigger AS $$
BEGIN
    NEW.fecha_actualizacion := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_producto_actualizado ON producto;
CREATE TRIGGER trg_producto_actualizado
BEFORE UPDATE ON producto
FOR EACH ROW EXECUTE FUNCTION fn_producto_actualizado();

-- ------------------------------------------------------------
-- 7. Vistas para reportes
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_ventas_mensuales AS
SELECT date_trunc('month', p.fecha_pedido)::date AS mes,
       COUNT(*) AS pedidos,
       COALESCE(SUM(p.total), 0)::NUMERIC(12,2) AS ventas,
       COALESCE(ROUND(AVG(p.total), 2), 0) AS ticket_promedio
FROM muebleria.pedido p
WHERE p.estado IN ('PAGADO','EN_PREPARACION','EN_TRANSITO','ENTREGADO')
GROUP BY 1
ORDER BY 1;

CREATE OR REPLACE VIEW vw_inventario_alertas AS
SELECT p.id_producto, p.sku, p.nombre, c.nombre AS categoria,
       p.stock, p.stock_minimo,
       CASE WHEN p.stock = 0 THEN 'AGOTADO'
            WHEN p.stock <= p.stock_minimo THEN 'STOCK_BAJO'
            ELSE 'OPTIMO' END AS estado_stock,
       (p.stock * p.precio)::NUMERIC(12,2) AS valor_inventario
FROM muebleria.producto p
JOIN muebleria.categoria c ON c.id_categoria = p.id_categoria
WHERE p.estado;

CREATE OR REPLACE VIEW vw_top_productos AS
SELECT p.id_producto, p.nombre, c.nombre AS categoria,
       SUM(d.cantidad)::INT AS unidades_vendidas,
       SUM(d.subtotal)::NUMERIC(12,2) AS ingresos
FROM muebleria.detalle_pedido d
JOIN muebleria.pedido pe ON pe.id_pedido = d.id_pedido
JOIN muebleria.producto p ON p.id_producto = d.id_producto
JOIN muebleria.categoria c ON c.id_categoria = p.id_categoria
WHERE pe.estado IN ('PAGADO','EN_PREPARACION','EN_TRANSITO','ENTREGADO')
GROUP BY p.id_producto, p.nombre, c.nombre
ORDER BY unidades_vendidas DESC;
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
-- V5__reserva_adelanto.sql
-- Soporte para reservas con adelanto del 10% y plazo de recogida (7 días)

SET search_path TO muebleria, public;

-- ------------------------------------------------------------
-- 1. Nuevas columnas en tabla pedido
-- ------------------------------------------------------------
ALTER TABLE pedido ADD COLUMN IF NOT EXISTS tipo_pago VARCHAR(20) NOT NULL DEFAULT 'TOTAL';
ALTER TABLE pedido ADD COLUMN IF NOT EXISTS monto_adelanto NUMERIC(12, 2) NOT NULL DEFAULT 0;
ALTER TABLE pedido ADD COLUMN IF NOT EXISTS saldo_pendiente NUMERIC(12, 2) NOT NULL DEFAULT 0;
ALTER TABLE pedido ADD COLUMN IF NOT EXISTS estado_reserva VARCHAR(20) NOT NULL DEFAULT 'NINGUNA';
ALTER TABLE pedido ADD COLUMN IF NOT EXISTS fecha_expiracion_reserva TIMESTAMP WITH TIME ZONE;

-- ------------------------------------------------------------
-- 2. Índices para consultas de expiración de reservas
-- ------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_pedido_estado_reserva ON pedido(estado_reserva);
CREATE INDEX IF NOT EXISTS idx_pedido_fecha_expiracion ON pedido(fecha_expiracion_reserva);

-- ------------------------------------------------------------
-- 3. Comentarios de documentación
-- ------------------------------------------------------------
COMMENT ON COLUMN pedido.tipo_pago IS 'Tipo de pago: TOTAL (venta normal) o ADELANTO (reserva con 10%)';
COMMENT ON COLUMN pedido.monto_adelanto IS 'Monto pagado como adelanto (10% del total para reservas)';
COMMENT ON COLUMN pedido.saldo_pendiente IS 'Saldo pendiente por pagar en tienda al recoger';
COMMENT ON COLUMN pedido.estado_reserva IS 'Estado de la reserva: NINGUNA, ACTIVA, EXPIRADA, COMPLETADA';
COMMENT ON COLUMN pedido.fecha_expiracion_reserva IS 'Fecha y hora en que expira la reserva (plazo de recogida, aprox. 7 días)';
-- V6__stock_reservado.sql
-- Reserva de la última unidad al confirmar el pedido.
--
-- Motivo: cuando un producto llega a su última unidad (stock == cantidad
-- solicitada), el checkout descuenta el stock de inmediato y lo marca como
-- reservado (stock_reservado = true). Así ningún otro cliente puede comprar
-- ese producto mientras el pago está pendiente de validación.
--
-- Los triggers existentes se ajustan para evitar doble descuento:
--   * fn_confirmar_pago: no descuenta si el stock ya fue reservado al crear
--     el pedido; solo registra el movimiento de inventario.
--   * fn_restaurar_stock: al restaurar, limpia la marca stock_reservado.

SET search_path TO muebleria, public;

-- ------------------------------------------------------------
-- 1. Columna de seguimiento de reserva de stock
-- ------------------------------------------------------------
ALTER TABLE producto ADD COLUMN IF NOT EXISTS stock_reservado BOOLEAN NOT NULL DEFAULT false;

COMMENT ON COLUMN producto.stock_reservado IS
    'true cuando la última unidad fue reservada al crear un pedido pendiente de pago';

-- ------------------------------------------------------------
-- 2. Confirmación de pago: evita doble descuento si el stock ya
--    fue reservado al crear el pedido (última unidad).
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_confirmar_pago() RETURNS trigger AS $$
DECLARE
    r            RECORD;
    v_stock      INT;
    v_reservado  BOOLEAN;
    v_usuario    INT;
BEGIN
    IF NEW.estado = 'APROBADO'
       AND (TG_OP = 'INSERT' OR OLD.estado IS DISTINCT FROM 'APROBADO') THEN

        -- El movimiento de inventario se atribuye al dueño del pedido,
        -- porque movimiento_inventario.id_usuario es NOT NULL.
        SELECT id_usuario INTO v_usuario
        FROM muebleria.pedido WHERE id_pedido = NEW.id_pedido;

        FOR r IN SELECT id_producto, cantidad
                 FROM muebleria.detalle_pedido WHERE id_pedido = NEW.id_pedido LOOP
            SELECT stock, stock_reservado INTO v_stock, v_reservado
            FROM muebleria.producto
            WHERE id_producto = r.id_producto FOR UPDATE;

            IF v_reservado THEN
                -- El stock ya se descontó al reservar la última unidad al crear
                -- el pedido. No volver a descontar; solo registrar el movimiento.
                INSERT INTO muebleria.movimiento_inventario
                    (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
                VALUES
                    (r.id_producto, 'SALIDA', r.cantidad, v_stock, v_stock,
                     'Venta en línea confirmada (stock reservado)', NEW.id_pedido, v_usuario);
            ELSE
                IF v_stock < r.cantidad THEN
                    RAISE EXCEPTION 'Stock insuficiente al confirmar el pago del producto %', r.id_producto;
                END IF;

                UPDATE muebleria.producto
                SET stock = stock - r.cantidad
                WHERE id_producto = r.id_producto;

                INSERT INTO muebleria.movimiento_inventario
                    (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
                VALUES
                    (r.id_producto, 'SALIDA', r.cantidad, v_stock, v_stock - r.cantidad,
                     'Venta en línea confirmada', NEW.id_pedido, v_usuario);
            END IF;
        END LOOP;

        UPDATE muebleria.pedido
        SET estado = 'PAGADO', fecha_actualizacion = now()
        WHERE id_pedido = NEW.id_pedido AND estado = 'PENDIENTE';

        UPDATE muebleria.pago SET fecha_pago = COALESCE(fecha_pago, now())
        WHERE id_pago = NEW.id_pago;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ------------------------------------------------------------
-- 3. Restauración de stock al cancelar un pedido pagado:
--    limpia también la marca de reserva.
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_restaurar_stock() RETURNS trigger AS $$
DECLARE
    r       RECORD;
    v_stock INT;
BEGIN
    IF NEW.estado = 'CANCELADO' AND OLD.estado IN ('PAGADO','EN_PREPARACION','EN_TRANSITO') THEN
        FOR r IN SELECT id_producto, cantidad
                 FROM muebleria.detalle_pedido WHERE id_pedido = NEW.id_pedido LOOP
            SELECT stock INTO v_stock FROM muebleria.producto
            WHERE id_producto = r.id_producto FOR UPDATE;

            UPDATE muebleria.producto
            SET stock = stock + r.cantidad,
                stock_reservado = false
            WHERE id_producto = r.id_producto;

            INSERT INTO muebleria.movimiento_inventario
                (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
            VALUES
                (r.id_producto, 'ENTRADA', r.cantidad, v_stock, v_stock + r.cantidad,
                 'Restauración por cancelación de pedido', NEW.id_pedido,
                 NEW.id_usuario);
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- V7__reserva_stock_por_detalle.sql
-- La reserva de la última unidad se controla por detalle de pedido y no por
-- producto. Así varias compras pendientes del mismo producto no se pisan
-- entre sí: el trigger de confirmación omite el descuento únicamente en los
-- detalles que reservaron su unidad al crear el pedido.
SET search_path TO muebleria, public;

-- ------------------------------------------------------------
-- 1. Marca de reserva por detalle de pedido
-- ------------------------------------------------------------
ALTER TABLE detalle_pedido
    ADD COLUMN IF NOT EXISTS stock_reservado BOOLEAN NOT NULL DEFAULT false;

COMMENT ON COLUMN detalle_pedido.stock_reservado IS
    'true si la unidad se descontó al crear el pedido (última unidad reservada)';

-- La columna a nivel de producto (V6) queda obsoleta.
COMMENT ON COLUMN producto.stock_reservado IS
    'Obsoleto: la reserva se controla por detalle_pedido.stock_reservado';

-- ------------------------------------------------------------
-- 2. Confirmación de pago: descuenta solo los detalles que no
--    reservaron stock al crear el pedido.
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_confirmar_pago() RETURNS trigger AS $$
DECLARE
    r         RECORD;
    v_stock   INT;
    v_usuario INT;
BEGIN
    IF NEW.estado = 'APROBADO'
       AND (TG_OP = 'INSERT' OR OLD.estado IS DISTINCT FROM 'APROBADO') THEN

        -- El movimiento de inventario se atribuye al dueño del pedido,
        -- porque movimiento_inventario.id_usuario es NOT NULL.
        SELECT id_usuario INTO v_usuario
        FROM muebleria.pedido WHERE id_pedido = NEW.id_pedido;

        FOR r IN SELECT id_producto, cantidad, stock_reservado
                 FROM muebleria.detalle_pedido
                 WHERE id_pedido = NEW.id_pedido LOOP
            SELECT stock INTO v_stock FROM muebleria.producto
            WHERE id_producto = r.id_producto FOR UPDATE;

            IF r.stock_reservado THEN
                -- El stock ya se descontó al reservar la última unidad al crear
                -- el pedido. No volver a descontar; solo registrar el movimiento.
                INSERT INTO muebleria.movimiento_inventario
                    (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
                VALUES
                    (r.id_producto, 'SALIDA', r.cantidad, v_stock, v_stock,
                     'Venta en línea confirmada (stock reservado)', NEW.id_pedido, v_usuario);
            ELSE
                IF v_stock < r.cantidad THEN
                    RAISE EXCEPTION 'Stock insuficiente al confirmar el pago del producto %', r.id_producto;
                END IF;

                UPDATE muebleria.producto
                SET stock = stock - r.cantidad
                WHERE id_producto = r.id_producto;

                INSERT INTO muebleria.movimiento_inventario
                    (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
                VALUES
                    (r.id_producto, 'SALIDA', r.cantidad, v_stock, v_stock - r.cantidad,
                     'Venta en línea confirmada', NEW.id_pedido, v_usuario);
            END IF;
        END LOOP;

        UPDATE muebleria.pedido
        SET estado = 'PAGADO', fecha_actualizacion = now()
        WHERE id_pedido = NEW.id_pedido AND estado = 'PENDIENTE';

        UPDATE muebleria.pago SET fecha_pago = COALESCE(fecha_pago, now())
        WHERE id_pago = NEW.id_pago;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ------------------------------------------------------------
-- 3. Restauración de stock al cancelar un pedido pagado.
--    Restaura todos los detalles porque, al cancelar, tanto los
--    reservados como los normales ya fueron descontados una vez.
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_restaurar_stock() RETURNS trigger AS $$
DECLARE
    r       RECORD;
    v_stock INT;
BEGIN
    IF NEW.estado = 'CANCELADO' AND OLD.estado IN ('PAGADO','EN_PREPARACION','EN_TRANSITO') THEN
        FOR r IN SELECT id_producto, cantidad
                 FROM muebleria.detalle_pedido WHERE id_pedido = NEW.id_pedido LOOP
            SELECT stock INTO v_stock FROM muebleria.producto
            WHERE id_producto = r.id_producto FOR UPDATE;

            UPDATE muebleria.producto
            SET stock = stock + r.cantidad
            WHERE id_producto = r.id_producto;

            INSERT INTO muebleria.movimiento_inventario
                (id_producto, tipo, cantidad, stock_anterior, stock_nuevo, motivo, id_pedido, id_usuario)
            VALUES
                (r.id_producto, 'ENTRADA', r.cantidad, v_stock, v_stock + r.cantidad,
                 'Restauración por cancelación de pedido', NEW.id_pedido,
                 NEW.id_usuario);
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ------------------------------------------------------------
-- 4. Eliminar la columna de reserva a nivel de producto (obsoleta)
-- ------------------------------------------------------------
ALTER TABLE producto DROP COLUMN IF EXISTS stock_reservado;
