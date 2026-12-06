USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_tesis
Objetivo: Alta de tesis (inserta en Recursos, RecursoAutores, Tesis, TesisInstituciones y TesisDirectores).

Autor: Ángel Eliasib Toledano García | Requerimientos/RN: RF-01, RN-12, RN-13

Parámetros, tipos y valores permitidos:
  - @idRecurso NVARCHAR(20): Identificador único del recurso (ej. 'REC-060').
  - @titulo NVARCHAR(200): Título completo de la tesis.
  - @fechaPublicacion DATE: Fecha de publicación o titulación (formato 'YYYY-MM-DD').
  - @autor NVARCHAR(120): Nombre del autor (tesista).
  - @idTesis NVARCHAR(20): Identificador único de la tesis (ej. 'TES-001').
  - @institucion NVARCHAR(120): Institución que avala la tesis (ej. 'Universidad Veracruzana').
  - @directorTesis NVARCHAR(120): Nombre del director de tesis.
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idRecurso no exista previamente en Recursos (@salida = 400).
  - Valida que @idTesis no exista previamente en Tesis (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_tesis (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_tesis 'REC-060', 'Sistema de gestión bibliotecaria con SQL Server', '2025-06-15', 'María Fernández', 'TES-001', 'Universidad Veracruzana', 'Dr. Juan Carlos Pérez', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_tesis 'REC-061', 'Análisis de rendimiento en bases de datos relacionales', '2026-01-10', 'Pedro Morales', 'TES-002', 'Facultad de Estadística e Informática - Universidad Veracruzana, Región Xalapa', 'Dra. Patricia Luna', @salida OUTPUT, @mensaje OUTPUT;
  - Inválida: EXEC spi_tesis 'REC-060', 'Tesis Duplicada', '2026-02-01', 'Autor Prueba', 'TES-003', 'Universidad Veracruzana', 'Dr. Prueba', @salida OUTPUT, @mensaje OUTPUT; -- idRecurso duplicado (@salida = 400)
*/

CREATE PROCEDURE spi_tesis
    -- Recursos
    @idRecurso NVARCHAR(20),
    @titulo NVARCHAR(200),
    @fechaPublicacion DATE,

    -- RecursoAutores
    @autor NVARCHAR(120),

    -- Tesis
    @idTesis NVARCHAR(20),

    -- TesisInstituciones
    @institucion NVARCHAR(120),

    -- TesisDirectores
    @directorTesis NVARCHAR(120),

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Verificar si existe un id duplicado de Recursos
    IF EXISTS (SELECT TOP 1 * FROM Recursos WHERE idRecurso = @idRecurso)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Recursos está duplicado';
        RETURN;
    END

    -- Verificar si existe un id duplicado de Tesis
    IF EXISTS (SELECT TOP 1 * FROM Tesis WHERE idTesis = @idTesis)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Tesis está duplicado';
        RETURN;
    END

    INSERT INTO Recursos VALUES (@idRecurso, @titulo, @fechaPublicacion);
    INSERT INTO RecursoAutores (autor, idRecurso_FK) VALUES (@autor, @idRecurso);
    INSERT INTO Tesis VALUES (@idTesis, @idRecurso);
    INSERT INTO TesisInstituciones (institucion, idTesis_FK) VALUES (@institucion, @idTesis);
    INSERT INTO TesisDirectores (directorTesis, idTesis_FK) VALUES (@directorTesis, @idTesis);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO