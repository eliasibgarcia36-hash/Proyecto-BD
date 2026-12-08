USE BibliotecaFEI;
GO

/* Script: 01_users_security.sql
Objetivo: Implementar el modelo de seguridad de BibliotecaFEI aplicando el principio de mínimo privilegio, sin db_owner ni contraseñas en el repositorio.

Autor: Ángel Eliasib Toledano García | Requerimientos/RN: Seguridad, Control de Acceso

1. Identidades (Usuarios de BD, creados WITHOUT LOGIN):
   - usrAlumno     : Usuario de base de datos para estudiantes.
   - usrDocente    : Usuario de base de datos para docentes.
   - usrBiblioteca : Usuario de base de datos para personal operativo de la biblioteca.

2. Roles personalizados:
   - rolConsumidorBiblioteca : Consulta del catálogo de materiales (SELECT) y ejecución de reportes generales (sps_reporte_prestamos_usuario, sps_reporte_circulacion).
   - rolBiblioteca           : Consulta de catálogo y tablas operativas (SELECT), y ejecución de todos los SPs de altas (spi_*), actualización (spa_fecha_prestamo) y reportes (sps_*).

3. Membresías:
   - usrAlumno     -> rolConsumidorBiblioteca
   - usrDocente    -> rolConsumidorBiblioteca
   - usrBiblioteca -> rolBiblioteca

4. Matriz de Seguridad:
   identidad     | rol                     | objeto                             | acción  | permitido/denegado
   --------------|-------------------------|------------------------------------|---------|-------------------
   usrAlumno     | rolConsumidorBiblioteca | dbo.Recursos (y catálogo)          | SELECT  | PERMITIDO
   usrAlumno     | rolConsumidorBiblioteca | dbo.sps_reporte_prestamos_usuario  | EXECUTE | PERMITIDO
   usrAlumno     | rolConsumidorBiblioteca | dbo.Usuarios                       | SELECT  | DENEGADO
   usrAlumno     | rolConsumidorBiblioteca | dbo.spi_ejemplares                 | EXECUTE | DENEGADO
   usrDocente    | rolConsumidorBiblioteca | dbo.Recursos (y catálogo)          | SELECT  | PERMITIDO
   usrDocente    | rolConsumidorBiblioteca | dbo.sps_reporte_circulacion        | EXECUTE | PERMITIDO
   usrDocente    | rolConsumidorBiblioteca | dbo.spi_ejemplares                 | EXECUTE | DENEGADO
   usrDocente    | rolConsumidorBiblioteca | dbo.sps_reporte_adeudos_alumnos    | EXECUTE | DENEGADO
   usrBiblioteca | rolBiblioteca           | dbo.spi_* (12 SPs de alta)         | EXECUTE | PERMITIDO
   usrBiblioteca | rolBiblioteca           | dbo.spa_fecha_prestamo             | EXECUTE | PERMITIDO
   usrBiblioteca | rolBiblioteca           | dbo.sps_reporte_adeudos_alumnos    | EXECUTE | PERMITIDO
   usrBiblioteca | rolBiblioteca           | dbo.Usuarios                       | DELETE  | DENEGADO

5. Pruebas documentadas (EXECUTE AS USER / REVERT):
   - usrAlumno     : Positiva (SELECT dbo.Recursos) | Negativa (SELECT dbo.Usuarios).
   - usrDocente    : Positiva (EXEC dbo.sps_reporte_circulacion) | Negativa (EXEC dbo.spi_ejemplares).
   - usrBiblioteca : Positiva (EXEC dbo.sps_reporte_adeudos_alumnos) | Negativa (DELETE dbo.Usuarios).
*/

-- ROLES
CREATE ROLE rolConsumidorBiblioteca;

    GRANT SELECT ON dbo.Recursos TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.RecursoAutores TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.Ejemplares TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.Libros TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.LibroEditoriales TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.LibrosAcademicos TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.LibrosReferencias TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.LibrosLiteraturas TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.LibroLiteraturaGeneros TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.Tesis TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.TesisDirectores TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.TesisInstituciones TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.Videos TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.VideoFormatos TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.MaterialesComplementarios TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.RecursosElectronicos TO rolConsumidorBiblioteca;
    GRANT SELECT ON dbo.RecursoElectronicoFormatos TO rolConsumidorBiblioteca;

    GRANT EXECUTE ON dbo.sps_reporte_prestamos_usuario TO rolConsumidorBiblioteca;
    GRANT EXECUTE ON dbo.sps_reporte_circulacion TO rolConsumidorBiblioteca;

