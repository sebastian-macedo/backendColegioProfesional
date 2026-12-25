using System.Data.SqlClient;
using System.Text;
using System.Threading.RateLimiting;
using backendColegioProfesional;
using backendColegioProfesional.Models;
using Microsoft.AspNetCore.Authentication.BearerToken;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Identity;
using Microsoft.OpenApi.Models;

var builder = WebApplication.CreateBuilder(args);

var cadena = builder.Configuration.GetConnectionString("conexion");
if (string.IsNullOrWhiteSpace(cadena))
{
    Console.Error.WriteLine("""
        Falta la cadena de conexión "ConnectionStrings:conexion". Defínala de una de estas formas:
          1) Secretos de usuario (solo en el entorno Development):
             dotnet user-secrets set "ConnectionStrings:conexion" "<cadena de conexión>"
          2) Variable de entorno:
             ConnectionStrings__conexion=<cadena de conexión>
        """);
    return 1;
}
var bd = new Bd(cadena);

if (args is ["crear-admin", ..])
    return await CrearAdminAsync(bd, args);

builder.Services.AddSingleton(bd);
builder.Services.AddControllers();

builder.Services.AddAuthentication(BearerTokenDefaults.AuthenticationScheme)
    .AddBearerToken(BearerTokenDefaults.AuthenticationScheme);
builder.Services.AddAuthorization(o =>
    o.FallbackPolicy = new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build());

builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.AddPolicy("sesion", contexto => RateLimitPartition.GetFixedWindowLimiter(
        contexto.Connection.RemoteIpAddress?.ToString() ?? "desconocida",
        _ => new FixedWindowRateLimiterOptions { PermitLimit = 5, Window = TimeSpan.FromMinutes(1) }));
});

builder.Services.AddSwaggerGen(c =>
{
    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        Description = "Pegue el accessToken que devuelve POST /api/sesion."
    });
    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" }
            },
            Array.Empty<string>()
        }
    });
});

var app = builder.Build();

// Único punto donde los errores se convierten en respuestas; nunca se envían detalles de SQL.
app.UseExceptionHandler(manejador => manejador.Run(async contexto =>
{
    var error = contexto.Features.Get<IExceptionHandlerFeature>()?.Error;
    var (estado, mensaje) = error switch
    {
        SqlException { Number: 547 } => (409, "La operación incumple una relación entre registros."),
        SqlException { Number: 2627 or 2601 } => (409, "Ya existe un registro con esos datos."),
        _ => (500, "Error interno del servidor.")
    };
    await Results.Problem(title: mensaje, statusCode: estado).ExecuteAsync(contexto);
}));

// Swagger va antes de la autorización para que no le afecte la política por defecto.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseRateLimiter();
app.UseAuthorization();
app.MapControllers();

app.Run();
return 0;

// dotnet run -- crear-admin <usuario>
static async Task<int> CrearAdminAsync(Bd bd, string[] args)
{
    if (args.Length < 2 || string.IsNullOrWhiteSpace(args[1]) || args[1].Length > 50)
    {
        Console.Error.WriteLine("Uso: dotnet run -- crear-admin <usuario> (máximo 50 caracteres)");
        return 1;
    }

    var clave = LeerClave();
    if (clave.Length is < 10 or > 128)
    {
        Console.Error.WriteLine("La contraseña debe tener entre 10 y 128 caracteres.");
        return 1;
    }

    var usuario = new Usuarios { username = args[1], rol = "Admin", fecha_creacion = DateTime.Today };
    usuario.password_hash = new PasswordHasher<Usuarios>().HashPassword(usuario, clave);
    try
    {
        await bd.EscalarAsync("InsertarUsuario", Bd.Parametros(usuario, p => p.Name != "id_usuario"));
    }
    catch (SqlException e)
    {
        Console.Error.WriteLine(e.Number is 2627 or 2601
            ? "Ya existe un usuario con ese nombre."
            : $"No se pudo crear el usuario (error de SQL Server {e.Number}).");
        return 1;
    }
    Console.WriteLine($"Administrador '{usuario.username}' creado.");
    return 0;
}

static string LeerClave()
{
    if (Console.IsInputRedirected)
        return Console.ReadLine() ?? "";

    Console.Write("Contraseña: ");
    var clave = new StringBuilder();
    ConsoleKeyInfo tecla;
    while ((tecla = Console.ReadKey(intercept: true)).Key != ConsoleKey.Enter)
    {
        if (tecla.Key == ConsoleKey.Backspace)
        {
            if (clave.Length > 0) clave.Length--;
        }
        else if (!char.IsControl(tecla.KeyChar))
        {
            clave.Append(tecla.KeyChar);
        }
    }
    Console.WriteLine();
    return clave.ToString();
}
