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
