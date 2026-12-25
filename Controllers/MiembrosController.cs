using backendColegioProfesional.Models;

namespace backendColegioProfesional.Controllers;

public class MiembrosController(Bd bd) : CrudController<Miembros>(bd, "Miembro");
