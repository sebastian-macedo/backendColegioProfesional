using System.ComponentModel.DataAnnotations;
using System.Reflection;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace backendColegioProfesional.Controllers;

/// <summary>
/// CRUD común. Usa los procedimientos Listar{Modelo}, Obtener{singular}_id, Insertar{singular},
/// Actualizar{singular} y Borrar{singular}, con la clave id_{singular en minúsculas}.
/// </summary>
[ApiController]
[Route("api/[controller]")]
public abstract class CrudController<T>(Bd bd, string singular) : ControllerBase where T : class, new()
{
    private readonly string _id = "id_" + singular.ToLowerInvariant();

    [HttpGet]
    public async Task<IEnumerable<T>> Listar() => await bd.ListarAsync<T>("Listar" + typeof(T).Name);

    [HttpGet("{id:int}")]
    public async Task<ActionResult<T>> Obtener(int id)
    {
        var lista = await bd.ListarAsync<T>($"Obtener{singular}_id", (_id, id));
        return lista.Count == 0 ? NotFound() : lista[0];
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public virtual async Task<IActionResult> Crear(T objeto)
    {
        var nuevoId = (int)(await bd.EscalarAsync("Insertar" + singular,
            Bd.Parametros(objeto, p => p.Name != _id)))!;
        typeof(T).GetProperty(_id)!.SetValue(objeto, nuevoId);
        return CreatedAtAction(nameof(Obtener), new { id = nuevoId }, objeto);
    }

    [HttpPut("{id:int}")]
    [Authorize(Roles = "Admin")]
    public virtual async Task<IActionResult> Actualizar(int id, T objeto)
    {
        typeof(T).GetProperty(_id)!.SetValue(objeto, id);
        // [Editable(false)] marca las columnas que solo se escriben al crear.
        var filas = (int)(await bd.EscalarAsync("Actualizar" + singular,
            Bd.Parametros(objeto, p => p.GetCustomAttribute<EditableAttribute>() is not { AllowEdit: false })))!;
        return filas == 0 ? NotFound() : NoContent();
    }

    [HttpDelete("{id:int}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Borrar(int id)
    {
        var filas = (int)(await bd.EscalarAsync("Borrar" + singular, [(_id, id)]))!;
        return filas == 0 ? NotFound() : NoContent();
    }
}
