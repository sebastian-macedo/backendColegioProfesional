using System.ComponentModel.DataAnnotations;

namespace backendColegioProfesional.Models;

public class Pagos
{
    public int id_pago { get; set; }

    [Range(1, int.MaxValue)]
    public int id_miembro { get; set; }

    [Range(0.01, 99999999.99, ErrorMessage = "El monto debe ser mayor que 0 y caber en DECIMAL(10,2).")]
    public decimal monto { get; set; }

    [Required]
    public DateTime? fecha_pago { get; set; }

    [Required, StringLength(50)]
    public string tipo_pago { get; set; } = "";

    [StringLength(255)]
    public string? comprobante_url { get; set; }

    [Required, StringLength(20)]
    public string estado { get; set; } = "";
}