CREATE ROLE rolBiblioteca;

    GRANT SELECT ON dbo.Recursos TO rolBiblioteca;
    GRANT SELECT ON dbo.RecursoAutores TO rolBiblioteca;
    GRANT SELECT ON dbo.Ejemplares TO rolBiblioteca;
    GRANT SELECT ON dbo.Libros TO rolBiblioteca;
    GRANT SELECT ON dbo.LibroEditoriales TO rolBiblioteca;
    GRANT SELECT ON dbo.LibrosAcademicos TO rolBiblioteca;
    GRANT SELECT ON dbo.LibrosReferencias TO rolBiblioteca;
    GRANT SELECT ON dbo.LibrosLiteraturas TO rolBiblioteca;
    GRANT SELECT ON dbo.LibroLiteraturaGeneros TO rolBiblioteca;
    GRANT SELECT ON dbo.Tesis TO rolBiblioteca;
    GRANT SELECT ON dbo.TesisDirectores TO rolBiblioteca;
    GRANT SELECT ON dbo.TesisInstituciones TO rolBiblioteca;
    GRANT SELECT ON dbo.Videos TO rolBiblioteca;
    GRANT SELECT ON dbo.VideoFormatos TO rolBiblioteca;
    GRANT SELECT ON dbo.MaterialesComplementarios TO rolBiblioteca;
    GRANT SELECT ON dbo.RecursosElectronicos TO rolBiblioteca;
    GRANT SELECT ON dbo.RecursoElectronicoFormatos TO rolBiblioteca;
    GRANT SELECT ON dbo.Usuarios TO rolBiblioteca;
    GRANT SELECT ON dbo.UsuarioCorreos TO rolBiblioteca;
    GRANT SELECT ON dbo.UsuarioTelefonos TO rolBiblioteca;
    GRANT SELECT ON dbo.Alumnos TO rolBiblioteca;
    GRANT SELECT ON dbo.Maestros TO rolBiblioteca;
    GRANT SELECT ON dbo.Prestamos TO rolBiblioteca;
    GRANT SELECT ON dbo.DetallePrestamos TO rolBiblioteca;
    GRANT SELECT ON dbo.Sanciones TO rolBiblioteca;

    GRANT EXECUTE ON dbo.spi_libros_academicos TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_recursos_electronicos TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_materiales_complementarios TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_videos TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_libros_referencias TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_libros_literatura TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_alumnos TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_maestros TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_prestamos TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_sanciones TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_ejemplares TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spi_tesis TO rolBiblioteca;
    GRANT EXECUTE ON dbo.spa_fecha_prestamo TO rolBiblioteca;
    GRANT EXECUTE ON dbo.sps_reporte_prestamos_usuario TO rolBiblioteca;
    GRANT EXECUTE ON dbo.sps_reporte_circulacion TO rolBiblioteca;
    GRANT EXECUTE ON dbo.sps_reporte_adeudos_alumnos TO rolBiblioteca;
GO

-- USUARIOS SIN CONTRASEÑAS
CREATE USER usrAlumno WITHOUT LOGIN;
ALTER ROLE rolConsumidorBiblioteca ADD MEMBER usrAlumno;

CREATE USER usrDocente WITHOUT LOGIN;
ALTER ROLE rolConsumidorBiblioteca ADD MEMBER usrDocente;

CREATE USER usrBiblioteca WITHOUT LOGIN;
ALTER ROLE rolBiblioteca ADD MEMBER usrBiblioteca;
GO

-- AUDITORÍA DE MEMBRESIA

SELECT
    r.name AS Rol,
    m.name AS UsuarioMiembro
FROM sys.database_role_members drm
JOIN sys.database_principals r ON drm.role_principal_id = r.principal_id
JOIN sys.database_principals m ON drm.member_principal_id = m.principal_id
WHERE r.name IN ('rolConsumidorBiblioteca', 'rolBiblioteca')
ORDER BY r.name, m.name;
GO

-- PRUEBAS DE PERMISOS EFECTIVOS (POSITIVAS Y NEGATIVAS)

-- 1. PERFIL: usrAlumno (rolConsumidorBiblioteca) --------------------------------------------------------
-- Positiva: Consultar catálogo (PERMITIDO)
EXECUTE AS USER = 'usrAlumno';
SELECT TOP 5 idRecurso, titulo FROM dbo.Recursos;
REVERT;
GO

-- Negativa: Consultar datos personales (DENEGADO)
EXECUTE AS USER = 'usrAlumno';
SELECT TOP 5 idUsuario, nombres FROM dbo.Usuarios;
REVERT;
GO

-- 2. PERFIL: usrDocente (rolConsumidorBiblioteca) -------------------------------------------------------
-- Positiva: Ejecutar reporte de circulación (PERMITIDO)
EXECUTE AS USER = 'usrDocente';
DECLARE @salida INT, @mensaje NVARCHAR(MAX);
EXEC dbo.sps_reporte_circulacion NULL, NULL, 0, @salida OUTPUT, @mensaje OUTPUT;
REVERT;
GO

-- Negativa: Intentar dar de alta un ejemplar (DENEGADO)
EXECUTE AS USER = 'usrDocente';
DECLARE @salida INT, @mensaje NVARCHAR(MAX);
EXEC dbo.spi_ejemplares 'EJE-TEST', 'INV-TEST', 'REC-001', @salida OUTPUT, @mensaje OUTPUT;
REVERT;
GO

-- 3. PERFIL: usrBiblioteca (rolBiblioteca) --------------------------------------------------------------

-- Positiva: Ejecutar reporte de adeudos de alumnos (PERMITIDO)
EXECUTE AS USER = 'usrBiblioteca';
DECLARE @salida INT, @mensaje NVARCHAR(MAX);
EXEC dbo.sps_reporte_adeudos_alumnos '2026-12-15', 10.00, 0, @salida OUTPUT, @mensaje OUTPUT;
REVERT;
GO

-- Negativa: Intentar borrar directamente en Usuarios (DENEGADO)
EXECUTE AS USER = 'usrBiblioteca';
DELETE FROM dbo.Usuarios WHERE idUsuario = 'NO-EXISTE';
REVERT;
GO
