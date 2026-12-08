USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_maestros
Objetivo: Alta de maestros (inserta en Usuarios, UsuarioCorreos, UsuarioTelefonos y Maestros).

Autor: Alexander Mendoza Martinez  | Requerimientos/RN: RF-02, RN-01

Parámetros, tipos y valores permitidos:
  - @idUsuario NVARCHAR(20): Identificador único del usuario (ej. 'USR-100').
  - @nombres NVARCHAR(80): Nombre(s) del maestro.
  - @apellidoPat NVARCHAR(60): Apellido paterno.
  - @apellidoMat NVARCHAR(60): Apellido materno (opcional, permite NULL).
  - @sexo CHAR(1): Sexo del usuario ('M', 'F', 'O').
  - @region NVARCHAR(60): Región universitaria (ej. 'Xalapa').
  - @correo NVARCHAR(120): Correo electrónico.
  - @numTelefono NVARCHAR(20): Número telefónico.
  - @idMaestro NVARCHAR(20): Identificador único del maestro (ej. 'MAE-001').
  - @numeroDePersonal NVARCHAR(20): Número de personal del docente.
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idUsuario no exista previamente en Usuarios (@salida = 400).
  - Valida que @idMaestro no exista previamente en Maestros (@salida = 400).
  - Valida que @sexo sea 'M', 'F' u 'O' (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_maestros (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_maestros 'USR-100', 'Carlos', 'Ramírez', 'Soto', 'M', 'Xalapa', 'cramirez@uv.mx', '2281234567', 'MAE-001', 'NP-4501', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_maestros 'USR-101', 'Ana', 'López', NULL, 'F', 'Xalapa', 'alopez@uv.mx', '2280000000', 'MAE-002', 'NP-4502', @salida OUTPUT, @mensaje OUTPUT; -- apellidoMat NULL permitido
  - Inválida: EXEC spi_maestros 'USR-102', 'Prueba', 'Error', 'Test', 'X', 'Xalapa', 'err@uv.mx', '2289999999', 'MAE-003', 'NP-4503', @salida OUTPUT, @mensaje OUTPUT; -- sexo inválido (@salida = 400)
*/

CREATE PROCEDURE spi_maestros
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

    -- Maestros
    @idMaestro NVARCHAR(20),
    @numeroDePersonal NVARCHAR(20),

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

    -- Verificar si existe un id duplicado de Maestros
    IF EXISTS (SELECT TOP 1 * FROM Maestros WHERE idMaestro = @idMaestro)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Maestros está duplicado';
        RETURN;
    END

    -- Verificar restricción CHECK de sexo
    IF @sexo NOT IN ('M', 'F', 'O')
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El sexo debe ser M, F u O';
        RETURN;
    END

    INSERT INTO Usuarios VALUES (@idUsuario, @nombres, @apellidoPat, @apellidoMat, @sexo, @region);
    INSERT INTO UsuarioCorreos (correo, idUsuario_FK) VALUES (@correo, @idUsuario);
    INSERT INTO UsuarioTelefonos (numTelefono, idUsuario_FK) VALUES (@numTelefono, @idUsuario);
    INSERT INTO Maestros VALUES (@idMaestro, @numeroDePersonal, @idUsuario);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
