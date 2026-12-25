using backendColegioProfesional.Models;

namespace backendColegioProfesional.Controllers;

public class DocumentosController(Bd bd) : CrudController<Documentos>(bd, "Documento");
