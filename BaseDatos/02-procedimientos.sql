-- Procedimientos almacenados. Se puede ejecutar varias veces.
USE DBColegioProfesional;
GO

-- Miembros

CREATE OR ALTER PROCEDURE dbo.ListarMiembros
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Miembros;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ObtenerMiembro_id
    @id_miembro INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Miembros WHERE id_miembro = @id_miembro;
END;
GO

CREATE OR ALTER PROCEDURE dbo.InsertarMiembro
    @dni VARCHAR(8),
    @nombres VARCHAR(100),
    @apellidos VARCHAR(100),
    @fecha_nacimiento DATE,
    @direccion VARCHAR(255),
    @email VARCHAR(100),
    @telefono VARCHAR(15),
    @universidad VARCHAR(100),
    @titulo VARCHAR(100),
    @fecha_graduacion DATE,
    @foto_url VARCHAR(255),
    @estado VARCHAR(20),
    @fecha_registro DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT INTO dbo.Miembros (dni, nombres, apellidos, fecha_nacimiento, direccion, email, telefono, universidad, titulo, fecha_graduacion, foto_url, estado, fecha_registro)
    VALUES (@dni, @nombres, @apellidos, @fecha_nacimiento, @direccion, @email, @telefono, @universidad, @titulo, @fecha_graduacion, @foto_url, @estado, @fecha_registro);
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.ActualizarMiembro
    @id_miembro INT,
    @dni VARCHAR(8),
    @nombres VARCHAR(100),
    @apellidos VARCHAR(100),
    @fecha_nacimiento DATE,
    @direccion VARCHAR(255),
    @email VARCHAR(100),
    @telefono VARCHAR(15),
    @universidad VARCHAR(100),
    @titulo VARCHAR(100),
    @fecha_graduacion DATE,
    @foto_url VARCHAR(255),
    @estado VARCHAR(20),
    @fecha_registro DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Miembros
    SET dni = @dni,
        nombres = @nombres,
        apellidos = @apellidos,
        fecha_nacimiento = @fecha_nacimiento,
        direccion = @direccion,
        email = @email,
        telefono = @telefono,
        universidad = @universidad,
        titulo = @titulo,
        fecha_graduacion = @fecha_graduacion,
        foto_url = @foto_url,
        estado = @estado,
        fecha_registro = @fecha_registro
    WHERE id_miembro = @id_miembro;
    SELECT @@ROWCOUNT;
END;
GO

CREATE OR ALTER PROCEDURE dbo.BorrarMiembro
    @id_miembro INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DELETE FROM dbo.Miembros WHERE id_miembro = @id_miembro;
    SELECT @@ROWCOUNT;
END;
GO

-- Documentos

CREATE OR ALTER PROCEDURE dbo.ListarDocumentos
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Documentos;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ObtenerDocumento_id
    @id_documento INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Documentos WHERE id_documento = @id_documento;
END;
GO

CREATE OR ALTER PROCEDURE dbo.InsertarDocumento
    @id_miembro INT,
    @tipo_documento VARCHAR(50),
    @documento_url VARCHAR(255),
    @fecha_carga DATE,
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT INTO dbo.Documentos (id_miembro, tipo_documento, documento_url, fecha_carga, estado)
    VALUES (@id_miembro, @tipo_documento, @documento_url, @fecha_carga, @estado);
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.ActualizarDocumento
    @id_documento INT,
    @id_miembro INT,
    @tipo_documento VARCHAR(50),
    @documento_url VARCHAR(255),
    @fecha_carga DATE,
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Documentos
    SET id_miembro = @id_miembro,
        tipo_documento = @tipo_documento,
        documento_url = @documento_url,
        fecha_carga = @fecha_carga,
        estado = @estado
    WHERE id_documento = @id_documento;
    SELECT @@ROWCOUNT;
END;
GO

CREATE OR ALTER PROCEDURE dbo.BorrarDocumento
    @id_documento INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DELETE FROM dbo.Documentos WHERE id_documento = @id_documento;
    SELECT @@ROWCOUNT;
END;
GO

-- Certificaciones

CREATE OR ALTER PROCEDURE dbo.ListarCertificaciones
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Certificaciones;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ObtenerCertificacion_id
    @id_certificacion INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Certificaciones WHERE id_certificacion = @id_certificacion;
END;
GO

CREATE OR ALTER PROCEDURE dbo.InsertarCertificacion
    @id_documento INT,
    @tipo_certificacion VARCHAR(50),
    @fecha_emision DATE,
    @fecha_expiracion DATE,
    @certificado_url VARCHAR(255),
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT INTO dbo.Certificaciones (id_documento, tipo_certificacion, fecha_emision, fecha_expiracion, certificado_url, estado)
    VALUES (@id_documento, @tipo_certificacion, @fecha_emision, @fecha_expiracion, @certificado_url, @estado);
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.ActualizarCertificacion
    @id_certificacion INT,
    @id_documento INT,
    @tipo_certificacion VARCHAR(50),
    @fecha_emision DATE,
    @fecha_expiracion DATE,
    @certificado_url VARCHAR(255),
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Certificaciones
    SET id_documento = @id_documento,
        tipo_certificacion = @tipo_certificacion,
        fecha_emision = @fecha_emision,
        fecha_expiracion = @fecha_expiracion,
        certificado_url = @certificado_url,
        estado = @estado
    WHERE id_certificacion = @id_certificacion;
    SELECT @@ROWCOUNT;
