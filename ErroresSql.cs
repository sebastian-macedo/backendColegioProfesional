using System.Data.SqlClient;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace backendColegioProfesional;

/// <summary>
/// Responde 409 a los conflictos esperables. Al resolverlos aquí no llegan al registro del servidor,
/// donde el mensaje de SQL Server dejaría escrito el valor repetido (por ejemplo, un DNI).
/// </summary>
public sealed class ErroresSql : IExceptionFilter
{
    public void OnException(ExceptionContext contexto)
    {
        var mensaje = contexto.Exception switch
        {
            SqlException { Number: 547 } => "La operación incumple una relación entre registros.",
            SqlException { Number: 2627 or 2601 } => "Ya existe un registro con esos datos.",
            _ => null
        };
        if (mensaje is not null)
            contexto.Result = new ConflictObjectResult(new ProblemDetails { Title = mensaje, Status = 409 });
    }
}
