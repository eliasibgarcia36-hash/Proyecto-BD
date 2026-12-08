USE BibliotecaFEI;

GO

/* Procedimiento: dbo.spi_recursos_electronicos
Objetivo: Alta de recursos electrónicos (inserta en Recursos, RecursoAutores, RecursosElectronicos y RecursoElectronicoFormatos).

Autor: Angel Eliasib Toledano García | Requerimientos/RN: RF-01, RN-12, RN-13

Parámetros, tipos y valores permitidos:
  - @idRecurso NVARCHAR(20): Identificador único del recurso (ej. 'REC-010').
  - @titulo NVARCHAR(200): Título completo del recurso electrónico.
  - @fechaPublicacion DATE: Fecha de publicación (formato 'YYYY-MM-DD').
  - @autor NVARCHAR(120): Nombre del autor del recurso.
  - @idRecursoElectronico NVARCHAR(20): Identificador único del recurso electrónico (ej. 'REL-001').
  - @tipoRecurso NVARCHAR(60): Tipo de recurso (ej. 'Artículo', 'E-book', 'Revista digital').
  - @formato NVARCHAR(40): Formato del archivo (ej. 'PDF', 'EPUB', 'HTML').
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idRecurso no exista previamente en Recursos (@salida = 400).
  - Valida que @idRecursoElectronico no exista previamente en RecursosElectronicos (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_recursos_electronicos (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_recursos_electronicos 'REC-010', 'Introducción a SQL Server', '2024-03-10', 'Carlos Mendoza', 'REL-001', 'E-book', 'PDF', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_recursos_electronicos 'REC-011', 'Guía de Normalización', '2025-01-01', 'Ana López', 'REL-002', 'Manual técnico de arquitectura de sistemas en la nube', 'EPUB', @salida OUTPUT, @mensaje OUTPUT; -- tipoRecurso cercano al límite de 60 caracteres
  - Inválida: EXEC spi_recursos_electronicos 'REC-010', 'Recurso Duplicado', '2024-05-01', 'Autor Prueba', 'REL-003', 'Artículo', 'PDF', @salida OUTPUT, @mensaje OUTPUT; -- idRecurso duplicado (@salida = 400)
*/

CREATE PROCEDURE spi_recursos_electronicos
    -- Recursos
    @idRecurso NVARCHAR(20),
    @titulo NVARCHAR(200),
    @fechaPublicacion DATE,

    -- RecursoAutores
    @autor NVARCHAR(120),

    -- Electronicos
    @idRecursoElectronico NVARCHAR(20),
    @tipoRecurso NVARCHAR(60),

    -- ElectronicoFormatos
    @formato NVARCHAR(40),

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT

AS
BEGIN
    IF EXISTS (SELECT TOP 1 * FROM Recursos WHERE idRecurso = @idRecurso)
    BEGIN
            SET @salida = 400;
            SET @mensaje = 'El ID de Recursos está duplicado';
            RETURN;
    END

    IF EXISTS (SELECT TOP 1 * FROM RecursosElectronicos WHERE idRecursoElectronico = @idRecursoElectronico)
    BEGIN
            SET @salida = 400;
            SET @mensaje = 'El ID de RecursosElectronicos está duplicado';
            RETURN;
    END

    INSERT INTO Recursos VALUES (@idRecurso, @titulo, @fechaPublicacion);
    INSERT INTO RecursoAutores (autor, idRecurso_FK) VALUES (@autor, @idRecurso);
    INSERT INTO RecursosElectronicos VALUES (@idRecursoElectronico, @tipoRecurso, @idRecurso);
    INSERT INTO RecursoElectronicoFormatos (formato, idRecursoElectronico_FK) VALUES (@formato, @idRecursoElectronico);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
