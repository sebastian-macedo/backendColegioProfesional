using System.ComponentModel.DataAnnotations;

namespace backendColegioProfesional.Models;

public class Credenciales
{
    [Required, StringLength(50)]
    public string username { get; set; } = "";

    [Required, StringLength(128)]
    public string password { get; set; } = "";
}
