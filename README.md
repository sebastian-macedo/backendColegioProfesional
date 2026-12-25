# Backend de un colegio profesional

API REST para administrar un colegio profesional: miembros, documentos, certificaciones, pagos, renovaciones y usuarios. Usa ASP.NET Core 8 y SQL Server, con toda la escritura y la lectura en procedimientos almacenados.

## Rutas

Los seis recursos (`miembros`, `documentos`, `certificaciones`, `pagos`, `renovaciones`, `usuarios`) comparten las mismas operaciones:

| Método | Ruta | Quién puede |
|---|---|---|
| `POST` | `/api/sesion` | Cualquiera; devuelve el token |
| `GET` | `/api/{recurso}` y `/api/{recurso}/{id}` | Usuario con sesión |
| `POST` | `/api/{recurso}` | Administrador |
| `PUT` | `/api/{recurso}/{id}` | Administrador |
| `DELETE` | `/api/{recurso}/{id}` | Administrador |

`usuarios` es solo para administradores, también en lectura.

## Seguridad

- Las contraseñas se guardan como hash (PBKDF2, el de ASP.NET Core Identity) y ninguna respuesta las incluye.
- Todas las rutas exigen sesión, salvo el inicio de sesión, que admite cinco intentos por minuto.
- La cadena de conexión no está en el repositorio.
- Los errores de SQL Server no se muestran al cliente, y un DNI repetido no queda escrito en el registro del servidor.

## Cómo ejecutarlo

Requiere el SDK de .NET 8 y SQL Server 2016 SP1 o posterior.

1. Crea la base de datos. El tercer archivo agrega datos ficticios y es opcional. Si ya tienes una base llamada `DBColegioProfesional`, cambia antes el nombre en los tres archivos: el segundo reemplaza los procedimientos que se llamen igual.

   ```bash
   sqlcmd -S localhost -E -b -i BaseDatos/01-tablas.sql
   sqlcmd -S localhost -E -b -i BaseDatos/02-procedimientos.sql
   sqlcmd -S localhost -E -b -i BaseDatos/03-datos-ejemplo.sql
   ```

2. Guarda la cadena de conexión fuera del proyecto y crea el primer administrador. El programa pide la contraseña.

   ```bash
   dotnet user-secrets set "ConnectionStrings:conexion" "Server=localhost;Database=DBColegioProfesional;Integrated Security=true"
   dotnet run -- crear-admin mi_usuario
   ```

3. Inicia la API y abre `http://localhost:5120/swagger`.

   ```bash
   dotnet run
   ```

## Pruebas

`pruebas/probar.py` usa solo la biblioteca estándar de Python. Con `--sin-bd` revisa los permisos, la validación y Swagger. Sin esa opción recorre todas las operaciones con datos ficticios y al final los borra; necesita un administrador en las variables `API_USUARIO` y `API_CLAVE`.

```bash
python pruebas/probar.py http://localhost:5120 --sin-bd
```

La prueba completa pasó en diciembre de 2026 con SQL Server 2022.

## Estructura

- `BaseDatos/`: seis tablas y 32 procedimientos almacenados.
- `Bd.cs`: ejecuta los procedimientos y convierte las filas en objetos.
- `ErroresSql.cs`: convierte los conflictos de la base en respuestas 409.
- `Controllers/CrudController.cs`: las cinco operaciones comunes. Cada recurso solo indica su nombre.
- `Models/`: los campos de cada tabla y sus reglas de validación.

## Límites

- Un token dura una hora y sigue siendo válido aunque se borre al usuario.
- No incluye interfaz web ni carga de archivos: los documentos se registran por su dirección.

## Origen

Nació como proyecto del curso de Desarrollo de Software II (UNSAAC, 2024). En diciembre de 2026 se agregaron el inicio de sesión, los roles, la validación y las pruebas, y los seis controladores repetidos pasaron a compartir el mismo código.
