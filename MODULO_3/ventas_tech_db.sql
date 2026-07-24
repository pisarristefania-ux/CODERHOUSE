/*
===============================================================================
 CHECKPOINT: SCRIPT SQL DE INGENIERÍA DE DATOS
 Proyecto: Ventas_Tech_DB
 Motor: Microsoft SQL Server
 Archivo: ventas_tech_db.sql
===============================================================================

 Objetivo:
 Crear una base de datos relacional para TechStore con las tablas categorias,
 clientes, productos y ventas; establecer sus restricciones de integridad;
 cargar los datos iniciales y verificar el resultado.
*/

/*=============================================================================
  1. CREACIÓN Y SELECCIÓN DE LA BASE DE DATOS
=============================================================================*/

-- Crea la base de datos solamente si todavía no existe.
IF DB_ID(N'Ventas_Tech_DB') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE Ventas_Tech_DB;');
END;
GO

USE Ventas_Tech_DB;
GO

/*=============================================================================
  2. DROP TABLES
  Se eliminan primero las tablas dependientes y después las referenciadas.
  Esto permite ejecutar nuevamente el script sin errores de foreign keys.
=============================================================================*/

DROP TABLE IF EXISTS dbo.ventas;
DROP TABLE IF EXISTS dbo.productos;
DROP TABLE IF EXISTS dbo.clientes;
DROP TABLE IF EXISTS dbo.categorias;
GO

/*=============================================================================
  3. CREATE TABLES - DDL Y RESTRICCIONES DE INTEGRIDAD
  Primero se crean las tablas sin dependencias y, al final, las dependientes.
=============================================================================*/

CREATE TABLE dbo.categorias (
    id_categoria       INT          NOT NULL,
    nombre_categoria   VARCHAR(50)  NOT NULL,
    descripcion        VARCHAR(200) NULL,

    CONSTRAINT PK_categorias
        PRIMARY KEY (id_categoria),

    CONSTRAINT UQ_categorias_nombre
        UNIQUE (nombre_categoria)
);
GO

CREATE TABLE dbo.clientes (
    id_cliente       INT          NOT NULL,
    nombre           VARCHAR(100) NOT NULL,
    email            VARCHAR(100) NULL,
    ciudad           VARCHAR(50)  NULL,
    fecha_registro   DATE         NOT NULL,

    CONSTRAINT PK_clientes
        PRIMARY KEY (id_cliente),

    CONSTRAINT UQ_clientes_email
        UNIQUE (email)
);
GO

CREATE TABLE dbo.productos (
    id_producto      INT           NOT NULL,
    nombre_producto  VARCHAR(100)  NOT NULL,
    id_categoria     INT           NOT NULL,
    precio           DECIMAL(10,2) NOT NULL,
    stock            INT           NOT NULL
        CONSTRAINT DF_productos_stock DEFAULT (0),
    activo           BIT           NOT NULL
        CONSTRAINT DF_productos_activo DEFAULT (1),

    CONSTRAINT PK_productos
        PRIMARY KEY (id_producto),

    CONSTRAINT FK_productos_categorias
        FOREIGN KEY (id_categoria)
        REFERENCES dbo.categorias (id_categoria),

    CONSTRAINT CK_productos_precio_positivo
        CHECK (precio > 0),

    CONSTRAINT CK_productos_stock_no_negativo
        CHECK (stock >= 0)
);
GO

CREATE TABLE dbo.ventas (
    id_venta         INT           NOT NULL,
    id_cliente       INT           NOT NULL,
    id_producto      INT           NOT NULL,
    cantidad         INT           NOT NULL,
    precio_unitario  DECIMAL(10,2) NOT NULL,
    fecha_venta      DATE          NOT NULL,

    CONSTRAINT PK_ventas
        PRIMARY KEY (id_venta),

    CONSTRAINT FK_ventas_clientes
        FOREIGN KEY (id_cliente)
        REFERENCES dbo.clientes (id_cliente),

    CONSTRAINT FK_ventas_productos
        FOREIGN KEY (id_producto)
        REFERENCES dbo.productos (id_producto),

    CONSTRAINT CK_ventas_cantidad_positiva
        CHECK (cantidad > 0),

    CONSTRAINT CK_ventas_precio_positivo
        CHECK (precio_unitario > 0)
);
GO

