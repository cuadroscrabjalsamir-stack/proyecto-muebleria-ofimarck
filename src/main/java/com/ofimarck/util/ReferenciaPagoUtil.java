package com.ofimarck.util;

import java.security.SecureRandom;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Generador de referencias de pago para el checkout del cliente.
 *
 * <p>La referencia se crea en el servidor y nunca se acepta desde el
 * navegador. El formato es {@code TRX-AAAAMMDD-XXXXXX}, por ejemplo
 * {@code TRX-20261203-8F3K2Q}. Se usa {@link SecureRandom} y un alfabeto sin
 * caracteres ambiguos (0/O, 1/I/L) para facilitar la lectura y transcripción.
 *
 * <p>Principio de Responsabilidad Única: esta clase solo genera cadenas de
 * referencia; no conoce la base de datos ni el flujo de checkout.
 */
public final class ReferenciaPagoUtil {

    private static final String ALFABETO = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int LONGITUD_ALEATORIA = 6;
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final DateTimeFormatter FORMATO_FECHA =
            DateTimeFormatter.ofPattern("yyyyMMdd").withZone(ZoneId.of("America/Lima"));

    private ReferenciaPagoUtil() {
    }

    /**
     * Genera una referencia única candidata para el pago.
     *
     * @return referencia con formato {@code TRX-AAAAMMDD-XXXXXX}
     */
    public static String generar() {
        StringBuilder referencia = new StringBuilder("TRX-")
                .append(FORMATO_FECHA.format(ZonedDateTime.now(ZoneId.of("America/Lima"))))
                .append('-');
        for (int i = 0; i < LONGITUD_ALEATORIA; i++) {
            referencia.append(ALFABETO.charAt(RANDOM.nextInt(ALFABETO.length())));
        }
        return referencia.toString();
    }
}
