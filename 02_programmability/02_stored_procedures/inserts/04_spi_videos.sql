USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_videos
Objetivo: Alta de videos (inserta en Recursos, RecursoAutores, Videos y VideoFormatos).

Autor: Angel Eliasib Toledano Garcia | Requerimientos/RN: RF-01, RN-12, RN-13

Parámetros, tipos y valores permitidos:
  - @idRecurso NVARCHAR(20): Identificador único del recurso (ej. 'REC-030').
  - @titulo NVARCHAR(200): Título completo del video.
  - @fechaPublicacion DATE: Fecha de publicación (formato 'YYYY-MM-DD').
  - @autor NVARCHAR(120): Nombre del autor o creador del video.
  - @idVideo NVARCHAR(20): Identificador único del video (ej. 'VID-001').
  - @duracion INT: Duración del video en minutos (debe ser mayor a 0).
  - @formato NVARCHAR(40): Formato del video (ej. 'MP4', 'MKV', 'DVD', 'Blu-ray').
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idRecurso no exista previamente en Recursos (@salida = 400).
  - Valida que @idVideo no exista previamente en Videos (@salida = 400).
  - Valida que @duracion sea mayor a 0 (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_videos (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_videos 'REC-030', 'Curso de SQL Server desde cero', '2025-01-20', 'Miguel Torres', 'VID-001', 120, 'MP4', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_videos 'REC-031', 'Cápsula de Normalización', '2025-02-01', 'Elena Ruiz', 'VID-002', 1, 'MP4', @salida OUTPUT, @mensaje OUTPUT; -- duración mínima válida (1 minuto)
  - Inválida: EXEC spi_videos 'REC-032', 'Video Inválido', '2025-02-10', 'Autor Prueba', 'VID-003', 0, 'MP4', @salida OUTPUT, @mensaje OUTPUT; -- duración <= 0 (@salida = 400)
*/

CREATE PROCEDURE spi_videos
    -- Recursos
    @idRecurso NVARCHAR(20),
    @titulo NVARCHAR(200),
    @fechaPublicacion DATE,

    -- RecursoAutores
    @autor NVARCHAR(120),

    -- Videos
    @idVideo NVARCHAR(20),
    @duracion INT,

    -- VideoFormato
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

    IF EXISTS (SELECT TOP 1 * FROM Videos WHERE idVideo = @idVideo)
    BEGIN
            SET @salida = 400;
            SET @mensaje = 'El ID de Videos está duplicado';
            RETURN;
    END

    IF @duracion <= 0
    BEGIN
            SET @salida = 400;
            SET @mensaje = 'La duración del video debe ser mayor a 0';
            RETURN;
    END

    INSERT INTO Recursos VALUES (@idRecurso, @titulo, @fechaPublicacion);
    INSERT INTO RecursoAutores (autor, idRecurso_FK) VALUES (@autor, @idRecurso);
    INSERT INTO Videos VALUES (@idVideo, @duracion, @idRecurso);
    INSERT INTO VideoFormatos (formato, idVideo_FK) VALUES (@formato, @idVideo);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
