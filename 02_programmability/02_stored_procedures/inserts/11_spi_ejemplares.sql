USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_ejemplares
Objetivo: Alta de ejemplares físicos o copias asociadas a un recurso existente.

Autor: Ángel Eliasib Toledano García | Requerimientos/RN: RF-01, RN-12

Parámetros, tipos y valores permitidos:
  - @idEjemplar NVARCHAR(20): Identificador único del ejemplar (ej. 'EJE-001').
  - @numeroInventario NVARCHAR(30): Número de inventario institucional (ej. 'INV-FEI-0001').
  - @idRecurso_FK NVARCHAR(20): ID del recurso al que pertenece (debe existir en Recursos).
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el ejemplar se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idEjemplar no exista previamente en Ejemplares (@salida = 400).
  - Valida que @idRecurso_FK exista en Recursos (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_ejemplares (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_ejemplares 'EJE-001', 'INV-FEI-0001', 'REC-001', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_ejemplares 'EJE-002', 'INV-FEI-UV-XALAPA-2026-000001', 'REC-001', @salida OUTPUT, @mensaje OUTPUT; -- numeroInventario de 29 caracteres (límite 30)
  - Inválida: EXEC spi_ejemplares 'EJE-003', 'INV-FEI-0003', 'REC-999', @salida OUTPUT, @mensaje OUTPUT; -- idRecurso_FK inexistente (@salida = 400)
*/

CREATE PROCEDURE spi_ejemplares
    -- Ejemplares
    @idEjemplar NVARCHAR(20),
    @numeroInventario NVARCHAR(30),
    @idRecurso_FK NVARCHAR(20),

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Verificar si existe un id duplicado de Ejemplares
    IF EXISTS (SELECT TOP 1 * FROM Ejemplares WHERE idEjemplar = @idEjemplar)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Ejemplares está duplicado';
        RETURN;
    END

    -- Verificar que el recurso asociado exista
    IF NOT EXISTS (SELECT TOP 1 * FROM Recursos WHERE idRecurso = @idRecurso_FK)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El Recurso especificado no existe';
        RETURN;
    END

    INSERT INTO Ejemplares VALUES (@idEjemplar, @numeroInventario, @idRecurso_FK);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO