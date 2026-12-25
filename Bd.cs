using System.ComponentModel.DataAnnotations.Schema;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;

namespace backendColegioProfesional;

/// <summary>Ejecuta procedimientos almacenados. Columnas y parámetros se llaman igual que las propiedades.</summary>
public sealed class Bd(string cadena)
{
    public async Task<List<T>> ListarAsync<T>(string procedimiento, params (string Nombre, object? Valor)[] parametros)
        where T : class, new()
    {
        await using var conexion = new SqlConnection(cadena);
        await using var comando = Comando(conexion, procedimiento, parametros);
        await conexion.OpenAsync();
        await using var lector = await comando.ExecuteReaderAsync();

        var lista = new List<T>();
        while (await lector.ReadAsync())
        {
            var objeto = new T();
            foreach (var propiedad in Columnas(typeof(T)))
            {
                var valor = lector[propiedad.Name];
                propiedad.SetValue(objeto, valor is DBNull ? null : valor);
            }
            lista.Add(objeto);
        }
        return lista;
    }

    public async Task<object?> EscalarAsync(string procedimiento, IEnumerable<(string Nombre, object? Valor)> parametros)
    {
        await using var conexion = new SqlConnection(cadena);
        await using var comando = Comando(conexion, procedimiento, parametros);
        await conexion.OpenAsync();
        return await comando.ExecuteScalarAsync();
    }

    public static IEnumerable<(string Nombre, object? Valor)> Parametros<T>(T objeto, Func<PropertyInfo, bool> filtro) =>
        Columnas(typeof(T)).Where(filtro).Select(p => (p.Name, p.GetValue(objeto)));

    private static IEnumerable<PropertyInfo> Columnas(Type tipo) =>
        tipo.GetProperties().Where(p => p.GetCustomAttribute<NotMappedAttribute>() is null);

    private static SqlCommand Comando(SqlConnection conexion, string procedimiento,
        IEnumerable<(string Nombre, object? Valor)> parametros)
    {
        var comando = new SqlCommand(procedimiento, conexion) { CommandType = CommandType.StoredProcedure };
        foreach (var (nombre, valor) in parametros)
        {
            var parametro = comando.Parameters.AddWithValue("@" + nombre, valor ?? DBNull.Value);
            // Todas las fechas de la base son DATE.
            if (valor is DateTime) parametro.SqlDbType = SqlDbType.Date;
        }
        return comando;
    }
}
