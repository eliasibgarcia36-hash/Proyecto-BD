USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_sanciones
Objetivo: Alta de sanciones asociadas a un detalle de préstamo.

Autor: Ángel Eliasib Toledano García | Requerimientos/RN: RF-04, RN-08, RN-09

Parámetros, tipos y valores permitidos:
  - @idSancion NVARCHAR(20): Identificador único de la sanción (ej. 'SAN-001').
  - @fechaInicio DATE: Fecha de inicio de la sanción (formato 'YYYY-MM-DD').
  - @fechaFin DATE: Fecha de fin de la sanción (opcional, permite NULL; si se indica debe ser >= @fechaInicio).
  - @idDetallePrestamo_FK INT: ID del detalle de préstamo asociado (debe existir en DetallePrestamos).
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idSancion no exista previamente en Sanciones (@salida = 400).
  - Valida que @idDetallePrestamo_FK exista en DetallePrestamos (@salida = 400).
  - Valida que @fechaFin sea NULL o mayor o igual a @fechaInicio (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_sanciones (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_sanciones 'SAN-001', '2026-12-05', '2026-12-12', 1, @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_sanciones 'SAN-002', '2026-12-05', '2026-12-05', 1, @salida OUTPUT, @mensaje OUTPUT; -- fechaFin igual a fechaInicio
  - Inválida: EXEC spi_sanciones 'SAN-003', '2026-12-10', '2026-12-05', 1, @salida OUTPUT, @mensaje OUTPUT; -- fechaFin menor a fechaInicio (@salida = 400)
*/

CREATE PROCEDURE spi_sanciones
    -- Sanciones
    @idSancion NVARCHAR(20),
    @fechaInicio DATE,
    @fechaFin DATE = NULL,
    @idDetallePrestamo_FK INT,

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Verificar si existe un id duplicado de Sanciones
    IF EXISTS (SELECT TOP 1 * FROM Sanciones WHERE idSancion = @idSancion)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Sanciones está duplicado';
        RETURN;
    END

    -- Verificar que el detalle de préstamo asociado exista
    IF NOT EXISTS (SELECT TOP 1 * FROM DetallePrestamos WHERE idDetallePrestamo = @idDetallePrestamo_FK)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El Detalle de Préstamo especificado no existe';
        RETURN;
    END

    -- Verificar restricción CHECK de fechas
    IF @fechaFin IS NOT NULL AND @fechaFin < @fechaInicio
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'La fecha de fin no puede ser anterior a la fecha de inicio';
        RETURN;
    END

    INSERT INTO Sanciones VALUES (@idSancion, @fechaInicio, @fechaFin, @idDetallePrestamo_FK);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO