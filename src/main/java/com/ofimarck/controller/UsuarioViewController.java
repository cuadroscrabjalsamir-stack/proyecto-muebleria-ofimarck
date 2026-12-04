package com.ofimarck.controller;

import com.ofimarck.domain.Usuario;
import com.ofimarck.dto.request.RegistroRequest;
import com.ofimarck.exception.BadRequestException;
import com.ofimarck.service.UsuarioService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;

@Controller
@RequestMapping
public class UsuarioViewController {

    private final UsuarioService usuarioService;

    public UsuarioViewController(UsuarioService usuarioService) {
        this.usuarioService = usuarioService;
    }

    /**
     * La vista de login se reemplazó por el modal de la tienda.
     * Se conserva la ruta como redirección para enlaces antiguos.
     */
    @GetMapping("/login")
    public String mostrarLogin() {
        return "redirect:/?login=1";
    }

    @GetMapping("/registro")
    public String mostrarRegistro(Model model) {
        model.addAttribute("registroRequest", new RegistroRequest());
        return "registro";
    }

    @PostMapping("/registro")
    public String registrar(@ModelAttribute @Valid RegistroRequest registroRequest,
                            BindingResult result,
                            Model model) {
        if (result.hasErrors()) {
            model.addAttribute("error", "Corrija los errores del formulario");
            return "registro";
        }

        try {
            usuarioService.registrarCliente(
                    registroRequest.getNombres(),
                    registroRequest.getApellidos(),
                    registroRequest.getCorreo(),
                    registroRequest.getTelefono(),
                    registroRequest.getPassword()
            );
            model.addAttribute("exito", "Cuenta creada exitosamente. Ya puede iniciar sesión.");
            return "redirect:/?registro=1";
        } catch (BadRequestException e) {
            model.addAttribute("error", e.getMessage());
            return "registro";
        }
    }

    @GetMapping("/usuario")
    public String panelUsuario(HttpServletRequest request, Model model) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("USUARIO_LOGUEADO") == null) {
            return "redirect:/?login=1&redirect=/usuario";
        }
        Usuario usuario = (Usuario) session.getAttribute("USUARIO_LOGUEADO");
        model.addAttribute("usuario", usuario);
        return "usuario";
    }

    @GetMapping("/logout")
    public String cerrarSesion(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        return "redirect:/";
    }
}
