-- Datos ficticios de ejemplo (opcional). No crea usuarios: use "dotnet run -- crear-admin <usuario>".
USE DBColegioProfesional;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Miembros WHERE dni = '00000001')
BEGIN
    DECLARE @miembro INT, @documento INT, @pago INT;

    INSERT INTO dbo.Miembros (dni, nombres, apellidos, fecha_nacimiento, direccion, email, telefono,
                              universidad, titulo, fecha_graduacion, foto_url, estado, fecha_registro)
    VALUES ('00000001', 'Persona', 'Ejemplo', '1990-01-01', 'Calle Ejemplo 123', 'persona@example.com', '000000000',
            'Universidad de Ejemplo', 'Título de Ejemplo', '2015-12-01', 'https://example.com/foto.jpg',
            'Activo', '2024-01-01');
    SET @miembro = SCOPE_IDENTITY();

    INSERT INTO dbo.Documentos (id_miembro, tipo_documento, documento_url, fecha_carga, estado)
    VALUES (@miembro, 'Diploma', 'https://example.com/diploma.pdf', '2024-01-01', 'Activo');
    SET @documento = SCOPE_IDENTITY();

    INSERT INTO dbo.Certificaciones (id_documento, tipo_certificacion, fecha_emision, fecha_expiracion, certificado_url, estado)
    VALUES (@documento, 'Habilitación', '2024-01-01', '2025-01-01', 'https://example.com/certificado.pdf', 'Activo');

    INSERT INTO dbo.Pagos (id_miembro, monto, fecha_pago, tipo_pago, comprobante_url, estado)
    VALUES (@miembro, 100.00, '2024-01-01', 'Transferencia', 'https://example.com/comprobante.pdf', 'Aprobado');
    SET @pago = SCOPE_IDENTITY();

    INSERT INTO dbo.Renovaciones (id_miembro, id_pago, id_documento, fecha_solicitud, fecha_aprobacion, estado)
    VALUES (@miembro, @pago, @documento, '2024-01-01', NULL, 'Pendiente');
END;
GO
