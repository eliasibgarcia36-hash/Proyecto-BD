USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_libros_literatura
Objetivo: Alta de libros de literatura (inserta en Recursos, RecursoAutores, Libros, LibroEditoriales, LibrosLiteraturas y LibroLiteraturaGeneros).

Autor: Ángel Eliasib Toledano García | Requerimientos/RN: RF-01, RN-12, RN-13

Parámetros, tipos y valores permitidos:
  - @idRecurso NVARCHAR(20): Identificador único del recurso (ej. 'REC-050').
  - @titulo NVARCHAR(200): Título completo de la obra literaria.
  - @fechaPublicacion DATE: Fecha de publicación (formato 'YYYY-MM-DD').
  - @autor NVARCHAR(120): Nombre del autor.
  - @idLibro NVARCHAR(20): Identificador único del libro (ej. 'LIB-050').
  - @isbn NVARCHAR(17): Código ISBN-10 o ISBN-13 (ej. '978-84-376-0494-7').
  - @editorial NVARCHAR(100): Nombre de la editorial.
  - @idLibroLiteratura NVARCHAR(20): Identificador único del libro de literatura (ej. 'LLIT-001').
  - @genero NVARCHAR(60): Género literario (ej. 'Novela', 'Ciencia ficción', 'Poesía').
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idRecurso no exista previamente en Recursos (@salida = 400).
  - Valida que @idLibro no exista previamente en Libros (@salida = 400).
  - Valida que @idLibroLiteratura no exista previamente en LibrosLiteraturas (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_libros_literatura (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_libros_literatura 'REC-050', 'Cien años de soledad', '1967-05-30', 'Gabriel García Márquez', 'LIB-050', '978-84-376-0494-7', 'Sudamericana', 'LLIT-001', 'Realismo mágico', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_libros_literatura 'REC-051', 'Pedro Páramo', '1955-03-19', 'Juan Rulfo', 'LIB-051', '978-607-16-0000-1', 'Fondo de Cultura Económica', 'LLIT-002', 'Novela corta contemporánea de realismo fantástico', @salida OUTPUT, @mensaje OUTPUT; -- genero cercano al límite de 60 caracteres
  - Inválida: EXEC spi_libros_literatura 'REC-050', 'Obra Duplicada', '2000-01-01', 'Autor Prueba', 'LIB-052', '978-84-376-0494-8', 'Planeta', 'LLIT-003', 'Novela', @salida OUTPUT, @mensaje OUTPUT; -- idRecurso duplicado (@salida = 400)
*/

CREATE PROCEDURE spi_libros_literatura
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

    -- LibrosLiteraturas
    @idLibroLiteratura NVARCHAR(20),

    -- LibrosLiteraturaGeneros
    @genero NVARCHAR(60),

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

    -- Verificar si existe un id duplicado en LibrosLiteraturas
    IF EXISTS (SELECT TOP 1 * FROM LibrosLiteraturas WHERE idLibroLiteratura = @idLibroLiteratura)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de LibrosLiteraturas está duplicado';
        RETURN;
    END

    INSERT INTO Recursos VALUES (@idRecurso, @titulo, @fechaPublicacion);
    INSERT INTO RecursoAutores (autor, idRecurso_FK) VALUES (@autor, @idRecurso);
    INSERT INTO Libros VALUES (@idLibro, @isbn, @idRecurso);
    INSERT INTO LibroEditoriales (editorial, idLibro_FK) VALUES (@editorial, @idLibro);
    INSERT INTO LibrosLiteraturas VALUES (@idLibroLiteratura, @idLibro);
    INSERT INTO LibroLiteraturaGeneros (genero, idLibroLiteratura_FK) VALUES (@genero, @idLibroLiteratura);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
