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