END;
GO

CREATE OR ALTER PROCEDURE dbo.BorrarCertificacion
    @id_certificacion INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DELETE FROM dbo.Certificaciones WHERE id_certificacion = @id_certificacion;
    SELECT @@ROWCOUNT;
END;
GO

-- Pagos

CREATE OR ALTER PROCEDURE dbo.ListarPagos
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Pagos;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ObtenerPago_id
    @id_pago INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Pagos WHERE id_pago = @id_pago;
END;
GO

CREATE OR ALTER PROCEDURE dbo.InsertarPago
    @id_miembro INT,
    @monto DECIMAL(10, 2),
    @fecha_pago DATE,
    @tipo_pago VARCHAR(50),
    @comprobante_url VARCHAR(255),
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT INTO dbo.Pagos (id_miembro, monto, fecha_pago, tipo_pago, comprobante_url, estado)
    VALUES (@id_miembro, @monto, @fecha_pago, @tipo_pago, @comprobante_url, @estado);
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.ActualizarPago
    @id_pago INT,
    @id_miembro INT,
    @monto DECIMAL(10, 2),
    @fecha_pago DATE,
    @tipo_pago VARCHAR(50),
    @comprobante_url VARCHAR(255),
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Pagos
    SET id_miembro = @id_miembro,
        monto = @monto,
        fecha_pago = @fecha_pago,
        tipo_pago = @tipo_pago,
        comprobante_url = @comprobante_url,
        estado = @estado
    WHERE id_pago = @id_pago;
    SELECT @@ROWCOUNT;
END;
GO

CREATE OR ALTER PROCEDURE dbo.BorrarPago
    @id_pago INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DELETE FROM dbo.Pagos WHERE id_pago = @id_pago;
    SELECT @@ROWCOUNT;
END;
GO

-- Renovaciones

CREATE OR ALTER PROCEDURE dbo.ListarRenovaciones
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Renovaciones;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ObtenerRenovacion_id
    @id_renovacion INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Renovaciones WHERE id_renovacion = @id_renovacion;
END;
GO

CREATE OR ALTER PROCEDURE dbo.InsertarRenovacion
    @id_miembro INT,
    @id_pago INT,
    @id_documento INT,
    @fecha_solicitud DATE,
    @fecha_aprobacion DATE,
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT INTO dbo.Renovaciones (id_miembro, id_pago, id_documento, fecha_solicitud, fecha_aprobacion, estado)
    VALUES (@id_miembro, @id_pago, @id_documento, @fecha_solicitud, @fecha_aprobacion, @estado);
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.ActualizarRenovacion
    @id_renovacion INT,
    @id_miembro INT,
    @id_pago INT,
    @id_documento INT,
    @fecha_solicitud DATE,
    @fecha_aprobacion DATE,
    @estado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Renovaciones
    SET id_miembro = @id_miembro,
        id_pago = @id_pago,
        id_documento = @id_documento,
        fecha_solicitud = @fecha_solicitud,
        fecha_aprobacion = @fecha_aprobacion,
        estado = @estado
    WHERE id_renovacion = @id_renovacion;
    SELECT @@ROWCOUNT;
END;
GO

CREATE OR ALTER PROCEDURE dbo.BorrarRenovacion
    @id_renovacion INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DELETE FROM dbo.Renovaciones WHERE id_renovacion = @id_renovacion;
    SELECT @@ROWCOUNT;
END;
GO

-- Usuarios

CREATE OR ALTER PROCEDURE dbo.ListarUsuarios
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Usuarios;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ObtenerUsuario_id
    @id_usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Usuarios WHERE id_usuario = @id_usuario;
END;
GO

CREATE OR ALTER PROCEDURE dbo.InsertarUsuario
    @id_miembro INT,
    @username VARCHAR(50),
    @password_hash VARCHAR(255),
    @rol VARCHAR(20),
    @fecha_creacion DATE,
    @ultimo_acceso DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    INSERT INTO dbo.Usuarios (id_miembro, username, password_hash, rol, fecha_creacion, ultimo_acceso)
    VALUES (@id_miembro, @username, @password_hash, @rol, @fecha_creacion, @ultimo_acceso);
    SELECT CAST(SCOPE_IDENTITY() AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.ActualizarUsuario
    @id_usuario INT,
    @id_miembro INT,
    @username VARCHAR(50),
    @password_hash VARCHAR(255),
    @rol VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Usuarios
    SET id_miembro = @id_miembro,
        username = @username,
        password_hash = COALESCE(@password_hash, password_hash),
        rol = @rol
    WHERE id_usuario = @id_usuario;
    SELECT @@ROWCOUNT;
END;
GO

CREATE OR ALTER PROCEDURE dbo.BorrarUsuario
    @id_usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DELETE FROM dbo.Usuarios WHERE id_usuario = @id_usuario;
    SELECT @@ROWCOUNT;
END;
GO

-- Inicio de sesión

CREATE OR ALTER PROCEDURE dbo.ObtenerUsuario_username
    @username VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SELECT * FROM dbo.Usuarios WHERE username = @username;
END;
GO

CREATE OR ALTER PROCEDURE dbo.ActualizarAcceso_usuario
    @id_usuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    UPDATE dbo.Usuarios SET ultimo_acceso = CAST(GETDATE() AS DATE) WHERE id_usuario = @id_usuario;
END;
GO
