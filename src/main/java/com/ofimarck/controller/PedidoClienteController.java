package com.ofimarck.controller;

import com.ofimarck.domain.Usuario;
import com.ofimarck.dto.request.PedidoRequest;
import com.ofimarck.dto.response.PedidoDetalleDTO;
import com.ofimarck.dto.response.PedidoResponse;
import com.ofimarck.service.PedidoClienteService;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/pedidos")
public class PedidoClienteController {

    private final PedidoClienteService pedidoClienteService;

    public PedidoClienteController(PedidoClienteService pedidoClienteService) {
        this.pedidoClienteService = pedidoClienteService;
    }

    /**
     * Genera (o recupera) la referencia de pago del checkout actual.
     * El valor vive en la sesión y el cliente no puede modificarlo.
     */
    @GetMapping("/referencia")
    public ResponseEntity<?> obtenerReferencia(HttpSession session) {
        if (usuarioSesion(session) == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "No autenticado",
                            "message", "Inicie sesión para continuar"));
        }
        String referencia = PedidoClienteService.obtenerReferenciaSesion(session);
        session.setAttribute(PedidoClienteService.REFERENCIA_SESSION_ATTR, referencia);
        return ResponseEntity.ok(Map.of("referencia", referencia));
    }

    @PostMapping
    public ResponseEntity<?> crear(@Valid @RequestBody PedidoRequest request,
                                   @RequestParam Integer idUsuario,
                                   HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        if (idUsuario == null || idUsuario <= 0) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Map.of("error", "ID de usuario inválido", "message", "ID de usuario inválido"));
        }
        if (request.getIdDireccionEnvio() == null || request.getIdDireccionEnvio() <= 0) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Map.of("error", "Debe seleccionar una dirección de envío", "message", "Debe seleccionar una dirección de envío"));
        }
        PedidoResponse respuesta = pedidoClienteService.crearPedido(idUsuario, request, session);
        return ResponseEntity.ok(respuesta);
    }

    @PostMapping("/reservar")
    public ResponseEntity<?> reservar(@Valid @RequestBody PedidoRequest request,
                                      @RequestParam Integer idUsuario,
                                      HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        if (idUsuario == null || idUsuario <= 0) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Map.of("error", "ID de usuario inválido", "message", "ID de usuario inválido"));
        }
        if (!"ADELANTO".equalsIgnoreCase(request.getTipoPago())) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Map.of("error", "Tipo de pago inválido para reserva",
                            "message", "Para reservar debe usar tipoPago = 'ADELANTO'"));
        }
        PedidoResponse respuesta = pedidoClienteService.reservarConAdelanto(idUsuario, request, session);
        return ResponseEntity.ok(respuesta);
    }

    @GetMapping
    public ResponseEntity<?> listar(@RequestParam Integer idUsuario, HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        List<PedidoResponse> pedidos = pedidoClienteService.listarPedidos(idUsuario);
        return ResponseEntity.ok(pedidos);
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> obtener(@PathVariable Long id,
                                     @RequestParam Integer idUsuario,
                                     HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        PedidoResponse pedido = pedidoClienteService.obtenerPedido(id, idUsuario);
        return ResponseEntity.ok(pedido);
    }

    @GetMapping("/codigo/{codigo}")
    public ResponseEntity<?> obtenerPorCodigo(@PathVariable String codigo,
                                              @RequestParam Integer idUsuario,
                                              HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        PedidoResponse pedido = pedidoClienteService.obtenerPedidoPorCodigo(codigo, idUsuario);
        return ResponseEntity.ok(pedido);
    }

    @GetMapping("/{id}/detalle")
    public ResponseEntity<?> obtenerDetalle(@PathVariable Long id,
                                            @RequestParam Integer idUsuario,
                                            HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        PedidoDetalleDTO detalle = pedidoClienteService.obtenerPedidoDetalle(id, idUsuario);
        return ResponseEntity.ok(detalle);
    }

    @PostMapping("/{id}/pago")
    public ResponseEntity<?> registrarPago(@PathVariable Long id,
                                           @RequestParam Integer idUsuario,
                                           @RequestParam String metodo,
                                           @RequestParam String referencia,
                                           HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        // El pago lo aprueba o rechaza el administrador; el cliente solo consulta.
        PedidoResponse respuesta = pedidoClienteService.obtenerPedido(id, idUsuario);
        return ResponseEntity.ok(respuesta);
    }

    private Usuario usuarioSesion(HttpSession session) {
        Object atributo = session.getAttribute("USUARIO_LOGUEADO");
        return atributo instanceof Usuario usuario ? usuario : null;
    }

    /**
     * Impide que un cliente consulte o cree pedidos a nombre de otro usuario.
     */
    private ResponseEntity<?> validarAcceso(Integer idUsuario, HttpSession session) {
        Usuario usuario = usuarioSesion(session);
        if (usuario == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "No autenticado",
                            "message", "Inicie sesión para continuar"));
        }
        if (idUsuario == null || !usuario.getIdUsuario().equals(idUsuario)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(Map.of("error", "Acceso denegado",
                            "message", "No puede operar sobre pedidos de otro usuario"));
        }
        return null;
    }
}
