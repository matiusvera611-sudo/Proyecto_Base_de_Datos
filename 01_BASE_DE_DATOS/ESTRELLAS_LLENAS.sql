
USE COSTA_Y_SIERRA;
GO
-- ---------------------------------------------------------------- limpieza
IF OBJECT_ID('dbo.FACT_VENTAS', 'U') IS NOT NULL DROP TABLE dbo.FACT_VENTAS;
IF OBJECT_ID('dbo.FACT_PEDIDOS_OPERACIONES', 'U') IS NOT NULL DROP TABLE dbo.FACT_PEDIDOS_OPERACIONES;
IF OBJECT_ID('dbo.FACT_CLIENTE_PAGOS', 'U') IS NOT NULL DROP TABLE dbo.FACT_CLIENTE_PAGOS;
IF OBJECT_ID('dbo.DIM_FECHA', 'U') IS NOT NULL DROP TABLE dbo.DIM_FECHA;
IF OBJECT_ID('dbo.DIM_HORA', 'U') IS NOT NULL DROP TABLE dbo.DIM_HORA;
IF OBJECT_ID('dbo.DIM_SUCURSAL', 'U') IS NOT NULL DROP TABLE dbo.DIM_SUCURSAL;
IF OBJECT_ID('dbo.DIM_SERVICIO', 'U') IS NOT NULL DROP TABLE dbo.DIM_SERVICIO;
IF OBJECT_ID('dbo.DIM_CLIENTE', 'U') IS NOT NULL DROP TABLE dbo.DIM_CLIENTE;
IF OBJECT_ID('dbo.DIM_PLATO', 'U') IS NOT NULL DROP TABLE dbo.DIM_PLATO;
IF OBJECT_ID('dbo.DIM_PEDIDO', 'U') IS NOT NULL DROP TABLE dbo.DIM_PEDIDO;
IF OBJECT_ID('dbo.DIM_EMPLEADO', 'U') IS NOT NULL DROP TABLE dbo.DIM_EMPLEADO;
IF OBJECT_ID('dbo.DIM_ESTADO_PEDIDO', 'U') IS NOT NULL DROP TABLE dbo.DIM_ESTADO_PEDIDO;
IF OBJECT_ID('dbo.DIM_METODO_PAGO', 'U') IS NOT NULL DROP TABLE dbo.DIM_METODO_PAGO;
GO
-- ---------------------------------------------------------------- dimensiones
CREATE TABLE dbo.DIM_FECHA (
    ID_FECHA    INT         NOT NULL PRIMARY KEY,   -- yyyymmdd
    FECHA       DATE        NOT NULL,
    DIA         INT         NOT NULL,
    NOMBRE_DIA  VARCHAR(50) NOT NULL,
    DIA_SEMANA  INT         NOT NULL,               -- 1 = Lunes ... 7 = Domingo (para ordenar)
    SEMANA      INT         NOT NULL,
    MES         INT         NOT NULL,
    NOMBRE_MES  VARCHAR(50) NOT NULL,
    TRIMESTRE   INT         NOT NULL,
    SEMESTRE    INT         NOT NULL,
    ANIO        INT         NOT NULL
);

CREATE TABLE dbo.DIM_HORA (
    ID_HORA         INT         NOT NULL PRIMARY KEY,   -- hhmm (ej. 1330)
    HORA            INT         NOT NULL,
    MINUTO          INT         NOT NULL,
    HORA_ETIQUETA   VARCHAR(20) NOT NULL,               -- '13:00 - 13:59'
    FRANJA_HORARIA  VARCHAR(50) NOT NULL,
    TURNO           VARCHAR(50) NOT NULL
);

CREATE TABLE dbo.DIM_SUCURSAL (
    ID_SUCURSAL      INT          NOT NULL PRIMARY KEY,
    NOMBRE_SUCURSAL  VARCHAR(100) NOT NULL,
    DIRECCION        VARCHAR(100),
    CIUDAD           VARCHAR(50),
    ESTADO           VARCHAR(50)
);

