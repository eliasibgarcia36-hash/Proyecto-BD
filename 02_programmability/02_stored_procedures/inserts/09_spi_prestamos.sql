USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_prestamos
Objetivo: Alta de préstamos (inserta en Prestamos y en DetallePrestamos).

Autor: Diego Tristan Altamira Hernandez  | Requerimientos/RN: RF-03, RN-04, RN-05

Parámetros, tipos y valores permitidos:
  - @idPrestamo NVARCHAR(20): Identificador único del préstamo (ej. 'PRE-001').
  - @fechaInicioPrestamo DATE: Fecha de inicio (debe estar entre '2026-11-15' y '2026-12-15').
  - @idUsuario_FK NVARCHAR(20): ID del usuario (debe existir en Usuarios).
  - @estadoRecurso NVARCHAR(30): Estado físico del ejemplar (default 'Bueno').
  - @prorroga BIT: Indica si tiene prórroga (0 = No, 1 = Sí; default 0).
  - @fechaEntrega DATE: Fecha de entrega real (opcional, default NULL).
  - @idEjemplar_FK NVARCHAR(20): ID del ejemplar prestado (debe existir en Ejemplares).
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el préstamo y su detalle se insertan correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idPrestamo no exista previamente en Prestamos (@salida = 400).
  - Valida que @idUsuario_FK exista en Usuarios (@salida = 400).
  - Valida que @idEjemplar_FK exista en Ejemplares (@salida = 400).
  - Valida que @fechaInicioPrestamo esté entre '2026-11-15' y '2026-12-15' (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_prestamos (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_prestamos 'PRE-001', '2026-12-01', 'USR-100', 'Bueno', 0, NULL, 'EJE-001', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_prestamos 'PRE-002', '2026-11-15', 'USR-100', 'Bueno', 0, NULL, 'EJE-002', @salida OUTPUT, @mensaje OUTPUT; -- fecha mínima permitida
  - Inválida: EXEC spi_prestamos 'PRE-003', '2026-12-20', 'USR-100', 'Bueno', 0, NULL, 'EJE-001', @salida OUTPUT, @mensaje OUTPUT; -- fecha fuera de rango (@salida = 400)
*/

CREATE PROCEDURE spi_prestamos
    -- Prestamos
    @idPrestamo NVARCHAR(20),
    @fechaInicioPrestamo DATE,
    @idUsuario_FK NVARCHAR(20),

    -- DetallePrestamos
    @estadoRecurso NVARCHAR(30) = 'Bueno',
    @prorroga BIT = 0,
    @fechaEntrega DATE = NULL,
    @idEjemplar_FK NVARCHAR(20),

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Verificar si existe un id duplicado de Prestamos
    IF EXISTS (SELECT TOP 1 * FROM Prestamos WHERE idPrestamo = @idPrestamo)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Prestamos está duplicado';
        RETURN;
    END

    -- Verificar que el usuario exista
    IF NOT EXISTS (SELECT TOP 1 * FROM Usuarios WHERE idUsuario = @idUsuario_FK)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El Usuario especificado no existe';
        RETURN;
    END

    -- Verificar que el ejemplar exista
    IF NOT EXISTS (SELECT TOP 1 * FROM Ejemplares WHERE idEjemplar = @idEjemplar_FK)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El Ejemplar especificado no existe';
        RETURN;
    END

    -- Verificar restricción CHECK de fechaInicioPrestamo
    IF @fechaInicioPrestamo < '2026-11-15' OR @fechaInicioPrestamo > '2026-12-15'
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'La fecha de inicio del préstamo debe estar entre 2026-11-15 y 2026-12-15';
        RETURN;
    END

    INSERT INTO Prestamos VALUES (@idPrestamo, @fechaInicioPrestamo, @idUsuario_FK);
    INSERT INTO DetallePrestamos (estadoRecurso, prorroga, fechaEntrega, idPrestamo_FK, idEjemplar_FK)
    VALUES (@estadoRecurso, @prorroga, @fechaEntrega, @idPrestamo, @idEjemplar_FK);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
