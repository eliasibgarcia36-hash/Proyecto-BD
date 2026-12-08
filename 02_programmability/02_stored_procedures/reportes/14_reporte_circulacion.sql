USE BibliotecaFEI;
GO

/* Procedimiento: dbo.sps_reporte_circulacion
Objetivo: Análisis de circulación e inventario de ejemplares por clasificación en un periodo determinado, evitando multiplicar existencias al unir préstamos.

Autor: Angel Eliasib Toledano Garcia | Requerimientos/RN: RF-06, RN-04

Parámetros, tipos y valores permitidos:
  - @fechaInicio DATE: Fecha inicial del periodo a consultar (opcional; NULL sin límite inferior).
  - @fechaFin DATE: Fecha final del periodo a consultar (opcional; NULL sin límite superior, debe ser >= @fechaInicio).
  - @soloConCirculacion BIT: 0 = incluye clasificaciones sin préstamos en el periodo (default), 1 = solo clasificaciones con al menos 1 préstamo.
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - Columnas: clasificacion, totalRecursos, totalEjemplares, totalPrestamos, prestamosActivos, prestamosDevueltos.
  - @salida = 200 y @mensaje = 'OK' cuando la consulta se ejecuta correctamente.

Validaciones, errores y permisos requeridos:
  - Si @fechaInicio y @fechaFin no son NULL, valida que @fechaFin no sea anterior a @fechaInicio (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.sps_reporte_circulacion (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC sps_reporte_circulacion '2026-11-15', '2026-12-15', 0, @salida OUTPUT, @mensaje OUTPUT; -- periodo completo con todo el inventario
  - Frontera: EXEC sps_reporte_circulacion '2026-12-01', '2026-12-01', 1, @salida OUTPUT, @mensaje OUTPUT; -- un solo día y solo clasificaciones con movimiento
  - Inválida: EXEC sps_reporte_circulacion '2026-12-15', '2026-11-15', 0, @salida OUTPUT, @mensaje OUTPUT; -- fechaFin menor a fechaInicio (@salida = 400)
*/

CREATE PROCEDURE sps_reporte_circulacion
    @fechaInicio DATE = NULL,
    @fechaFin DATE = NULL,
    @soloConCirculacion BIT = 0,

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Validar coherencia del rango de fechas
    IF @fechaInicio IS NOT NULL AND @fechaFin IS NOT NULL AND @fechaFin < @fechaInicio
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'La fecha de fin no puede ser anterior a la fecha de inicio';
        RETURN;
    END

    SELECT
        CASE
            WHEN LA.idLibroAcademico IS NOT NULL THEN 'Libro Académico'
            WHEN LR.idLibroReferencia IS NOT NULL THEN 'Libro de Referencia'
            WHEN LL.idLibroLiteratura IS NOT NULL THEN 'Libro de Literatura'
            WHEN RE.idRecursoElectronico IS NOT NULL THEN 'Recurso Electrónico'
            WHEN MC.idMaterialComplementario IS NOT NULL THEN 'Material Complementario'
            WHEN V.idVideo IS NOT NULL THEN 'Video'
            WHEN T.idTesis IS NOT NULL THEN 'Tesis'
            ELSE 'Otro'
        END AS clasificacion,
        COUNT(DISTINCT R.idRecurso) AS totalRecursos,
        COUNT(DISTINCT E.idEjemplar) AS totalEjemplares,
        COUNT(DISTINCT Circ.idDetallePrestamo) AS totalPrestamos,
        COUNT(DISTINCT CASE WHEN Circ.idDetallePrestamo IS NOT NULL AND Circ.fechaEntrega IS NULL THEN Circ.idDetallePrestamo END) AS prestamosActivos,
        COUNT(DISTINCT CASE WHEN Circ.fechaEntrega IS NOT NULL THEN Circ.idDetallePrestamo END) AS prestamosDevueltos
    FROM Recursos R
    LEFT JOIN Libros L ON R.idRecurso = L.idRecurso_FK
    LEFT JOIN LibrosAcademicos LA ON L.idLibro = LA.idLibro_FK
    LEFT JOIN LibrosReferencias LR ON L.idLibro = LR.idLibro_FK
    LEFT JOIN LibrosLiteraturas LL ON L.idLibro = LL.idLibro_FK
    LEFT JOIN RecursosElectronicos RE ON R.idRecurso = RE.idRecurso_FK
    LEFT JOIN MaterialesComplementarios MC ON R.idRecurso = MC.idRecurso_FK
    LEFT JOIN Videos V ON R.idRecurso = V.idRecurso_FK
    LEFT JOIN Tesis T ON R.idRecurso = T.idRecurso_FK
    LEFT JOIN Ejemplares E ON R.idRecurso = E.idRecurso_FK
    LEFT JOIN (
        SELECT
            DP.idDetallePrestamo,
            DP.idEjemplar_FK,
            DP.fechaEntrega
        FROM DetallePrestamos DP
        INNER JOIN Prestamos P ON DP.idPrestamo_FK = P.idPrestamo
        WHERE (@fechaInicio IS NULL OR P.fechaInicioPrestamo >= @fechaInicio)
          AND (@fechaFin IS NULL OR P.fechaInicioPrestamo <= @fechaFin)
    ) AS Circ ON E.idEjemplar = Circ.idEjemplar_FK
    GROUP BY
        CASE
            WHEN LA.idLibroAcademico IS NOT NULL THEN 'Libro Académico'
            WHEN LR.idLibroReferencia IS NOT NULL THEN 'Libro de Referencia'
            WHEN LL.idLibroLiteratura IS NOT NULL THEN 'Libro de Literatura'
            WHEN RE.idRecursoElectronico IS NOT NULL THEN 'Recurso Electrónico'
            WHEN MC.idMaterialComplementario IS NOT NULL THEN 'Material Complementario'
            WHEN V.idVideo IS NOT NULL THEN 'Video'
            WHEN T.idTesis IS NOT NULL THEN 'Tesis'
            ELSE 'Otro'
        END
    HAVING (@soloConCirculacion = 0 OR COUNT(DISTINCT Circ.idDetallePrestamo) > 0)
    ORDER BY totalPrestamos DESC, totalEjemplares DESC;

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
