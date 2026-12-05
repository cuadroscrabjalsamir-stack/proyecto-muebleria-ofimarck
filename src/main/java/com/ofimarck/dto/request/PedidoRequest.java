package com.ofimarck.dto.request;

import com.ofimarck.domain.DireccionEnvio;
import jakarta.validation.constraints.NotBlank;

public class PedidoRequest {

    // La dirección es obligatoria solo para ventas con envío (tipoPago = TOTAL).
    // En reservas (ADELANTO) el cliente recoge en tienda y no se envía dirección.
    // El controlador valida la obligatoriedad según el tipo de pago.
    private Integer idDireccionEnvio;

    @NotBlank(message = "El método de pago es obligatorio")
    private String metodoPago;

    /**
     * Campo conservado por compatibilidad. La referencia real la genera el
     * servidor y este valor es ignorado en el checkout.
     */
    private String referencia;

    /**
     * Tipo de pago: 'TOTAL' (venta normal) o 'ADELANTO' (reserva con 10% de adelanto).
     * El cliente no puede modificar el monto del adelanto; se calcula en el servidor.
     */
    private String tipoPago = "TOTAL";

    public PedidoRequest() {
    }

    public Integer getIdDireccionEnvio() {
        return idDireccionEnvio;
    }

    public void setIdDireccionEnvio(Integer idDireccionEnvio) {
        this.idDireccionEnvio = idDireccionEnvio;
    }

    public String getMetodoPago() {
        return metodoPago;
    }

    public void setMetodoPago(String metodoPago) {
        this.metodoPago = metodoPago;
    }

    public String getReferencia() {
        return referencia;
    }

    public void setReferencia(String referencia) {
        this.referencia = referencia;
    }

    public String getTipoPago() {
        return tipoPago;
    }

    public void setTipoPago(String tipoPago) {
        this.tipoPago = tipoPago;
    }
}