CREATE TABLE dbo.DIM_SERVICIO (
    ID_SERVICIO    INT          NOT NULL PRIMARY KEY,
    TIPO_SERVICIO  VARCHAR(70)  NOT NULL,               -- Salon / Delivery / Para llevar
    DESCRIPCION    VARCHAR(100),
    ESTADO         VARCHAR(50)
);

CREATE TABLE dbo.DIM_CLIENTE (
    ID_CLIENTE    INT          NOT NULL PRIMARY KEY,
    NOMBRE        VARCHAR(80)  NOT NULL,
    APELLIDOS     VARCHAR(100) NOT NULL,
    ALERGIAS      VARCHAR(70),
    TIPO_CLIENTE  VARCHAR(50),
    ESTADO        VARCHAR(50)
);

CREATE TABLE dbo.DIM_PLATO (
    ID_PLATO      INT           NOT NULL PRIMARY KEY,
    NOMBRE_PLATO  VARCHAR(70)   NOT NULL,
    CATEGORIA     VARCHAR(70),
    TIPO_COMIDA   VARCHAR(70),
    PRECIO        DECIMAL(10,2),
    ESTADO        VARCHAR(50)
);

CREATE TABLE dbo.DIM_PEDIDO (
    ID_PEDIDO     INT         NOT NULL PRIMARY KEY,
    NRO_PEDIDO    VARCHAR(50) NOT NULL,
    FECHA_PEDIDO  DATE,
    HORA_PEDIDO   TIME(0),
    ESTADO        VARCHAR(50)
);

CREATE TABLE dbo.DIM_EMPLEADO (
    ID_EMPLEADO  INT         NOT NULL PRIMARY KEY,
    NOMBRES      VARCHAR(80),
    APELLIDOS    VARCHAR(80),
    ROL          VARCHAR(50),
    TURNO        VARCHAR(50),
    ID_SUCURSAL  INT,
    ESTADO       VARCHAR(20)
);

CREATE TABLE dbo.DIM_ESTADO_PEDIDO (
    ID_ESTADO_PEDIDO  INT IDENTITY(1,1) PRIMARY KEY,
    NOMBRE_ESTADO     VARCHAR(50)  NOT NULL,
    DESCRIPCION       VARCHAR(100)
);

CREATE TABLE dbo.DIM_METODO_PAGO (
    ID_METODO_PAGO  INT IDENTITY(1,1) PRIMARY KEY,
    NOMBRE_METODO   VARCHAR(50)  NOT NULL,
    DESCRIPCION     VARCHAR(100),
    ESTADO          VARCHAR(50)
);
GO

-- ---------------------------------------------------------------- hechos
-- Estrella 1 (grano: una linea de detalle de pedido, solo pedidos no cancelados)
CREATE TABLE dbo.FACT_VENTAS (
    ID_HECHO_VENTAS  INT IDENTITY(1,1) PRIMARY KEY,
    ID_FECHA         INT NOT NULL REFERENCES dbo.DIM_FECHA(ID_FECHA),
    ID_SUCURSAL      INT NOT NULL REFERENCES dbo.DIM_SUCURSAL(ID_SUCURSAL),
    ID_PLATO         INT NOT NULL REFERENCES dbo.DIM_PLATO(ID_PLATO),
    ID_CLIENTE       INT NOT NULL REFERENCES dbo.DIM_CLIENTE(ID_CLIENTE),
    ID_SERVICIO      INT NOT NULL REFERENCES dbo.DIM_SERVICIO(ID_SERVICIO),
    ID_PEDIDO        INT NOT NULL REFERENCES dbo.DIM_PEDIDO(ID_PEDIDO),
    CANTIDAD         INT NOT NULL,
    PRECIO_UNITARIO  DECIMAL(10,2) NOT NULL,   -- precio realmente cobrado
    IMPORTE          DECIMAL(10,2) NOT NULL,   -- cantidad * precio cobrado
    DESCUENTO        DECIMAL(10,2) NOT NULL,   -- cantidad * precio de lista - importe
    COSTO            DECIMAL(10,2) NOT NULL    -- costo de insumos de la linea
);

