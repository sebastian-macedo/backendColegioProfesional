using System.ComponentModel.DataAnnotations;

namespace backendColegioProfesional.Models;

public class Renovaciones
{
    public int id_renovacion { get; set; }

    [Range(1, int.MaxValue)]
    public int id_miembro { get; set; }

    [Range(1, int.MaxValue)]
    public int id_pago { get; set; }

    [Range(1, int.MaxValue)]
    public int id_documento { get; set; }

    [Required]
    public DateTime? fecha_solicitud { get; set; }

    public DateTime? fecha_aprobacion { get; set; }

    [Required, StringLength(20)]
    public string estado { get; set; } = "";
}
