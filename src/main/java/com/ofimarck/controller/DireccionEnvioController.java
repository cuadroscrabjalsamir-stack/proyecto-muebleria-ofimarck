package com.ofimarck.controller;

import com.ofimarck.domain.DireccionEnvio;
import com.ofimarck.domain.Usuario;
import com.ofimarck.dto.request.DireccionEnvioRequest;
import com.ofimarck.repository.DireccionEnvioRepository;
import com.ofimarck.repository.UsuarioRepository;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/direcciones")
public class DireccionEnvioController {

    private final DireccionEnvioRepository direccionRepository;
    private final UsuarioRepository usuarioRepository;

    public DireccionEnvioController(DireccionEnvioRepository direccionRepository,
                                    UsuarioRepository usuarioRepository) {
        this.direccionRepository = direccionRepository;
        this.usuarioRepository = usuarioRepository;
    }

    @GetMapping
    public ResponseEntity<?> listar(@RequestParam Integer idUsuario, HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        List<DireccionEnvio> direcciones = direccionRepository.findByUsuario_IdUsuarioAndEstadoTrue(idUsuario);
        return ResponseEntity.ok(direcciones);
    }

    @PostMapping
    public ResponseEntity<?> crear(@RequestParam Integer idUsuario,
                                   @Valid @RequestBody DireccionEnvioRequest request,
                                   HttpSession session) {
        ResponseEntity<?> acceso = validarAcceso(idUsuario, session);
        if (acceso != null) {
            return acceso;
        }
        Optional<Usuario> usuarioOpt = usuarioRepository.findById(idUsuario);
        if (usuarioOpt.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Usuario no encontrado"));
        }

        DireccionEnvio d = new DireccionEnvio();
        d.setUsuario(usuarioOpt.get());
        d.setAlias(request.getAlias());
        d.setDestinatario(request.getDestinatario());
        d.setTelefono(request.getTelefono());
        d.setDepartamento(request.getDepartamento());
        d.setProvincia(request.getProvincia());
        d.setDistrito(request.getDistrito());
        d.setLineaDireccion(request.getLineaDireccion());
        d.setReferencia(request.getReferencia());
        d.setCodigoPostal(request.getCodigoPostal());
        d.setPredeterminada(request.getPredeterminada() != null ? request.getPredeterminada() : false);
        d.setEstado(true);

        direccionRepository.save(d);

        return ResponseEntity.ok(Map.of("mensaje", "Dirección registrada correctamente", "id", d.getIdDireccion()));
    }

    /**
     * Solo permite operar sobre las direcciones del usuario autenticado.
     */
    private ResponseEntity<?> validarAcceso(Integer idUsuario, HttpSession session) {
        Object atributo = session.getAttribute("USUARIO_LOGUEADO");
        if (!(atributo instanceof Usuario usuario)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("error", "No autenticado",
                            "message", "Inicie sesión para continuar"));
        }
        if (idUsuario == null || !usuario.getIdUsuario().equals(idUsuario)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(Map.of("error", "Acceso denegado",
                            "message", "No puede operar sobre direcciones de otro usuario"));
        }
        return null;
    }
}
