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
