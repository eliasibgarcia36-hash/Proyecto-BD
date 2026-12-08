USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_libros_referencias
Objetivo: Alta de libros de referencia (inserta en Recursos, RecursoAutores, Libros, LibroEditoriales y LibrosReferencias).

Autor: Angel Eliasib Toledano Garcia | Requerimientos/RN: RF-01, RN-12, RN-13

Parámetros, tipos y valores permitidos:
  - @idRecurso NVARCHAR(20): Identificador único del recurso (ej. 'REC-040').
  - @titulo NVARCHAR(200): Título completo del libro de referencia.
  - @fechaPublicacion DATE: Fecha de publicación (formato 'YYYY-MM-DD').
  - @autor NVARCHAR(120): Nombre del autor.
  - @idLibro NVARCHAR(20): Identificador único del libro (ej. 'LIB-040').
  - @isbn NVARCHAR(17): Código ISBN-10 o ISBN-13 (ej. '978-84-670-4189-7').
  - @editorial NVARCHAR(100): Nombre de la editorial.
  - @idLibroReferencia NVARCHAR(20): Identificador único del libro de referencia (ej. 'LREF-001').
  - @tipoConsulta NVARCHAR(60): Tipo de consulta (ej. 'Solo en sala', 'Diccionario', 'Enciclopedia').
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idRecurso no exista previamente en Recursos (@salida = 400).
  - Valida que @idLibro no exista previamente en Libros (@salida = 400).
  - Valida que @idLibroReferencia no exista previamente en LibrosReferencias (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_libros_referencias (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_libros_referencias 'REC-040', 'Diccionario de la Lengua Española', '2014-10-16', 'Real Academia Española', 'LIB-040', '978-84-670-4189-7', 'Espasa', 'LREF-001', 'Solo en sala', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_libros_referencias 'REC-041', 'Enciclopedia de Computación', '2020-05-01', 'Varios Autores', 'LIB-041', '978-0-13-468599-2', 'Pearson', 'LREF-002', 'Consulta exclusiva en sala de lectura general del campus', @salida OUTPUT, @mensaje OUTPUT; -- tipoConsulta cercano al límite de 60 caracteres
  - Inválida: EXEC spi_libros_referencias 'REC-040', 'Referencia Duplicada', '2021-01-01', 'Autor Prueba', 'LIB-042', '978-84-670-4189-8', 'Espasa', 'LREF-003', 'Solo en sala', @salida OUTPUT, @mensaje OUTPUT; -- idRecurso duplicado (@salida = 400)
*/

CREATE PROCEDURE spi_libros_referencias
    -- Recursos
    @idRecurso NVARCHAR(20),
    @titulo NVARCHAR(200),
    @fechaPublicacion DATE,

    -- RecursoAutores
    @autor NVARCHAR(120),
 
    -- Libros
    @idLibro NVARCHAR(20),
    @isbn NVARCHAR(17),

    -- Editoriales
    @editorial NVARCHAR(100),

    -- Referencia
    @idLibroReferencia NVARCHAR(20),
    @tipoConsulta NVARCHAR(60),

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT

AS
BEGIN
    -- Verificar si existe un id duplicado de Recursos
    IF EXISTS (SELECT TOP 1 * FROM Recursos WHERE idRecurso = @idRecurso)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Recursos está duplicado';
        RETURN;
    END

    -- Verificar si existe un id duplicado de Libros
    IF EXISTS (SELECT TOP 1 * FROM Libros WHERE idLibro = @idLibro)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Libros está duplicado';
        RETURN;
    END

    -- Verificar si existe un id duplicado de LibrosReferencias
    IF EXISTS (SELECT TOP 1 * FROM LibrosReferencias WHERE idLibroReferencia = @idLibroReferencia)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de LibrosReferencias está duplicado';
        RETURN;
    END

    INSERT INTO Recursos VALUES (@idRecurso, @titulo, @fechaPublicacion);
    INSERT INTO RecursoAutores (autor, idRecurso_FK) VALUES (@autor, @idRecurso);
    INSERT INTO Libros VALUES (@idLibro, @isbn, @idRecurso);
    INSERT INTO LibroEditoriales (editorial, idLibro_FK) VALUES (@editorial, @idLibro);
    INSERT INTO LibrosReferencias VALUES (@idLibroReferencia, @tipoConsulta, @idLibro);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
