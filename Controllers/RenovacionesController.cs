using backendColegioProfesional.Models;

namespace backendColegioProfesional.Controllers;

public class RenovacionesController(Bd bd) : CrudController<Renovaciones>(bd, "Renovacion");
