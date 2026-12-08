USE BibliotecaFEI;
GO

/* Procedimiento: dbo.sps_reporte_prestamos_usuario
Objetivo: Préstamos por usuario; permite filtrar por usuario específico y decidir si se incluyen o excluyen usuarios sin préstamos.

Autor: Diego Tristan Altamira Hernandez | Requerimientos/RN: RF-05, RN-04

Parámetros, tipos y valores permitidos:
  - @idUsuario NVARCHAR(20): ID del usuario a consultar (opcional; NULL muestra todos los usuarios).
  - @incluirSinPrestamos BIT: 1 = incluye usuarios con 0 préstamos (default), 0 = solo usuarios con al menos 1 préstamo.
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - Columnas: idUsuario, nombreCompleto, region, totalPrestamos, totalEjemplares, ejemplaresPendientes, ultimoPrestamo.
  - @salida = 200 y @mensaje = 'OK' cuando la consulta se ejecuta correctamente.

Validaciones, errores y permisos requeridos:
  - Si @idUsuario no es NULL, valida que exista en Usuarios (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.sps_reporte_prestamos_usuario (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC sps_reporte_prestamos_usuario NULL, 1, @salida OUTPUT, @mensaje OUTPUT; -- todos los usuarios, incluyendo sin préstamos
  - Frontera: EXEC sps_reporte_prestamos_usuario 'USR-100', 0, @salida OUTPUT, @mensaje OUTPUT; -- usuario específico excluyendo si tiene 0 préstamos
  - Inválida: EXEC sps_reporte_prestamos_usuario 'USR-999', 1, @salida OUTPUT, @mensaje OUTPUT; -- usuario inexistente (@salida = 400)
*/

CREATE PROCEDURE sps_reporte_prestamos_usuario
    @idUsuario NVARCHAR(20) = NULL,
    @incluirSinPrestamos BIT = 1,

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Si se especifica un usuario, validar que exista
    IF @idUsuario IS NOT NULL AND NOT EXISTS (SELECT TOP 1 * FROM Usuarios WHERE idUsuario = @idUsuario)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El Usuario especificado no existe';
        RETURN;
    END

    SELECT
        U.idUsuario,
        CONCAT(U.nombres, ' ', U.apellidoPat, ISNULL(' ' + U.apellidoMat, '')) AS nombreCompleto,
        U.region,
        COUNT(DISTINCT P.idPrestamo) AS totalPrestamos,
        COUNT(DP.idDetallePrestamo) AS totalEjemplares,
        SUM(CASE WHEN DP.idDetallePrestamo IS NOT NULL AND DP.fechaEntrega IS NULL THEN 1 ELSE 0 END) AS ejemplaresPendientes,
        MAX(P.fechaInicioPrestamo) AS ultimoPrestamo
    FROM Usuarios U
    LEFT JOIN Prestamos P
        ON U.idUsuario = P.idUsuario_FK
    LEFT JOIN DetallePrestamos DP
        ON P.idPrestamo = DP.idPrestamo_FK
    WHERE (@idUsuario IS NULL OR U.idUsuario = @idUsuario)
    GROUP BY
        U.idUsuario,
        U.nombres,
        U.apellidoPat,
        U.apellidoMat,
        U.region
    HAVING (@incluirSinPrestamos = 1 OR COUNT(DISTINCT P.idPrestamo) > 0)
    ORDER BY totalPrestamos DESC, U.idUsuario ASC;

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