/*=============================================================================
  4. INSERT DATA - DML
  Los datos se cargan en el mismo orden lógico de las dependencias.
=============================================================================*/

INSERT INTO dbo.categorias (
    id_categoria,
    nombre_categoria,
    descripcion
)
VALUES
    (1, 'Computación',  'Laptops, PCs y monitores'),
    (2, 'Accesorios',   'Periféricos y complementos'),
    (3, 'Audio',        'Auriculares y parlantes'),
    (4, 'Almacenamiento', 'Discos y memorias');
GO

INSERT INTO dbo.clientes (
    id_cliente,
    nombre,
    email,
    ciudad,
    fecha_registro
)
VALUES
    (1, 'María López',  'maria@mail.com',  'Buenos Aires', '2024-01-05'),
    (2, 'Carlos Ruiz',  'carlos@mail.com', 'Córdoba',      '2024-01-10'),
    (3, 'Ana Gómez',    'ana@mail.com',    'Rosario',      '2024-02-01'),
    (4, 'Pedro Sanz',   'pedro@mail.com',  'Mendoza',      '2024-02-15'),
    (5, 'Laura Torres', 'laura@mail.com',  'Tucumán',      '2024-03-01');
GO

INSERT INTO dbo.productos (
    id_producto,
    nombre_producto,
    id_categoria,
    precio,
    stock,
    activo
)
VALUES
    (1, 'Laptop Pro 15',      1, 1200.00, 15, 1),
    (2, 'Mouse Inalámbrico',  2,   28.00, 80, 1),
    (3, 'Monitor 4K 27"',     1,  450.00, 12, 1),
    (4, 'Auriculares BT Pro', 3,  120.00, 35, 1),
    (5, 'SSD Externo 1TB',    4,  130.00, 18, 1),
    (6, 'Teclado Mecánico',   2,   95.00, 40, 1);
GO

INSERT INTO dbo.ventas (
    id_venta,
    id_cliente,
    id_producto,
    cantidad,
    precio_unitario,
    fecha_venta
)
VALUES
    (1,  1, 1, 2, 1200.00, '2024-03-05'),
    (2,  2, 2, 5,   28.00, '2024-03-06'),
    (3,  3, 3, 1,  450.00, '2024-03-07'),
    (4,  1, 4, 2,  120.00, '2024-03-08'),
    (5,  4, 5, 3,  130.00, '2024-03-10'),
    (6,  2, 6, 4,   95.00, '2024-03-11'),
    (7,  5, 1, 1, 1200.00, '2024-03-12'),
    (8,  3, 2, 8,   28.00, '2024-03-13'),
    (9,  4, 4, 1,  120.00, '2024-03-14'),
    (10, 5, 3, 2,  450.00, '2024-03-15');
GO

/*=============================================================================
  5. CONSULTAS DE VALIDACIÓN
=============================================================================*/

-- Muestra todos los registros cargados.
SELECT * FROM dbo.categorias;
SELECT * FROM dbo.clientes;
SELECT * FROM dbo.productos;
SELECT * FROM dbo.ventas;

-- Confirma la cantidad de filas esperada en cada tabla.
SELECT 'categorias' AS tabla, COUNT(*) AS cantidad_registros
FROM dbo.categorias
UNION ALL
SELECT 'clientes', COUNT(*)
FROM dbo.clientes
UNION ALL
SELECT 'productos', COUNT(*)
FROM dbo.productos
UNION ALL
SELECT 'ventas', COUNT(*)
FROM dbo.ventas;
GO

/*
 Resultado esperado:
 - categorias: 4 registros
 - clientes:   5 registros
 - productos:  6 registros
 - ventas:    10 registros
*/