-- Estrella 2 (grano: un pedido, incluye cancelados -> filtrar por DIM_ESTADO_PEDIDO)
CREATE TABLE dbo.FACT_PEDIDOS_OPERACIONES (
    ID_HECHO_OPERACION      INT IDENTITY(1,1) PRIMARY KEY,
    ID_FECHA                INT NOT NULL REFERENCES dbo.DIM_FECHA(ID_FECHA),
    ID_HORA                 INT NOT NULL REFERENCES dbo.DIM_HORA(ID_HORA),
    ID_SUCURSAL             INT NOT NULL REFERENCES dbo.DIM_SUCURSAL(ID_SUCURSAL),
    ID_SERVICIO             INT NOT NULL REFERENCES dbo.DIM_SERVICIO(ID_SERVICIO),
    ID_EMPLEADO             INT NOT NULL REFERENCES dbo.DIM_EMPLEADO(ID_EMPLEADO),
    ID_ESTADO_PEDIDO        INT NOT NULL REFERENCES dbo.DIM_ESTADO_PEDIDO(ID_ESTADO_PEDIDO),
    ID_PEDIDO               INT NOT NULL REFERENCES dbo.DIM_PEDIDO(ID_PEDIDO),   -- dimension degenerada
    NUMERO_TICKETS          INT NOT NULL,
    NUMERO_ITEMS            INT NOT NULL,
    IMPORTE_VENTA           DECIMAL(10,2) NOT NULL,   -- 0 si el pedido fue cancelado
    TIEMPO_PREPARACION_MIN  INT NULL,                 -- NULL si fue cancelado
    TIEMPO_ENTREGA_MIN      INT NULL,
    TIEMPO_TOTAL_MIN        INT NULL
);

-- Estrella 3 (grano: un pago = un ticket cobrado)
CREATE TABLE dbo.FACT_CLIENTE_PAGOS (
    ID_HECHO_PAGO    INT IDENTITY(1,1) PRIMARY KEY,
    ID_FECHA         INT NOT NULL REFERENCES dbo.DIM_FECHA(ID_FECHA),
    ID_HORA          INT NOT NULL REFERENCES dbo.DIM_HORA(ID_HORA),
    ID_SUCURSAL      INT NOT NULL REFERENCES dbo.DIM_SUCURSAL(ID_SUCURSAL),
    ID_CLIENTE       INT NOT NULL REFERENCES dbo.DIM_CLIENTE(ID_CLIENTE),
    ID_SERVICIO      INT NOT NULL REFERENCES dbo.DIM_SERVICIO(ID_SERVICIO),
    ID_METODO_PAGO   INT NOT NULL REFERENCES dbo.DIM_METODO_PAGO(ID_METODO_PAGO),
    ID_PEDIDO        INT NOT NULL REFERENCES dbo.DIM_PEDIDO(ID_PEDIDO),          -- dimension degenerada
    NUMERO_TICKETS   INT NOT NULL,
    IMPORTE_VENTA    DECIMAL(10,2) NOT NULL,
    VISITAS_CLIENTE  INT NOT NULL
);
GO

