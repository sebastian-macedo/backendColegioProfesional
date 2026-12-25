"""Prueba de punta a punta. Solo biblioteca estándar.

Uso: python pruebas/probar.py http://localhost:5120 [--sin-bd]
Con base de datos necesita API_USUARIO y API_CLAVE (un usuario Admin).
"""
import json
import os
import random
import sys
import time
import urllib.error
import urllib.request

RECURSOS = ["miembros", "documentos", "certificaciones", "pagos", "renovaciones", "usuarios"]
base = ""


def pedir(metodo, ruta, cuerpo=None, token=None):
    """Devuelve (estado, json). Si hay límite de intentos (429), espera y reintenta una vez."""
    datos = None if cuerpo is None else json.dumps(cuerpo).encode("utf-8")
    cabeceras = {"Content-Type": "application/json"}
    if token:
        cabeceras["Authorization"] = "Bearer " + token
    for intento in (1, 2):
        peticion = urllib.request.Request(base + ruta, data=datos, headers=cabeceras, method=metodo)
        try:
            with urllib.request.urlopen(peticion, timeout=30) as r:
                estado, texto = r.status, r.read().decode("utf-8")
        except urllib.error.HTTPError as e:
            estado, texto = e.code, e.read().decode("utf-8")
        if estado != 429 or intento == 2:
            break
        print("    límite de inicios de sesión alcanzado; espero 61 s")
        time.sleep(61)
    if estado < 400 and ruta.startswith("/api/") and "password" in texto:
        raise AssertionError(f"{metodo} {ruta}: la respuesta contiene 'password'")
    try:
        return estado, json.loads(texto) if texto else None
    except json.JSONDecodeError:
        return estado, texto


def comprobar(nombre, esperado, metodo, ruta, cuerpo=None, token=None):
    estado, respuesta = pedir(metodo, ruta, cuerpo, token)
    if estado != esperado:
        raise AssertionError(f"{nombre}: {metodo} {ruta} devolvió {estado}, se esperaba {esperado}: {respuesta}")
    print(f"OK  {esperado}  {metodo} {ruta}  ({nombre})")
    return respuesta


def sin_bd():
    for recurso in RECURSOS:
        ruta = f"/api/{recurso}"
        comprobar("sin token", 401, "GET", ruta)
        comprobar("sin token", 401, "GET", ruta + "/1")
        comprobar("sin token", 401, "POST", ruta, {})
        comprobar("sin token", 401, "PUT", ruta + "/1", {})
        comprobar("sin token", 401, "DELETE", ruta + "/1")
    comprobar("token falso", 401, "GET", "/api/miembros", token="no-es-un-token")
    comprobar("cuerpo inválido", 400, "POST", "/api/sesion", {})
    documento = comprobar("Swagger disponible", 200, "GET", "/swagger/v1/swagger.json")
    rutas = {r.lower(): set(v) for r, v in documento["paths"].items()}
    for recurso in RECURSOS:
        assert rutas.get(f"/api/{recurso}") == {"get", "post"}, f"rutas de {recurso}: {rutas}"
        assert rutas.get(f"/api/{recurso}/{{id}}") == {"get", "put", "delete"}, f"rutas de {recurso}/id: {rutas}"
    assert rutas.get("/api/sesion") == {"post"}, "falta POST /api/sesion"
    assert "Bearer" in documento["components"]["securitySchemes"], "Swagger sin Bearer"
    assert "password_hash" not in json.dumps(documento), "Swagger expone password_hash"
    print("OK  rutas, Bearer y modelos en Swagger")


