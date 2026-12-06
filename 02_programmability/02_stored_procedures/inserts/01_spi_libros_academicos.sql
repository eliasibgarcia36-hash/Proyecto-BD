USE BibliotecaFEI;
GO

/* Procedimiento: dbo.spi_libros
Objetivo: Alta de libros académicos (inserta en Recursos, RecursoAutores, Libros, LibroEditoriales y LibrosAcademicos).

Autor: Ángel Eliasib Toledano García | Requerimientos/RN: RF-01, RN-12, RN-13

Parámetros, tipos y valores permitidos:
  - @idRecurso NVARCHAR(20): Identificador único del recurso (ej. 'REC-001').
  - @titulo NVARCHAR(200): Título completo del libro.
  - @fechaPublicacion DATE: Fecha de publicación (formato 'YYYY-MM-DD').
  - @autor NVARCHAR(120): Nombre del autor del libro académico.
  - @idLibro NVARCHAR(20): Identificador único del libro (ej. 'LIB-001').
  - @isbn NVARCHAR(17): Código ISBN-10 o ISBN-13 (ej. '978-607-15-0860-7').
  - @editorial NVARCHAR(100): Nombre de la editorial del libro.
  - @idLibroAcademico NVARCHAR(20): Identificador único del libro académico (ej. 'LAC-001').
  - @area NVARCHAR(80): Área de estudio del libro.
  - @salida INT OUTPUT: Código de resultado (200 OK, 400 WARNING, 500 ERROR).
  - @mensaje NVARCHAR(MAX) OUTPUT: Descripción del resultado o error.

Resultado/columnas o identificador de salida:
  - @salida = 200 y @mensaje = 'OK' cuando el registro se inserta correctamente.

Validaciones, errores y permisos requeridos:
  - Valida que @idRecurso no exista previamente en Recursos (@salida = 400).
  - Valida que @idLibro no exista previamente en Libros (@salida = 400).
  - Valida que @idLibroAcademico no exista previamente en LibrosAcademicos (@salida = 400).
  - Permiso requerido: EXECUTE sobre dbo.spi_libros (asignado a rolBiblioteca / usrBiblioteca).

Prueba válida, frontera e inválida:
  - Válida:   EXEC spi_libros 'REC-001', 'Fundamentos de Bases de Datos', '2020-01-15', 
    'Abraham Silberschatz', 'LIB-001', '978-607-15-0860-7', 'McGraw-Hill', 'LAC-001', 
    'Bases de Datos', @salida OUTPUT, @mensaje OUTPUT;
  - Frontera: EXEC spi_libros 'REC-002', 'Effective Java', '2018-01-06', 'Joshua Bloch', 
    'LIB-002', '978-0-13-468599-1', 'Addison-Wesley', 'LAC-002', 'Programación', 
    @salida OUTPUT, @mensaje OUTPUT; -- ISBN con 17 caracteres exactos
  - Inválida: EXEC spi_libros 'REC-001', 'Libro Duplicado', '2021-05-10', 'Autor Prueba', 
    'LIB-003', '978-607-15-0860-8', 'Pearson', 'LAC-003', 'Redes', 
    @salida OUTPUT, @mensaje OUTPUT; -- idRecurso duplicado (@salida = 400)
*/

CREATE PROCEDURE spi_libros_academicos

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

    -- Academicos
    @idLibroAcademico NVARCHAR(20),
    @area NVARCHAR(80),

    -- Outputs
    @salida INT OUTPUT,
    @mensaje NVARCHAR(MAX) OUTPUT

AS
BEGIN
    IF EXISTS (SELECT TOP 1 * FROM Recursos WHERE idRecurso = @idRecurso)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Recursos está duplicado';
        RETURN;
    END

    IF EXISTS (SELECT TOP 1 * FROM Libros WHERE idLibro = @idLibro)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de Libros está duplicado';
        RETURN;
    END

    IF EXISTS (SELECT TOP 1 * FROM LibrosAcademicos WHERE idLibroAcademico = @idLibroAcademico)
    BEGIN
        SET @salida = 400;
        SET @mensaje = 'El ID de LibrosAcademicos está duplicado';
        RETURN;
    END

    INSERT INTO Recursos VALUES (@idRecurso, @titulo, @fechaPublicacion);
    INSERT INTO RecursoAutores (autor, idRecurso_FK) VALUES (@autor, @idRecurso);
    INSERT INTO Libros VALUES (@idLibro, @isbn, @idRecurso);
    INSERT INTO LibroEditoriales (editorial, idLibro_FK) VALUES (@editorial, @idLibro);
    INSERT INTO LibrosAcademicos VALUES (@idLibroAcademico, @area, @idLibro);

    SET @salida = 200;
    SET @mensaje = 'OK';
END
GO
