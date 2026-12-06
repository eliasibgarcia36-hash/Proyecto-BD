USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_materiales_complementarios
Objetivo: Alta de materiales complementarios (inserta en Recursos, RecursoAutores y MaterialesComplementarios).

Autor: Diego Tristan Altamira Hernandez | Requerimientos/RN: RF-01, RN-12, RN-13

Parámetros, tipos y valores permitidos:
  - @idRecurso NVARCHAR(20): Identificador único del recurso (ej. 'REC-020').
  - @titulo NVARCHAR(200): Título completo del material complementario.
  - @fechaPublicacion DATE: Fecha de publicación (formato 'YYYY-MM-DD').
  - @autor NVARCHAR(120): Nombre del autor del material.
  - @idMaterialComplementario NVARCHAR(20): Identificador único del material (ej. 'MAT-001').
  - @tipoMaterial NVARCHAR(60): Tipo de material (ej. 'Mapa', 'CD-ROM', 'Guía de laboratorio', 'Diapositivas').
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idRecurso no exista previamente en Recursos (@salida = 400).
  - Valida que @idMaterialComplementario no exista previamente en MaterialesComplementarios (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_materiales_complementarios (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_materiales_complementarios 'REC-020', 'Prácticas de SQL Server', '2025-02-15', 'Laura Gómez', 'MAT-001', 'Guía de laboratorio', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_materiales_complementarios 'REC-021', 'Kit de Redes', '2025-03-01', 'Roberto Díaz', 'MAT-002', 'Manual impreso con diagramas de topologías de red local', @salida OUTPUT, @mensaje OUTPUT; -- tipoMaterial cercano al límite de 60 caracteres
  - Inválida: EXEC spi_materiales_complementarios 'REC-020', 'Material Duplicado', '2025-04-01', 'Autor Prueba', 'MAT-003', 'CD-ROM', @salida OUTPUT, @mensaje OUTPUT; -- idRecurso duplicado (@salida = 400)
*/

CREATE PROCEDURE spi_materiales_complementarios
    -- Recursos
    @idRecurso NVARCHAR(20),
    @titulo NVARCHAR(200),
    @fechaPublicacion DATE,

    -- RecursoAutores
    @autor NVARCHAR(120),

    -- MaterialesComplementarios
    @idMaterialComplementario NVARCHAR(20),
    @tipoMaterial NVARCHAR(60),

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

    IF EXISTS (SELECT TOP 1 * FROM MaterialesComplementarios WHERE idMaterialComplementario = @idMaterialComplementario)
    BEGIN
            SET @salida = 400;
            SET @mensaje = 'El ID de MaterialesComplementarios está duplicado';
            RETURN;
    END

    INSERT INTO Recursos VALUES (@idRecurso, @titulo, @fechaPublicacion);
    INSERT INTO RecursoAutores (autor, idRecurso_FK) VALUES (@autor, @idRecurso);
    INSERT INTO MaterialesComplementarios VALUES (@idMaterialComplementario, @tipoMaterial, @idRecurso);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO