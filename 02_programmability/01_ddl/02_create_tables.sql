
USE BibliotecaFEI
GO

--                                                      ===Creacion de tablas===

-- Tabla Usuario(Padre)
CREATE TABLE Usuarios(
    idUsuario NVARCHAR(20) NOT NULL,
    nombres  NVARCHAR(80) NOT NULL,
    apellidoPat NVARCHAR(60) NOT NULL,
    apellidoMat NVARCHAR(60) NULL,
    sexo CHAR(1) NOT NULL,
    region NVARCHAR(60) NOT NULL,

    CONSTRAINT PK_Usuarios PRIMARY KEY (idUsuario),
    CONSTRAINT CK_Usuario_Sexo CHECK (sexo IN ('M', 'F', 'O'))
);
GO

-- Tabla UsuarioCorreos(Hija de Usuario)
CREATE TABLE UsuarioCorreos(
    idUsuarioCorreo INT IDENTITY(1,1) NOT NULL,
    correo NVARCHAR(120) NOT NULL,
    idUsuario_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_UsuarioCorreos PRIMARY KEY (idUsuarioCorreo),
    CONSTRAINT FK_UsuariosCorreos_Usuarios
        FOREIGN KEY (idUsuario_FK) REFERENCES Usuarios(idUsuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla UsuariosTelefonos(Hija de Usuario)
CREATE TABLE UsuarioTelefonos(
    idUsuarioTelefono INT IDENTITY(1,1) NOT NULL,
    numTelefono NVARCHAR(20) NOT NULL,
    idUsuario_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_UsuarioTelefonos PRIMARY KEY (idUsuarioTelefono),
    CONSTRAINT FK_UsuarioTelefonos_Usuarios
        FOREIGN KEY (idUsuario_FK) REFERENCES Usuarios(idUsuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla Alumnos (recibe idUsuario como Fk)
CREATE TABLE Alumnos(
    idAlumno NVARCHAR(20) NOT NULL,
    matricula NVARCHAR(20) NOT NULL,
    semestre TINYINT NOT NULL,
    carrera NVARCHAR(100) NOT NULL,
    idUsuario_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_Alumnos PRIMARY KEY (idAlumno),
    CONSTRAINT CK_Alumnos_Semestre CHECK (semestre BETWEEN 1 AND 16),
    CONSTRAINT FK_Alumnos_Usuario
        FOREIGN KEY (idUsuario_FK) REFERENCES Usuarios(idUsuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla Maestros (recibe idUsuario como Fk)
CREATE TABLE Maestros(
    idMaestro NVARCHAR(20) NOT NULL,
    numeroDePersonal NVARCHAR(20) NOT NULL,
    idUsuario_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_Maestros PRIMARY KEY (idMaestro),
    CONSTRAINT FK_Maestros_Usuario
        FOREIGN KEY (idUsuario_FK) REFERENCES Usuarios(idUsuario)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla Recursos (Padre)
CREATE TABLE Recursos(
    idRecurso NVARCHAR(20) NOT NULL,
    titulo NVARCHAR(200) NOT NULL,
    fechaPublicacion DATE NOT NULL,

    CONSTRAINT PK_Recursos PRIMARY KEY (idRecurso)
);
GO

-- Tabla RecursoAutores
CREATE TABLE RecursoAutores(
    idRecursoAutor INT IDENTITY(1,1) NOT NULL,
    autor NVARCHAR(120) NOT NULL,
    idRecurso_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_RecursoAutores PRIMARY KEY (idRecursoAutor),
    CONSTRAINT FK_RecursoAutores_Recursos
        FOREIGN KEY (idRecurso_FK) REFERENCES Recursos(idRecurso)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla Tesis
CREATE TABLE Tesis(
    idTesis NVARCHAR(20) NOT NULL,
    idRecurso_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_Tesis PRIMARY KEY (idTesis),
    CONSTRAINT FK_Tesis_Recurso
        FOREIGN KEY (idRecurso_FK) REFERENCES Recursos(idRecurso)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla TesisInstituciones
CREATE TABLE TesisInstituciones(
    idTesisInstitucion INT IDENTITY(1,1) NOT NULL,
    institucion NVARCHAR(120) NOT NULL,
    idTesis_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_TesisInstituciones PRIMARY KEY (idTesisInstitucion),
    CONSTRAINT FK_TesisInstituciones_Tesis
        FOREIGN KEY (idTesis_FK) REFERENCES Tesis(idTesis)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla TesisDirectores
CREATE TABLE TesisDirectores(
    idTesisDirector INT IDENTITY(1,1) NOT NULL,
    directorTesis NVARCHAR(120) NOT NULL,
    idTesis_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_TesisDirector PRIMARY KEY (idTesisDirector),
    CONSTRAINT FK_TesisDirector_Tesis
        FOREIGN KEY (idTesis_FK) REFERENCES Tesis(idTesis)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla Videos
CREATE TABLE Videos(
    idVideo NVARCHAR(20) NOT NULL,
    duracion INT NOT NULL,
    idRecurso_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_Videos PRIMARY KEY (idVideo),
    CONSTRAINT CK_Videos_Duracion CHECK (duracion > 0),
    CONSTRAINT FK_Videos_Recursos
        FOREIGN KEY (idRecurso_FK) REFERENCES Recursos(idRecurso)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla VideoFormatos
CREATE TABLE VideoFormatos(
    idVideoFormato INT IDENTITY(1,1) NOT NULL,
    formato NVARCHAR(40) NOT NULL,
    idVideo_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_VideoFormatos PRIMARY KEY (idVideoFormato),
    CONSTRAINT FK_VideoFormatos_Videos
        FOREIGN KEY (idVideo_FK) REFERENCES Videos(idVideo)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla MaterialesComplementarios
CREATE TABLE MaterialesComplementarios(
    idMaterialComplementario NVARCHAR(20) NOT NULL,
    tipoMaterial NVARCHAR(60) NOT NULL,
    idRecurso_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_MaterialesComplementarios PRIMARY KEY (idMaterialComplementario),
    CONSTRAINT FK_MaterialesComplementarios_Recursos
        FOREIGN KEY (idRecurso_FK) REFERENCES Recursos(idRecurso)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla RecursosElectronicos
CREATE TABLE RecursosElectronicos(
    idRecursoElectronico NVARCHAR(20) NOT NULL,
    tipoRecurso NVARCHAR(60) NOT NULL,
    idRecurso_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_RecursosElectronicos PRIMARY KEY (idRecursoElectronico),
    CONSTRAINT FK_RecursosElectronicos_Recursos
        FOREIGN KEY (idRecurso_FK) REFERENCES Recursos(idRecurso)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla RecursoElectronicoFormatos
CREATE TABLE RecursoElectronicoFormatos(
    idRecursoElectronicoFormato INT IDENTITY(1,1) NOT NULL,
    formato NVARCHAR(40) NOT NULL,
    idRecursoElectronico_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_RecursoElectronicoFormatos PRIMARY KEY (idRecursoElectronicoFormato),
    CONSTRAINT FK_RecursoElectronicoFormatos_RecursosElectronicos
        FOREIGN KEY (idRecursoElectronico_FK) REFERENCES RecursosElectronicos (idRecursoElectronico)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla Libros
CREATE TABLE Libros(
    idLibro NVARCHAR(20) NOT NULL,
    isbn NVARCHAR(17) NOT NULL,
    idRecurso_FK NVARCHAR(20) NOT NULL,


    CONSTRAINT PK_Libros PRIMARY KEY (idLibro),
    CONSTRAINT FK_Libros_Recursos
        FOREIGN KEY (idRecurso_FK) REFERENCES Recursos(idRecurso)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla LibroEditoriales
CREATE TABLE LibroEditoriales(
    idLibroEditorial INT IDENTITY(1,1) NOT NULL,
    editorial NVARCHAR(100) NOT NULL,
    idLibro_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_LibroEditoriales PRIMARY KEY (idLibroEditorial),
    CONSTRAINT FK_LibroEditoriales_Libros
        FOREIGN KEY (idLibro_FK) REFERENCES Libros(idLibro)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla LibrosAcademicos
CREATE TABLE LibrosAcademicos(
    idLibroAcademico NVARCHAR(20) NOT NULL,
    area NVARCHAR(80) NOT NULL,
    idLibro_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_LibrosAcademicos PRIMARY KEY (idLibroAcademico),
    CONSTRAINT FK_LibrosAcademicos_Libros
        FOREIGN KEY (idLibro_FK) REFERENCES Libros(idLibro)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla LibrosReferencias
CREATE TABLE LibrosReferencias(
    idLibroReferencia NVARCHAR(20) NOT NULL,
    tipoConsulta NVARCHAR(60) NOT NULL,
    idLibro_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_LibrosReferencias PRIMARY KEY (idLibroReferencia),
    CONSTRAINT FK_LibrosReferencias_Libros
        FOREIGN KEY (idLibro_FK) REFERENCES Libros(idLibro)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla LibrosLiteraturas
CREATE TABLE LibrosLiteraturas(
    idLibroLiteratura NVARCHAR(20) NOT NULL,
    idLibro_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_LibrosLiteraturas PRIMARY KEY (idLibroLiteratura),
    CONSTRAINT FK_LibrosLiteraturas_Libros
        FOREIGN KEY (idLibro_FK) REFERENCES Libros(idLibro)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla LibroLiteraturaGeneros
CREATE TABLE LibroLiteraturaGeneros(
    idLibroLiteraturaGenero INT IDENTITY(1,1) NOT NULL,
    genero NVARCHAR(60) NOT NULL,
    idLibroLiteratura_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_LibroLiteraturaGeneros PRIMARY KEY (idLibroLiteraturaGenero),
    CONSTRAINT FK_LibroLiteraturaGeneros_LibrosLiteraturas
        FOREIGN KEY (idLibroLiteratura_FK) REFERENCES LibrosLiteraturas(idLibroLiteratura)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
GO

-- Tabla Prestamos
CREATE TABLE Prestamos(
    idPrestamo NVARCHAR(20) NOT NULL,
    fechaInicioPrestamo DATE DEFAULT GETDATE() NOT NULL,
    idUsuario_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_Prestamos PRIMARY KEY (idPrestamo),
    CONSTRAINT CK_Prestamos_Fecha CHECK (fechaInicioPrestamo BETWEEN '2026-11-15' AND '2026-12-15'),
    CONSTRAINT FK_Prestamos_Usuarios
        FOREIGN KEY (idUsuario_FK) REFERENCES Usuarios(idUsuario)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
GO

-- Tabla Ejemplares
CREATE TABLE Ejemplares(
    idEjemplar NVARCHAR(20) NOT NULL,
    numeroInventario NVARCHAR(30) NOT NULL,
    idRecurso_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_Ejemplares PRIMARY KEY (idEjemplar),
    CONSTRAINT FK_Ejemplares_Recursos
        FOREIGN KEY (idRecurso_FK) REFERENCES Recursos(idRecurso)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
GO

-- Tabla DetallePrestamos
CREATE TABLE DetallePrestamos(
    idDetallePrestamo INT IDENTITY(1,1) NOT NULL,
    estadoRecurso NVARCHAR(30) DEFAULT 'Bueno' NOT NULL,
    prorroga BIT DEFAULT 0 NOT NULL,
    fechaEntrega DATE NULL,
    idPrestamo_FK NVARCHAR(20) NOT NULL,
    idEjemplar_FK NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_DetallePrestamos PRIMARY KEY (idDetallePrestamo),
    CONSTRAINT FK_DetallePrestamos_Prestamos
        FOREIGN KEY (idPrestamo_FK) REFERENCES Prestamos(idPrestamo)
        ON UPDATE CASCADE
        ON DELETE NO ACTION,

    CONSTRAINT FK_DetallePrestamos_Ejemplares
        FOREIGN KEY (idEjemplar_FK) REFERENCES Ejemplares(idEjemplar)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
GO

-- Tabla Sanciones
CREATE TABLE Sanciones(
    idSancion NVARCHAR(20) NOT NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NULL,
    idDetallePrestamo_FK INT NOT NULL,

    CONSTRAINT PK_Sanciones PRIMARY KEY (idSancion),
    CONSTRAINT CK_Sanciones_Fechas CHECK (fechaFin IS NULL OR fechaFin >= fechaInicio),
    CONSTRAINT FK_Sanciones_DetallePrestamos
        FOREIGN KEY (idDetallePrestamo_FK) REFERENCES DetallePrestamos(idDetallePrestamo)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
GO