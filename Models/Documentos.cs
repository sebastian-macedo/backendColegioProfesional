using System.ComponentModel.DataAnnotations;

namespace backendColegioProfesional.Models;

public class Documentos
{
    public int id_documento { get; set; }

    [Range(1, int.MaxValue)]
    public int id_miembro { get; set; }

    [Required, StringLength(50)]
    public string tipo_documento { get; set; } = "";

    [Required, StringLength(255)]
    public string documento_url { get; set; } = "";

    public DateTime? fecha_carga { get; set; }

    [Required, StringLength(20)]
    public string estado { get; set; } = "";
}
