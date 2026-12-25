using System.ComponentModel.DataAnnotations;

namespace backendColegioProfesional.Models;

public class Miembros
{
    public int id_miembro { get; set; }

    [Required, RegularExpression("^[0-9]{8}$", ErrorMessage = "El DNI debe tener 8 dígitos.")]
    public string dni { get; set; } = "";

    [Required, StringLength(100)]
    public string nombres { get; set; } = "";

    [Required, StringLength(100)]
    public string apellidos { get; set; } = "";

    [Required]
    public DateTime? fecha_nacimiento { get; set; }

    [StringLength(255)]
    public string? direccion { get; set; }

    [EmailAddress, StringLength(100)]
    public string? email { get; set; }

    [StringLength(15)]
    public string? telefono { get; set; }

    [StringLength(100)]
    public string? universidad { get; set; }

    [StringLength(100)]
    public string? titulo { get; set; }

    public DateTime? fecha_graduacion { get; set; }

    [StringLength(255)]
    public string? foto_url { get; set; }

    [Required, StringLength(20)]
    public string estado { get; set; } = "";

    public DateTime? fecha_registro { get; set; }
}
