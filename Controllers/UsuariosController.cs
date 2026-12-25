using backendColegioProfesional.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;

namespace backendColegioProfesional.Controllers;

[Authorize(Roles = "Admin")]
public class UsuariosController(Bd bd) : CrudController<Usuarios>(bd, "Usuario")
{
    public override async Task<IActionResult> Crear(Usuarios usuario)
    {
        if (string.IsNullOrEmpty(usuario.password))
        {
            ModelState.AddModelError(nameof(usuario.password), "La contraseña es obligatoria.");
            return ValidationProblem(ModelState);
        }
        CifrarClave(usuario);
        usuario.fecha_creacion = DateTime.Today;
        usuario.ultimo_acceso = null;
        return await base.Crear(usuario);
    }

    public override Task<IActionResult> Actualizar(int id, Usuarios usuario)
    {
        CifrarClave(usuario);
        return base.Actualizar(id, usuario);
    }

    // Sin contraseña, password_hash queda nulo y el procedimiento conserva el actual.
    private static void CifrarClave(Usuarios usuario)
    {
        if (!string.IsNullOrEmpty(usuario.password))
            usuario.password_hash = new PasswordHasher<Usuarios>().HashPassword(usuario, usuario.password);
        usuario.password = null;
    }
}
