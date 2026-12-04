package com.ofimarck.domain;

import jakarta.persistence.*;
import java.time.OffsetDateTime;

/**
 * Imagen binaria de un producto.
 *
 * <p>Se modela en una tabla aparte ({@code muebleria.producto_imagen}) para
 * evitar que los listados del catálogo carguen los bytes de la imagen. La
 * relación con {@link Producto} es lógica (por identificador), no JPA, de modo
 * que una consulta de productos nunca arrastra el contenido binario.
 */
@Entity
@Table(name = "producto_imagen", schema = "muebleria")
public class ProductoImagen {

    @Id
    @Column(name = "id_producto")
    private Integer idProducto;

    @Column(name = "contenido", nullable = false)
    private byte[] contenido;

    @Column(name = "tipo", nullable = false, length = 50)
    private String tipo;

    @Column(name = "actualizado_en", nullable = false, insertable = false, updatable = false)
    private OffsetDateTime actualizadoEn;

    public ProductoImagen() {
    }

    public ProductoImagen(Integer idProducto, byte[] contenido, String tipo) {
        this.idProducto = idProducto;
        this.contenido = contenido;
        this.tipo = tipo;
    }

    public Integer getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(Integer idProducto) {
        this.idProducto = idProducto;
    }

    public byte[] getContenido() {
        return contenido;
    }

    public void setContenido(byte[] contenido) {
        this.contenido = contenido;
    }

    public String getTipo() {
        return tipo;
    }

    public void setTipo(String tipo) {
        this.tipo = tipo;
    }

    public OffsetDateTime getActualizadoEn() {
        return actualizadoEn;
    }

    public void setActualizadoEn(OffsetDateTime actualizadoEn) {
        this.actualizadoEn = actualizadoEn;
    }
}
