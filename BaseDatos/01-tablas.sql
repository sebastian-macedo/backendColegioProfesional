-- Crea la base y las tablas solo si no existen. No borra nada.
IF DB_ID('DBColegioProfesional') IS NULL
    CREATE DATABASE DBColegioProfesional;
GO
USE DBColegioProfesional;
GO

IF OBJECT_ID('dbo.Miembros', 'U') IS NULL
CREATE TABLE dbo.Miembros (
    id_miembro INT IDENTITY(1,1) PRIMARY KEY,
    dni VARCHAR(8) NOT NULL CONSTRAINT UQ_Miembros_dni UNIQUE,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    direccion VARCHAR(255),
    email VARCHAR(100),
    telefono VARCHAR(15),
    universidad VARCHAR(100),
    titulo VARCHAR(100),
    fecha_graduacion DATE,
    foto_url VARCHAR(255),
    estado VARCHAR(20) NOT NULL,
    fecha_registro DATE
);
GO

IF OBJECT_ID('dbo.Documentos', 'U') IS NULL
CREATE TABLE dbo.Documentos (
    id_documento INT IDENTITY(1,1) PRIMARY KEY,
    id_miembro INT NOT NULL,
    tipo_documento VARCHAR(50) NOT NULL,
    documento_url VARCHAR(255) NOT NULL,
    fecha_carga DATE,
    estado VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_miembro) REFERENCES dbo.Miembros(id_miembro)
);
GO

IF OBJECT_ID('dbo.Certificaciones', 'U') IS NULL
CREATE TABLE dbo.Certificaciones (
    id_certificacion INT IDENTITY(1,1) PRIMARY KEY,
    id_documento INT NOT NULL,
    tipo_certificacion VARCHAR(50) NOT NULL,
    fecha_emision DATE NOT NULL,
    fecha_expiracion DATE,
    certificado_url VARCHAR(255),
    estado VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_documento) REFERENCES dbo.Documentos(id_documento)
);
GO

IF OBJECT_ID('dbo.Pagos', 'U') IS NULL
CREATE TABLE dbo.Pagos (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    id_miembro INT NOT NULL,
    monto DECIMAL(10, 2) NOT NULL,
    fecha_pago DATE NOT NULL,
    tipo_pago VARCHAR(50) NOT NULL,
    comprobante_url VARCHAR(255),
    estado VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_miembro) REFERENCES dbo.Miembros(id_miembro)
);
GO

IF OBJECT_ID('dbo.Renovaciones', 'U') IS NULL
CREATE TABLE dbo.Renovaciones (
    id_renovacion INT IDENTITY(1,1) PRIMARY KEY,
    id_miembro INT NOT NULL,
    id_pago INT NOT NULL,
    id_documento INT NOT NULL,
    fecha_solicitud DATE NOT NULL,
    fecha_aprobacion DATE,
    estado VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_miembro) REFERENCES dbo.Miembros(id_miembro),
    FOREIGN KEY (id_pago) REFERENCES dbo.Pagos(id_pago),
    FOREIGN KEY (id_documento) REFERENCES dbo.Documentos(id_documento)
);
GO

IF OBJECT_ID('dbo.Usuarios', 'U') IS NULL
CREATE TABLE dbo.Usuarios (
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,
    id_miembro INT,
    username VARCHAR(50) NOT NULL CONSTRAINT UQ_Usuarios_username UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL,
    fecha_creacion DATE,
    ultimo_acceso DATE,
    FOREIGN KEY (id_miembro) REFERENCES dbo.Miembros(id_miembro)
);
GO
