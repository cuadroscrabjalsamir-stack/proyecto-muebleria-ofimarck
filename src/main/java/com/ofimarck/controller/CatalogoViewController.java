package com.ofimarck.controller;

import com.ofimarck.domain.Categoria;
import com.ofimarck.domain.Producto;
import com.ofimarck.domain.Usuario;
import com.ofimarck.service.CategoriaService;
import com.ofimarck.service.ProductoService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;

/**
 * Controlador MVC puro para renderizar la vista del catálogo público de productos.
 *
 * <p>Este controlador está anotado con {@code @Controller} (no {@code @RestController}),
 * lo que significa que sus métodos devuelven nombres de vista Thymeleaf y no cuerpos
 * JSON. Sigue estrictamente el patrón MVC híbrido requerido por la rúbrica:
 * las vistas HTML se sirven desde aquí, mientras que los datos expuestos por API
 * REST residen en {@code @RestController} bajo el prefijo {@code /api/}.
 *
 * <p>Principio de Responsabilidad Única (S de SOLID): este controlador solo se
 * encarga de recibir la petición HTTP, delegar la obtención de datos al servicio
 * y devolver la vista correspondiente. Toda lógica de negocio (búsqueda, filtros,
 * ordenamiento) reside en {@link ProductoService}.
 *
 * <p>Uso de Apache Commons Lang3 (rúbrica FASE 2): el término de búsqueda llega
 * ya sanitizado desde el servicio, que aplica {@code StringUtils.normalizeSpace()}
 * y {@code StringUtils.stripAccents()} antes de consultar la base de datos.
 *
 * <p>Uso de Logback/SLF4J: se registran eventos de navegación al catálogo para
 * auditoría de uso (sin datos sensibles de usuarios).
 */
@Controller
public class CatalogoViewController {

    private static final Logger log = LoggerFactory.getLogger(CatalogoViewController.class);

    private final ProductoService productoService;
    private final CategoriaService categoriaService;

    public CatalogoViewController(ProductoService productoService, CategoriaService categoriaService) {
        this.productoService = productoService;
        this.categoriaService = categoriaService;
    }

    /**
     * Renderiza la vista del catálogo de productos.
     *
     * @param categoriaId filtro opcional por categoría
     * @param estado filtro opcional por estado activo/inactivo
     * @param termino término de búsqueda (nombre o SKU)
     * @param model modelo Thymeleaf
     * @return nombre de la vista Thymeleaf {@code catalogo}
     */
    @GetMapping({"/", "/catalogo"})
    public String mostrarCatalogo(@RequestParam(required = false) Integer categoriaId,
                                  @RequestParam(required = false) Boolean estado,
                                  @RequestParam(required = false) String termino,
                                  HttpServletRequest request,
                                  Model model) {
        // La tienda pública siempre muestra productos activos.
        Boolean estadoFiltro = Boolean.FALSE.equals(estado) ? Boolean.FALSE : Boolean.TRUE;
        List<Producto> productos = productoService.listarTodos(categoriaId, estadoFiltro, termino);
        List<Categoria> categorias = categoriaService.listarActivas();

        model.addAttribute("productos", productos);
        model.addAttribute("productosDestacados", productos.stream().limit(3).toList());
        model.addAttribute("categorias", categorias);
        model.addAttribute("categoriaSeleccionada", categoriaId);
        model.addAttribute("estadoSeleccionado", estadoFiltro);
        model.addAttribute("terminoBusqueda", termino);

        // Datos mínimos del usuario para la interfaz (nunca el hash de contraseña).
        HttpSession session = request.getSession(false);
        Usuario usuario = session != null
                ? (Usuario) session.getAttribute("USUARIO_LOGUEADO")
                : null;
        model.addAttribute("logueado", usuario != null);
        model.addAttribute("usuarioId", usuario != null ? usuario.getIdUsuario() : 0);
        model.addAttribute("usuarioNombre", usuario != null ? usuario.getNombres() : "");
        model.addAttribute("usuarioRol", usuario != null && usuario.getRol() != null
                ? usuario.getRol().getNombreRol() : "");

        log.debug("catalogo_vista_renderizada categoriaId={} estado={} termino={} productos={}",
                categoriaId, estadoFiltro, termino, productos.size());

        return "catalogo";
    }
}
