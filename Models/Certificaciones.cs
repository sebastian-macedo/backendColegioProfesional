using System.ComponentModel.DataAnnotations;

namespace backendColegioProfesional.Models;

public class Certificaciones
{
    public int id_certificacion { get; set; }

    [Range(1, int.MaxValue)]
    public int id_documento { get; set; }

    [Required, StringLength(50)]
    public string tipo_certificacion { get; set; } = "";

    [Required]
    public DateTime? fecha_emision { get; set; }

    public DateTime? fecha_expiracion { get; set; }

    [StringLength(255)]
    public string? certificado_url { get; set; }

    [Required, StringLength(20)]
    public string estado { get; set; } = "";
}