def con_bd():
    usuario, clave = os.environ.get("API_USUARIO"), os.environ.get("API_CLAVE")
    if not usuario or not clave:
        sys.exit("Defina API_USUARIO y API_CLAVE (usuario Admin), o use --sin-bd.")

    sufijo = f"{random.randrange(10**8):08d}"
    creados = []  # rutas a borrar, en orden inverso de creación
    admin = None

    def crear(recurso, cuerpo):
        respuesta = comprobar("alta", 201, "POST", f"/api/{recurso}", cuerpo, admin)
        clave_id = "id_" + {"miembros": "miembro", "documentos": "documento", "certificaciones": "certificacion",
                            "pagos": "pago", "renovaciones": "renovacion", "usuarios": "usuario"}[recurso]
        creados.append(f"/api/{recurso}/{respuesta[clave_id]}")
        return respuesta[clave_id]

    try:
        comprobar("sin token", 401, "GET", "/api/miembros")
        comprobar("login malo", 401, "POST", "/api/sesion", {"username": usuario, "password": "incorrecta-" + sufijo})
        admin = comprobar("login bueno", 200, "POST", "/api/sesion",
                          {"username": usuario, "password": clave})["accessToken"]

        miembro = {"dni": sufijo, "nombres": "Persona", "apellidos": "Ejemplo " + sufijo,
                   "fecha_nacimiento": "1990-01-01", "email": f"p{sufijo}@example.com", "estado": "Activo"}
        comprobar("DNI inválido", 400, "POST", "/api/miembros", {**miembro, "dni": "123"}, admin)
        id_miembro = crear("miembros", miembro)
        ruta = f"/api/miembros/{id_miembro}"
        comprobar("DNI duplicado", 409, "POST", "/api/miembros", miembro, admin)
        leido = comprobar("lectura", 200, "GET", ruta, token=admin)
        assert leido["dni"] == sufijo and leido["direccion"] is None, leido
        comprobar("lista", 200, "GET", "/api/miembros", token=admin)
        comprobar("edición", 204, "PUT", ruta, {**miembro, "nombres": "Editada"}, admin)
        assert comprobar("lectura editada", 200, "GET", ruta, token=admin)["nombres"] == "Editada"
        comprobar("inexistente", 404, "GET", "/api/miembros/2147483647", token=admin)
        comprobar("editar inexistente", 404, "PUT", "/api/miembros/2147483647",
                  {**miembro, "dni": f"{(int(sufijo) + 1) % 10**8:08d}"}, admin)
        comprobar("borrar inexistente", 404, "DELETE", "/api/miembros/2147483647", token=admin)

        pago = {"id_miembro": id_miembro, "monto": 50.5, "fecha_pago": "2024-01-01",
                "tipo_pago": "Efectivo", "estado": "Pendiente"}
        comprobar("monto cero", 400, "POST", "/api/pagos", {**pago, "monto": 0}, admin)
        id_pago = crear("pagos", pago)
        id_documento = crear("documentos", {"id_miembro": id_miembro, "tipo_documento": "Diploma",
                                            "documento_url": "https://example.com/d.pdf", "estado": "Activo"})
        crear("certificaciones", {"id_documento": id_documento, "tipo_certificacion": "Habilitación",
                                  "fecha_emision": "2024-01-01", "estado": "Activo"})
        crear("renovaciones", {"id_miembro": id_miembro, "id_pago": id_pago, "id_documento": id_documento,
                               "fecha_solicitud": "2024-01-01", "estado": "Pendiente"})
        for hijo in creados[1:]:
            comprobar("lectura de ligado", 200, "GET", hijo, token=admin)
        comprobar("borrar con hijos", 409, "DELETE", ruta, token=admin)

        lector = {"username": "lector" + sufijo, "rol": "User", "password": "clave-ficticia-" + sufijo}
        comprobar("sin contraseña", 400, "POST", "/api/usuarios",
                  {"username": lector["username"], "rol": "User"}, admin)
        id_lector = crear("usuarios", lector)
        comprobar("usuario duplicado", 409, "POST", "/api/usuarios", lector, admin)
        comprobar("editar sin cambiar clave", 204, "PUT", f"/api/usuarios/{id_lector}",
                  {"username": lector["username"], "rol": "User", "password": ""}, admin)
        token = comprobar("login User (conserva clave)", 200, "POST", "/api/sesion",
                          {"username": lector["username"], "password": lector["password"]})["accessToken"]
        fila = comprobar("fechas del servidor", 200, "GET", f"/api/usuarios/{id_lector}", token=admin)
        assert fila["fecha_creacion"] and fila["ultimo_acceso"], fila
        comprobar("lista de usuarios", 200, "GET", "/api/usuarios", token=admin)

        comprobar("User lee", 200, "GET", ruta, token=token)
        comprobar("User no crea", 403, "POST", "/api/miembros", miembro, token)
        comprobar("User no edita", 403, "PUT", ruta, miembro, token)
        comprobar("User no borra", 403, "DELETE", ruta, token=token)
        comprobar("User no ve usuarios", 403, "GET", "/api/usuarios", token=token)
    finally:
        for pendiente in reversed(creados):
            estado, _ = pedir("DELETE", pendiente, token=admin)
            print(f"{'OK ' if estado == 204 else 'MAL'} {estado}  DELETE {pendiente}  (limpieza)")


if __name__ == "__main__":
    argumentos = [a for a in sys.argv[1:] if a != "--sin-bd"]
    if len(argumentos) != 1:
        sys.exit(__doc__)
    base = argumentos[0].rstrip("/")
    sin_bd() if "--sin-bd" in sys.argv else con_bd()
    print("\nTodas las comprobaciones pasaron.")