-- ================================================================ CARGA DE DIMENSIONES
-- DIM_FECHA: 2025-01-01 a 2026-12-31
;WITH f AS (
    SELECT CAST('2025-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM f WHERE d < '2026-12-31'
)
INSERT INTO dbo.DIM_FECHA (ID_FECHA, FECHA, DIA, NOMBRE_DIA, DIA_SEMANA, SEMANA, MES, NOMBRE_MES, TRIMESTRE, SEMESTRE, ANIO)
SELECT CONVERT(INT, CONVERT(CHAR(8), d, 112)),
       d,
       DAY(d),
       CHOOSE((DATEDIFF(DAY, '19000101', d) % 7) + 1, 'Lunes','Martes','Miércoles','Jueves','Viernes','Sábado','Domingo'),
       (DATEDIFF(DAY, '19000101', d) % 7) + 1,
       DATEPART(ISO_WEEK, d),
       MONTH(d),
       CHOOSE(MONTH(d), 'Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
       DATEPART(QUARTER, d),
       CASE WHEN MONTH(d) <= 6 THEN 1 ELSE 2 END,
       YEAR(d)
FROM f
OPTION (MAXRECURSION 1000);
GO

-- DIM_HORA: 1440 minutos del dia
;WITH n AS (
    SELECT 0 AS m
    UNION ALL
    SELECT m + 1 FROM n WHERE m < 1439
)
INSERT INTO dbo.DIM_HORA (ID_HORA, HORA, MINUTO, HORA_ETIQUETA, FRANJA_HORARIA, TURNO)
SELECT (m / 60) * 100 + (m % 60),
       m / 60,
       m % 60,
       RIGHT('0' + CAST(m / 60 AS VARCHAR(2)), 2) + ':00 - ' + RIGHT('0' + CAST(m / 60 AS VARCHAR(2)), 2) + ':59',
       CASE WHEN m / 60 < 6  THEN 'Madrugada'
            WHEN m / 60 < 12 THEN 'Mañana'
            WHEN m / 60 < 16 THEN 'Almuerzo'
            WHEN m / 60 < 19 THEN 'Tarde'
            ELSE 'Noche' END,
       CASE WHEN m / 60 < 16 THEN 'Mañana' ELSE 'Tarde' END
FROM n
OPTION (MAXRECURSION 2000);
GO

INSERT INTO dbo.DIM_SUCURSAL (ID_SUCURSAL, NOMBRE_SUCURSAL, DIRECCION, CIUDAD, ESTADO)
SELECT IdLocal, NombreLocal, LEFT(Direccion, 100),
       CASE WHEN NombreLocal LIKE '%Cajabamba%' THEN 'Cajabamba'
            WHEN NombreLocal LIKE '%Trujillo%'  THEN 'Trujillo'
            ELSE 'Cajamarca' END,
       Estado
FROM COSTA_Y_SIERRA.dbo.Local;
GO

INSERT INTO dbo.DIM_SERVICIO (ID_SERVICIO, TIPO_SERVICIO, DESCRIPCION, ESTADO)
SELECT IdCanalVenta, NombreCanal, LEFT(Descripcion, 100), 'Activo'
FROM COSTA_Y_SIERRA.dbo.CanalVenta;
GO

-- DIM_CLIENTE: TIPO_CLIENTE se calcula con los pedidos no cancelados; ALERGIAS no existe en el
-- sistema transaccional, se asigna aqui de forma simulada y repetible.
INSERT INTO dbo.DIM_CLIENTE (ID_CLIENTE, NOMBRE, APELLIDOS, ALERGIAS, TIPO_CLIENTE, ESTADO)
SELECT c.IdCliente,
       c.Nombre,
       c.Apellido,
       CASE WHEN c.IdCliente = 1 THEN 'No registra'
            ELSE CASE c.IdCliente % 12 WHEN 0 THEN 'Mariscos' WHEN 3 THEN 'Maní' WHEN 6 THEN 'Gluten' WHEN 9 THEN 'Lácteos' ELSE 'Ninguna' END END,
       CASE WHEN c.IdCliente = 1 THEN 'Genérico'
            WHEN ISNULL(p.Visitas, 0) >= 3 THEN 'Recurrente'
            WHEN ISNULL(p.Visitas, 0) >= 1 THEN 'Ocasional'
            ELSE 'Sin compras' END,
       'Activo'
FROM COSTA_Y_SIERRA.dbo.Cliente c
LEFT JOIN (SELECT IdCliente, COUNT(*) AS Visitas
           FROM COSTA_Y_SIERRA.dbo.Pedido
           WHERE Estado <> 'Cancelado'
           GROUP BY IdCliente) p ON p.IdCliente = c.IdCliente;
GO

INSERT INTO dbo.DIM_PLATO (ID_PLATO, NOMBRE_PLATO, CATEGORIA, TIPO_COMIDA, PRECIO, ESTADO)
SELECT pl.IdPlato, pl.NombrePlato, ca.NombreCategoria, tc.NombreTipo, pl.Precio, pl.Estado
FROM COSTA_Y_SIERRA.dbo.Plato pl
JOIN COSTA_Y_SIERRA.dbo.Categoria ca ON ca.IdCategoria = pl.IdCategoria
JOIN COSTA_Y_SIERRA.dbo.TipoComida tc ON tc.IdTipoComida = ca.IdTipoComida;
GO

INSERT INTO dbo.DIM_PEDIDO (ID_PEDIDO, NRO_PEDIDO, FECHA_PEDIDO, HORA_PEDIDO, ESTADO)
SELECT IdPedido,
       'PED-' + RIGHT('000000' + CAST(IdPedido AS VARCHAR(10)), 6),
       FechaPedido, HoraPedido, Estado
FROM COSTA_Y_SIERRA.dbo.Pedido;
GO

INSERT INTO dbo.DIM_EMPLEADO (ID_EMPLEADO, NOMBRES, APELLIDOS, ROL, TURNO, ID_SUCURSAL, ESTADO)
SELECT t.IdTrabajador, t.Nombre, t.Apellido, ca.NombreCargo,
       ISNULL(x.NombreTurno, 'Administrativo'),
       t.IdLocal, t.Estado
FROM COSTA_Y_SIERRA.dbo.Trabajador t
JOIN COSTA_Y_SIERRA.dbo.Cargo ca ON ca.IdCargo = t.IdCargo
OUTER APPLY (SELECT TOP 1 tu.NombreTurno
             FROM COSTA_Y_SIERRA.dbo.AsignacionTurno a
             JOIN COSTA_Y_SIERRA.dbo.Turno tu ON tu.IdTurno = a.IdTurno
             WHERE a.IdTrabajador = t.IdTrabajador
             GROUP BY tu.NombreTurno
             ORDER BY COUNT(*) DESC) x;
GO

INSERT INTO dbo.DIM_ESTADO_PEDIDO (NOMBRE_ESTADO, DESCRIPCION)
SELECT Estado,
       CASE Estado WHEN 'Entregado' THEN 'Pedido atendido y cobrado'
                   WHEN 'Cancelado' THEN 'Pedido anulado antes de su entrega'
                   ELSE Estado END
FROM (SELECT DISTINCT Estado FROM COSTA_Y_SIERRA.dbo.Pedido) e
ORDER BY Estado;
GO

INSERT INTO dbo.DIM_METODO_PAGO (NOMBRE_METODO, DESCRIPCION, ESTADO)
SELECT MetodoPago,
       CASE MetodoPago WHEN 'Efectivo' THEN 'Pago en efectivo'
                       WHEN 'Yape'     THEN 'Billetera digital Yape'
                       WHEN 'Plin'     THEN 'Billetera digital Plin'
                       WHEN 'Tarjeta'  THEN 'Tarjeta de débito o crédito'
                       ELSE MetodoPago END,
       'Activo'
FROM (SELECT DISTINCT MetodoPago FROM COSTA_Y_SIERRA.dbo.Pago) m
ORDER BY MetodoPago;
GO

-- ================================================================ CARGA DE HECHOS
-- Costo de insumos por porcion = suma(cantidad de receta * costo promedio ponderado de compra del insumo)
IF OBJECT_ID('tempdb..#CostoPlato') IS NOT NULL DROP TABLE #CostoPlato;

;WITH CostoIng AS (
    SELECT IdIngrediente, SUM(Subtotal) / NULLIF(SUM(Cantidad), 0) AS CostoUnit
    FROM COSTA_Y_SIERRA.dbo.DetalleCompra
    GROUP BY IdIngrediente
)
SELECT pi.IdPlato, SUM(pi.Cantidad * ci.CostoUnit) AS CostoPorcion
INTO #CostoPlato
FROM COSTA_Y_SIERRA.dbo.PlatoIngrediente pi
JOIN CostoIng ci ON ci.IdIngrediente = pi.IdIngrediente
GROUP BY pi.IdPlato;
GO

-- Estrella 1
INSERT INTO dbo.FACT_VENTAS (ID_FECHA, ID_SUCURSAL, ID_PLATO, ID_CLIENTE, ID_SERVICIO, ID_PEDIDO,
                             CANTIDAD, PRECIO_UNITARIO, IMPORTE, DESCUENTO, COSTO)
SELECT CONVERT(INT, CONVERT(CHAR(8), p.FechaPedido, 112)),
       p.IdLocal, d.IdPlato, p.IdCliente, p.IdCanalVenta, p.IdPedido,
       d.Cantidad, d.PrecioUnitario, d.Subtotal,
       CASE WHEN d.Cantidad * pl.Precio > d.Subtotal THEN d.Cantidad * pl.Precio - d.Subtotal ELSE 0 END,
       ROUND(d.Cantidad * ISNULL(cp.CostoPorcion, 0), 2)
FROM COSTA_Y_SIERRA.dbo.DetallePedido d
JOIN COSTA_Y_SIERRA.dbo.Pedido p ON p.IdPedido = d.IdPedido
JOIN COSTA_Y_SIERRA.dbo.Plato pl ON pl.IdPlato = d.IdPlato
LEFT JOIN #CostoPlato cp ON cp.IdPlato = d.IdPlato
WHERE p.Estado <> 'Cancelado';
GO

-- Estrella 2
INSERT INTO dbo.FACT_PEDIDOS_OPERACIONES (ID_FECHA, ID_HORA, ID_SUCURSAL, ID_SERVICIO, ID_EMPLEADO, ID_ESTADO_PEDIDO, ID_PEDIDO,
                                          NUMERO_TICKETS, NUMERO_ITEMS, IMPORTE_VENTA,
                                          TIEMPO_PREPARACION_MIN, TIEMPO_ENTREGA_MIN, TIEMPO_TOTAL_MIN)
SELECT CONVERT(INT, CONVERT(CHAR(8), p.FechaPedido, 112)),
       DATEPART(HOUR, p.HoraPedido) * 100 + DATEPART(MINUTE, p.HoraPedido),
       p.IdLocal, p.IdCanalVenta, p.IdTrabajador, ep.ID_ESTADO_PEDIDO, p.IdPedido,
       1,
       ISNULL(it.Items, 0),
       CASE WHEN p.Estado = 'Cancelado' THEN 0 ELSE p.Total END,
       p.TiempoPreparacionMin,
       p.TiempoEntregaMin,
       p.TiempoPreparacionMin + p.TiempoEntregaMin
FROM COSTA_Y_SIERRA.dbo.Pedido p
JOIN dbo.DIM_ESTADO_PEDIDO ep ON ep.NOMBRE_ESTADO = p.Estado
LEFT JOIN (SELECT IdPedido, SUM(Cantidad) AS Items
           FROM COSTA_Y_SIERRA.dbo.DetallePedido GROUP BY IdPedido) it ON it.IdPedido = p.IdPedido;
GO

-- Estrella 3
INSERT INTO dbo.FACT_CLIENTE_PAGOS (ID_FECHA, ID_HORA, ID_SUCURSAL, ID_CLIENTE, ID_SERVICIO, ID_METODO_PAGO, ID_PEDIDO,
                                    NUMERO_TICKETS, IMPORTE_VENTA, VISITAS_CLIENTE)
SELECT CONVERT(INT, CONVERT(CHAR(8), pg.FechaPago, 112)),
       DATEPART(HOUR, pg.FechaPago) * 100 + DATEPART(MINUTE, pg.FechaPago),
       p.IdLocal, p.IdCliente, p.IdCanalVenta, mp.ID_METODO_PAGO, p.IdPedido,
       1, pg.Monto, 1
FROM COSTA_Y_SIERRA.dbo.Pago pg
JOIN COSTA_Y_SIERRA.dbo.Pedido p ON p.IdPedido = pg.IdPedido
JOIN dbo.DIM_METODO_PAGO mp ON mp.NOMBRE_METODO = pg.MetodoPago
WHERE pg.Estado = 'Pagado';
GO

-- ================================================================ CONTROL
SELECT 'FACT_VENTAS' AS tabla, COUNT(*) AS filas, SUM(IMPORTE) AS importe FROM dbo.FACT_VENTAS
UNION ALL SELECT 'FACT_PEDIDOS_OPERACIONES', COUNT(*), SUM(IMPORTE_VENTA) FROM dbo.FACT_PEDIDOS_OPERACIONES
UNION ALL SELECT 'FACT_CLIENTE_PAGOS', COUNT(*), SUM(IMPORTE_VENTA) FROM dbo.FACT_CLIENTE_PAGOS;
-- Los 3 importes deben coincidir (las 3 estrellas cuentan el mismo dinero cobrado).
GO