using backendColegioProfesional.Models;

namespace backendColegioProfesional.Controllers;

public class PagosController(Bd bd) : CrudController<Pagos>(bd, "Pago");
