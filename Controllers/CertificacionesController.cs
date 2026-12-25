using backendColegioProfesional.Models;

namespace backendColegioProfesional.Controllers;

public class CertificacionesController(Bd bd) : CrudController<Certificaciones>(bd, "Certificacion");
