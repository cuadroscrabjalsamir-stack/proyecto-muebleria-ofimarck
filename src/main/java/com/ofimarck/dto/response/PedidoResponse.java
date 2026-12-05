package com.ofimarck.dto.response;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

public class PedidoResponse {

    private Long idPedido;
    private String codigo;
    private BigDecimal total;
    private String estado;
    private OffsetDateTime fechaPedido;
    private String referencia;
    private String tipoPago;
    private BigDecimal montoAdelanto;
    private BigDecimal saldoPendiente;
    private String estadoReserva;
    private OffsetDateTime fechaExpiracionReserva;

    public PedidoResponse() {
    }

    public PedidoResponse(Long idPedido, String codigo, BigDecimal total, String estado,
                          OffsetDateTime fechaPedido, String referencia) {
        this.idPedido = idPedido;
        this.codigo = codigo;
        this.total = total;
        this.estado = estado;
        this.fechaPedido = fechaPedido;
        this.referencia = referencia;
    }

    public PedidoResponse(Long idPedido, String codigo, BigDecimal total, String estado,
                          OffsetDateTime fechaPedido, String referencia,
                          String tipoPago, BigDecimal montoAdelanto, BigDecimal saldoPendiente,
                          String estadoReserva, OffsetDateTime fechaExpiracionReserva) {
        this.idPedido = idPedido;
        this.codigo = codigo;
        this.total = total;
        this.estado = estado;
        this.fechaPedido = fechaPedido;
        this.referencia = referencia;
        this.tipoPago = tipoPago;
        this.montoAdelanto = montoAdelanto;
        this.saldoPendiente = saldoPendiente;
        this.estadoReserva = estadoReserva;
        this.fechaExpiracionReserva = fechaExpiracionReserva;
    }

    public Long getIdPedido() {
        return idPedido;
    }

    public void setIdPedido(Long idPedido) {
        this.idPedido = idPedido;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public BigDecimal getTotal() {
        return total;
    }

    public void setTotal(BigDecimal total) {
        this.total = total;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public OffsetDateTime getFechaPedido() {
        return fechaPedido;
    }

    public void setFechaPedido(OffsetDateTime fechaPedido) {
        this.fechaPedido = fechaPedido;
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

    public BigDecimal getMontoAdelanto() {
        return montoAdelanto;
    }

    public void setMontoAdelanto(BigDecimal montoAdelanto) {
        this.montoAdelanto = montoAdelanto;
    }

    public BigDecimal getSaldoPendiente() {
        return saldoPendiente;
    }

    public void setSaldoPendiente(BigDecimal saldoPendiente) {
        this.saldoPendiente = saldoPendiente;
    }

    public String getEstadoReserva() {
        return estadoReserva;
    }

    public void setEstadoReserva(String estadoReserva) {
        this.estadoReserva = estadoReserva;
    }

    public OffsetDateTime getFechaExpiracionReserva() {
        return fechaExpiracionReserva;
    }

    public void setFechaExpiracionReserva(OffsetDateTime fechaExpiracionReserva) {
        this.fechaExpiracionReserva = fechaExpiracionReserva;
    }
}