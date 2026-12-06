USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_alumnos
Objetivo: Alta de alumnos (inserta en Usuarios, UsuarioCorreos, UsuarioTelefonos y Alumnos).

Autor: Diego Tristan Altamira Hernandez| Requerimientos/RN: RF-02, RN-01

Parámetros, tipos y valores permitidos:
  - @idUsuario NVARCHAR(20): Identificador único del usuario (ej. 'USR-200').
  - @nombres NVARCHAR(80): Nombre(s) del alumno.
  - @apellidoPat NVARCHAR(60): Apellido paterno.
  - @apellidoMat NVARCHAR(60): Apellido materno (opcional, permite NULL).
  - @sexo CHAR(1): Sexo del usuario ('M', 'F', 'O').
  - @region NVARCHAR(60): Región universitaria (ej. 'Xalapa').
  - @correo NVARCHAR(120): Correo electrónico institucional o personal.
  - @numTelefono NVARCHAR(20): Número telefónico.
  - @idAlumno NVARCHAR(20): Identificador único del alumno (ej. 'ALU-001').
  - @matricula NVARCHAR(20): Matrícula universitaria (ej. 'S24016501').
  - @semestre TINYINT: Semestre actual del alumno (entre 1 y 16).
  - @carrera NVARCHAR(100): Programa educativo (ej. 'Ingeniería de Software').
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idUsuario no exista previamente en Usuarios (@salida = 400).
  - Valida que @idAlumno no exista previamente en Alumnos (@salida = 400).
  - Valida que @sexo sea 'M', 'F' u 'O' (@salida = 400).
  - Valida que @semestre esté entre 1 y 16 (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_alumnos (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_alumnos 'USR-200', 'Luis', 'Hernández', 'Pérez', 'M', 'Xalapa', 'zs24016501@estudiantes.uv.mx', '2281112233', 'ALU-001', 'S24016501', 3, 'Ingeniería de Software', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_alumnos 'USR-201', 'Sofía', 'Gómez', NULL, 'F', 'Xalapa', 'zs24016502@estudiantes.uv.mx', '2284445566', 'ALU-002', 'S24016502', 16, 'Redes y Servicios de Cómputo', @salida OUTPUT, @mensaje OUTPUT; -- apellidoMat NULL y semestre máximo permitido (16)
  - Inválida: EXEC spi_alumnos 'USR-202', 'Prueba', 'Error', 'Test', 'M', 'Xalapa', 'err@estudiantes.uv.mx', '2287778899', 'ALU-003', 'S24016503', 17, 'Ingeniería de Software', @salida OUTPUT, @mensaje OUTPUT; -- semestre fuera de rango (@salida = 400)
*/

CREATE PROCEDURE spi_alumnos
    -- Usuarios
    @idUsuario NVARCHAR(20),
    @nombres NVARCHAR(80),
    @apellidoPat NVARCHAR(60),
    @apellidoMat NVARCHAR(60) = NULL,
    @sexo CHAR(1),
    @region NVARCHAR(60),

    -- UsuarioCorreos
    @correo NVARCHAR(120),

    -- UsuarioTelefonos
    @numTelefono NVARCHAR(20),

    -- Alumnos
    @idAlumno NVARCHAR(20),
    @matricula NVARCHAR(20),
    @semestre TINYINT,
    @carrera NVARCHAR(100),

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT
AS
BEGIN
    -- Verificar si existe un id duplicado de Usuarios
    IF EXISTS (SELECT TOP 1 * FROM Usuarios WHERE idUsuario = @idUsuario)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Usuarios está duplicado';
        RETURN;
    END

    -- Verificar si existe un id duplicado de Alumnos
    IF EXISTS (SELECT TOP 1 * FROM Alumnos WHERE idAlumno = @idAlumno)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Alumnos está duplicado';
        RETURN;
    END

    -- Verificar restricción CHECK de sexo
    IF @sexo NOT IN ('M', 'F', 'O')
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El sexo debe ser M, F u O';
        RETURN;
    END

    -- Verificar restricción CHECK de semestre
    IF @semestre < 1 OR @semestre > 16
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El semestre debe estar entre 1 y 16';
        RETURN;
    END

    INSERT INTO Usuarios VALUES (@idUsuario, @nombres, @apellidoPat, @apellidoMat, @sexo, @region);
    INSERT INTO UsuarioCorreos (correo, idUsuario_FK) VALUES (@correo, @idUsuario);
    INSERT INTO UsuarioTelefonos (numTelefono, idUsuario_FK) VALUES (@numTelefono, @idUsuario);
    INSERT INTO Alumnos VALUES (@idAlumno, @matricula, @semestre, @carrera, @idUsuario);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO