using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

namespace backendColegioProfesional.Models;

public class Usuarios
{
    public int id_usuario { get; set; }

    [Range(1, int.MaxValue)]
    public int? id_miembro { get; set; }

    [Required, StringLength(50)]
    public string username { get; set; } = "";

    /// <summary>Solo de entrada: no es una columna y se vacía antes de responder.</summary>
    [NotMapped]
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    [RegularExpression(@"^[\s\S]{10,128}$", ErrorMessage = "La contraseña debe tener entre 10 y 128 caracteres.")]
    public string? password { get; set; }

    [JsonIgnore]
    public string? password_hash { get; set; }

    [Required, RegularExpression("^(Admin|User)$", ErrorMessage = "El rol debe ser Admin o User.")]
    public string rol { get; set; } = "";

    [Editable(false)]
    public DateTime? fecha_creacion { get; set; }

    [Editable(false)]
    public DateTime? ultimo_acceso { get; set; }
}
