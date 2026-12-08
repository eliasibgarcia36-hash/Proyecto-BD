# Sistema de Gestión y Control para la Biblioteca de la FEI (`BibliotecaFEI`)

**Universidad Veracruzana** · **Facultad de Estadística e Informática (FEI)**  
**Experiencia educativa:** Bases de Datos  
**Fecha de cierre:** Diciembre 2026

## Equipo de trabajo

| Integrante | Rol / Responsabilidad principal |
| :--- | :--- |
| **Alexander Mendoza Martínez** | Gestión de usuarios, entrevistas externas (`RF-02`, `RT-02`) y registro de fuentes |
| **Abraham Hernández Quintero** | Catálogo de recursos en 4FN (`RF-01`) y reporte de circulación (`RF-07`) |
| **Diego Tristán Altamira Hernández** | Lógica de préstamos (`RF-03`) y reporte de historial por usuario (`RF-06`) |
| **Ángel Eliasib Toledano García** | Modelado/DDL (`RT-05`), seguridad por roles (`RT-03`) y actualizaciones `GETDATE()` (`RF-04`, `RT-01`) |
| **Sebastián Reyes Salazar** | Control de devoluciones, sanciones (`RF-05`) y reporte de adeudos en estudiantes (`RF-08`) |

---

## Entorno técnico verificado

* **Motor:** Microsoft SQL Server 2022 (`RTM-CU27-GDR`, KB5126934 — `16.0.4305.5`, Developer Edition 64-bit en Linux Ubuntu 22.04.5 LTS / Docker).
* **Base de datos:** `BibliotecaFEI` (esquema `dbo`).
* **Herramientas:** Docker, Visual Studio Code (extensión SQL Notebook / kernel `sql-notebook`) y Git.
* **Convenciones:** Tablas en `Plural PascalCase`, atributos en `camelCase` y llaves foráneas con sufijo `_FK`.

---

## Modelado de Datos

### Diagrama Entidad-Relación (Chen con agregaciones)
![Diagrama de Chen - Biblioteca FEI](01_modelado/diagrama-chen.png)

### Modelo Relacional (Normalizado hasta 4FN)
![Modelo Relacional Normalizado - Biblioteca FEI](01_modelado/modelo-relacional-normalizado.png)

---

## Estructura del repositorio

```text
BibliotecaFEI/
├── 01_modelado/
│   ├── diagrama-chen.png
│   ├── diccionario-datos.xlsx
│   ├── matriz-requerimientos.pdf
│   ├── modelo-relacional-normalizado.png
│   └── reglas-negocio.pdf
├── 02_programmability/
│   ├── 01_ddl/                        # DDL: 25 tablas normalizadas hasta FNBC/4FN, 25 PK, 24 FK, 5 CHECK
│   ├── 02_stored_procedures/          # 16 procedimientos almacenados oficiales (12 spi_*, 1 spa_*, 3 sps_*)
│   └── 03_seguridad/                  # Roles (rolBiblioteca, rolConsumidorBiblioteca) y usuarios WITHOUT LOGIN
├── 03_notebooks/
│   ├── 01_poblado_y_actualizacion_dml.ipynb  # Carga real vía SP, 6 actualizaciones GETDATE() y 8 sanciones
│   ├── 02_reportes_dql.ipynb                 # Ejecución y contraste independiente de los 3 reportes DQL
│   └── 03_pruebas_integridad.ipynb           # Pruebas DDL (PK, FK, CHECK, UNIQUE, NOT NULL), reglas y permisos
├── 04_entrega/
│   └── reporte-final.pdf
├── docs/
│   ├── plantillas/
│   ├── checklist-entrega.md
│   └── registro-fuentes.csv
└── README.md
```

---

## Métricas reales verificadas

| Concepto | Valor verificado | Evidencia |
| :--- | :---: | :--- |
| Tablas en esquema `dbo` (FNBC / 4FN) | **25** | `02_programmability/01_ddl/`, `01_modelado/diccionario-datos.xlsx` |
| Restricciones DDL (`PK` / `FK` / `CHECK` / `UQ`) | **25 / 24 / 5 / 0** | `03_notebooks/03_pruebas_integridad.ipynb` (auditoría de catálogo) |
| Procedimientos almacenados oficiales | **16** | `02_programmability/02_stored_procedures/` (`12 spi_*`, `spa_fecha_prestamo`, `3 sps_*`) |
| Acervo verídico (7 clasificaciones) | **29 recursos / 36 ejemplares** | `03_notebooks/01_poblado_y_actualizacion_dml.ipynb`, `03_notebooks/02_reportes_dql.ipynb` |
| Población de usuarios | **15** (10 alumnos externos + 5 maestros) | `IntegrantesEquipoEnAlumnos = 0`, `docs/registro-fuentes.csv` |
| Préstamos en ventana oficial (`2026-11-15` a `2026-12-15`) | **16** (10 activos, 6 devueltos) | Rango real `2026-11-15` a `2026-12-08` (`FueraDeVentana = 0`) |
| Actualizaciones de fecha/prórroga (`spa_fecha_prestamo`) | **6** | `PRE-007`, `PRE-008`, `PRE-009`, `PRE-010`, `PRE-012`, `PRE-014` |
| Sanciones registradas (`spi_sanciones`) | **8** (7 alumnos, 1 docente) | 3 alumnos con adeudo vigente (`$77.00 MXN` al `2026-12-15`) |
| Pruebas de seguridad (`EXECUTE AS USER / REVERT`) | **3 perfiles validados** | `usrBiblioteca`, `usrAlumno`, `usrDocente` (positivas `200`, negativas Error `229`) |

---

## Guía rápida de reproducción

1. **Levantar SQL Server 2022 en Docker** y crear la base de datos `BibliotecaFEI`.
2. **Ejecutar los scripts SQL en orden** desde `02_programmability/`:
   * `02_programmability/01_ddl/` — estructura de las 25 tablas.
   * `02_programmability/02_stored_procedures/` — creación de los 16 procedimientos almacenados.
   * `02_programmability/03_seguridad/` — creación de `rolBiblioteca`, `rolConsumidorBiblioteca` y usuarios `usrBiblioteca`, `usrAlumno`, `usrDocente` (`WITHOUT LOGIN`).
3. **Ejecutar los notebooks en VS Code** conectados a `BibliotecaFEI` (sin separadores `GO`) desde `03_notebooks/`:
   * `03_notebooks/01_poblado_y_actualizacion_dml.ipynb` — poblar catálogo, usuarios, préstamos, actualizaciones y sanciones.
   * `03_notebooks/02_reportes_dql.ipynb` — generar los 3 reportes obligatorios y contrastar totales.
   * `03_notebooks/03_pruebas_integridad.ipynb` — verificar restricciones DDL, reglas de negocio y mínimo privilegio (con `ROLLBACK TRAN` automático y `@@TRANCOUNT = 0`).

---

## Nota de auditoría

El DDL actual (`02_programmability/01_ddl/`) garantiza la unicidad mediante **25 llaves primarias (`PK_*`)**, pero no declara restricciones `UNIQUE` (`UQ`) explícitas sobre claves de negocio (`matricula`, `numeroDePersonal`, `isbn`, `numeroInventario`). Este hallazgo fue verificado empíricamente en `03_notebooks/03_pruebas_integridad.ipynb` (`TotalRestriccionesUniqueUQ = 0`) y documentado de forma consistente en `01_modelado/diccionario-datos.xlsx`, `01_modelado/reglas-negocio.pdf`, `01_modelado/matriz-requerimientos.pdf` y `04_entrega/reporte-final.pdf`.
