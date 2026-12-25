using System.Security.Claims;
using backendColegioProfesional.Models;
using Microsoft.AspNetCore.Authentication.BearerToken;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace backendColegioProfesional.Controllers;

[ApiController]
[Route("api/sesion")]
public class SesionController(Bd bd) : ControllerBase
{
    private static readonly PasswordHasher<Usuarios> Cifrador = new();

    // Se verifica cuando el usuario no existe, para que la respuesta tarde parecido.
    private static readonly string HashFicticio = Cifrador.HashPassword(new Usuarios(), Guid.NewGuid().ToString());

    [HttpPost]
    [AllowAnonymous]
    [EnableRateLimiting("sesion")]
    public async Task<IActionResult> Iniciar(Credenciales credenciales)
    {
        var usuario = (await bd.ListarAsync<Usuarios>("ObtenerUsuario_username",
            ("username", credenciales.username))).FirstOrDefault();

        var resultado = Cifrador.VerifyHashedPassword(
            usuario ?? new Usuarios(), usuario?.password_hash ?? HashFicticio, credenciales.password);

        if (usuario is null || resultado == PasswordVerificationResult.Failed)
            return Problem(title: "Usuario o contraseña incorrectos.", statusCode: StatusCodes.Status401Unauthorized);

        await bd.EscalarAsync("ActualizarAcceso_usuario", [("id_usuario", usuario.id_usuario)]);

        var identidad = new ClaimsIdentity(
            [new Claim(ClaimTypes.Name, usuario.username), new Claim(ClaimTypes.Role, usuario.rol)],
            BearerTokenDefaults.AuthenticationScheme);
        return SignIn(new ClaimsPrincipal(identidad), BearerTokenDefaults.AuthenticationScheme);
    }
}
