USE BibliotecaFEI;
GO

/* Procedimiento: dbo.sps_reporte_adeudos_alumnos
Objetivo: Auditoría y adeudos totales por multas en alumnos; define fecha de corte, cálculo de saldo y tratamiento de sanciones pagadas según el modelo.

Autor: Abraham Hernández Quintero  | Requerimientos/RN: RF-07, RN-08, RN-09

Parámetros, tipos y valores permitidos:
  - @fechaCorte DATE: Fecha de corte para evaluar sanciones vigentes y pagadas (opcional; NULL usa la fecha actual).
  - @tarifaDiaria DECIMAL(10,2): Tarifa diaria aplicada para estimar el saldo (default 10.00; debe ser >= 0).
  - @incluirPagadas BIT: 0 = solo alumnos con sanciones vigentes/adeudo al corte (default), 1 = incluye también alumnos con sanciones ya pagadas/cumplidas.
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - Columnas: idAlumno, matricula, nombreCompleto, carrera, semestre, totalSanciones, sancionesVigentes, sancionesPagadas, diasAdeudo, saldoPendiente, montoPagado.
  - @salida = 200 y @mensaje = 'OK' cuando la consulta se ejecuta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @tarifaDiaria sea mayor o igual a 0 (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.sps_reporte_adeudos_alumnos (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC sps_reporte_adeudos_alumnos '2026-12-15', 10.00, 0, @salida OUTPUT, @mensaje OUTPUT; -- solo alumnos con adeudo vigente al corte
  - Frontera: EXEC sps_reporte_adeudos_alumnos '2026-12-15', 0.00, 1, @salida OUTPUT, @mensaje OUTPUT; -- tarifa 0.00 e incluyendo sanciones pagadas
  - Inválida: EXEC sps_reporte_adeudos_alumnos '2026-12-15', -5.00, 0, @salida OUTPUT, @mensaje OUTPUT; -- tarifa negativa (@salida = 400)
*/

CREATE PROCEDURE sps_reporte_adeudos_alumnos
    @fechaCorte DATE = NULL,
    @tarifaDiaria DECIMAL(10,2) = 10.00,
    @incluirPagadas BIT = 0,

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Validar que la tarifa diaria no sea negativa
    IF @tarifaDiaria < 0
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'La tarifa diaria no puede ser negativa';
        RETURN;
    END

    -- Si no se especifica fecha de corte, usar la fecha actual
    IF @fechaCorte IS NULL
    BEGIN
        SET @fechaCorte = CAST(GETDATE() AS DATE);
    END

    SELECT
        A.idAlumno,
        A.matricula,
        CONCAT(U.nombres, ' ', U.apellidoPat, ISNULL(' ' + U.apellidoMat, '')) AS nombreCompleto,
        A.carrera,
        A.semestre,
        COUNT(S.idSancion) AS totalSanciones,
        SUM(CASE WHEN S.fechaFin IS NULL OR S.fechaFin > @fechaCorte THEN 1 ELSE 0 END) AS sancionesVigentes,
        SUM(CASE WHEN S.fechaFin IS NOT NULL AND S.fechaFin <= @fechaCorte THEN 1 ELSE 0 END) AS sancionesPagadas,
        SUM(CASE WHEN S.fechaFin IS NULL OR S.fechaFin > @fechaCorte THEN DATEDIFF(DAY, S.fechaInicio, @fechaCorte) ELSE 0 END) AS diasAdeudo,
        CAST(SUM(CASE WHEN S.fechaFin IS NULL OR S.fechaFin > @fechaCorte THEN DATEDIFF(DAY, S.fechaInicio, @fechaCorte) * @tarifaDiaria ELSE 0 END) AS DECIMAL(10,2)) AS saldoPendiente,
        CAST(SUM(CASE WHEN S.fechaFin IS NOT NULL AND S.fechaFin <= @fechaCorte THEN DATEDIFF(DAY, S.fechaInicio, S.fechaFin) * @tarifaDiaria ELSE 0 END) AS DECIMAL(10,2)) AS montoPagado
    FROM Alumnos A
    INNER JOIN Usuarios U ON A.idUsuario_FK = U.idUsuario
    INNER JOIN Prestamos P ON U.idUsuario = P.idUsuario_FK
    INNER JOIN DetallePrestamos DP ON P.idPrestamo = DP.idPrestamo_FK
    INNER JOIN Sanciones S ON DP.idDetallePrestamo = S.idDetallePrestamo_FK
    WHERE S.fechaInicio <= @fechaCorte
    GROUP BY
        A.idAlumno,
        A.matricula,
        U.nombres,
        U.apellidoPat,
        U.apellidoMat,
        A.carrera,
        A.semestre
    HAVING (@incluirPagadas = 1 OR SUM(CASE WHEN S.fechaFin IS NULL OR S.fechaFin > @fechaCorte THEN 1 ELSE 0 END) > 0)
    ORDER BY saldoPendiente DESC, sancionesVigentes DESC, A.idAlumno ASC;

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO