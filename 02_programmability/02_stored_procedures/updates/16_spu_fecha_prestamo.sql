USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spa_fecha_prestamo
Objetivo: Actualizar fecha de préstamo y recalcular plazos/estatus conforme a reglas (7 días base, 14 días con prórroga).

Autor: Abraham Hernández Quintero | Requerimientos/RN: RF-03, RN-04, RN-05

Parámetros, tipos y valores permitidos:
  - @idPrestamo NVARCHAR(20): Identificador del préstamo a actualizar (debe existir en Prestamos).
  - @nuevaFechaInicio DATE: Nueva fecha de inicio del préstamo (debe estar entre '2026-11-15' y '2026-12-15').
  - @prorroga BIT: Opcional; 1 = activar prórroga, 0 = quitar prórroga, NULL = conservar el valor actual en DetallePrestamos.
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - Devuelve el resumen recalculado: idPrestamo, idDetallePrestamo, idEjemplar_FK, fechaInicioPrestamo, prorroga, fechaLimiteCalculada, fechaEntrega, estatusCalculado.
  - @salida = 200 y @mensaje = 'OK' cuando la actualización se realiza correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idPrestamo exista en Prestamos (@salida = 400).
  - Valida que @nuevaFechaInicio esté entre '2026-11-15' y '2026-12-15' (@salida = 400).
  - Valida que @nuevaFechaInicio no sea posterior a una fechaEntrega ya registrada en DetallePrestamos (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spa_fecha_prestamo (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC dbo.spa_fecha_prestamo 'PRE-001', '2026-12-02', 1, @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC dbo.spa_fecha_prestamo 'PRE-001', '2026-12-15', NULL, @salida OUTPUT, @mensaje OUTPUT; -- fecha máxima permitida conservando prórroga actual
  - Inválida: EXEC dbo.spa_fecha_prestamo 'PRE-001', '2026-12-20', 0, @salida OUTPUT, @mensaje OUTPUT; -- fecha fuera de rango (@salida = 400)

Ejemplo de invocación a completar en notebook:
DECLARE @salida INT, @mensaje NVARCHAR(MAX);
EXEC dbo.spa_fecha_prestamo 'PRE-001', '2026-12-02', 1, @salida OUTPUT, @mensaje OUTPUT;
SELECT @salida AS salida, @mensaje AS mensaje;
*/

CREATE PROCEDURE dbo.spa_fecha_prestamo
    @idPrestamo NVARCHAR(20),
    @nuevaFechaInicio DATE,
    @prorroga BIT = NULL,

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Validar que el préstamo exista
    IF NOT EXISTS (SELECT TOP 1 * FROM Prestamos WHERE idPrestamo = @idPrestamo)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El Préstamo especificado no existe';
        RETURN;
    END

    -- Validar restricción CHECK de fechaInicioPrestamo
    IF @nuevaFechaInicio < '2026-11-15' OR @nuevaFechaInicio > '2026-12-15'
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'La nueva fecha de inicio debe estar entre 2026-11-15 y 2026-12-15';
        RETURN;
    END

    -- Validar coherencia contra entregas ya registradas
    IF EXISTS (
        SELECT TOP 1 *
        FROM DetallePrestamos
        WHERE idPrestamo_FK = @idPrestamo
          AND fechaEntrega IS NOT NULL
          AND fechaEntrega < @nuevaFechaInicio
    )
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'La nueva fecha de inicio no puede ser posterior a una fecha de entrega ya registrada';
        RETURN;
    END

    -- Actualizar fecha de préstamo
    UPDATE Prestamos
    SET fechaInicioPrestamo = @nuevaFechaInicio
    WHERE idPrestamo = @idPrestamo;

    -- Actualizar prórroga solo en ejemplares aún no devueltos (si se especificó)
    IF @prorroga IS NOT NULL
    BEGIN
        UPDATE DetallePrestamos
        SET prorroga = @prorroga
        WHERE idPrestamo_FK = @idPrestamo
          AND fechaEntrega IS NULL;
    END

    -- Devolver plazos y estatus recalculados
    SELECT
        P.idPrestamo,
        DP.idDetallePrestamo,
        DP.idEjemplar_FK,
        P.fechaInicioPrestamo,
        DP.prorroga,
        DATEADD(DAY, CASE WHEN DP.prorroga = 1 THEN 14 ELSE 7 END, P.fechaInicioPrestamo) AS fechaLimiteCalculada,
        DP.fechaEntrega,
        CASE
            WHEN DP.fechaEntrega IS NOT NULL THEN 'Devuelto'
            WHEN CAST(GETDATE() AS DATE) > DATEADD(DAY, CASE WHEN DP.prorroga = 1 THEN 14 ELSE 7 END, P.fechaInicioPrestamo) THEN 'Vencido'
            ELSE 'Vigente'
        END AS estatusCalculado
    FROM Prestamos P
    INNER JOIN DetallePrestamos DP ON P.idPrestamo = DP.idPrestamo_FK
    WHERE P.idPrestamo = @idPrestamo;

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
