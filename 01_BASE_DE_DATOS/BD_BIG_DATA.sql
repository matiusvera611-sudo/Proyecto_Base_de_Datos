CREATE DATABASE COSTA_Y_SIERRA;
GO
USE COSTA_Y_SIERRA;
GO
CREATE TABLE Local (
    IdLocal INT IDENTITY(1,1) PRIMARY KEY,
    NombreLocal VARCHAR(100) NOT NULL,
    Direccion VARCHAR(200),
    Telefono VARCHAR(20),
    Estado VARCHAR(20)
);
GO
CREATE TABLE Cliente (
    IdCliente INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    Documento VARCHAR(20),
    Telefono VARCHAR(20),
    Correo VARCHAR(100)
);
GO
CREATE TABLE Cargo (
    IdCargo INT IDENTITY(1,1) PRIMARY KEY,
    NombreCargo VARCHAR(100) NOT NULL,
    Descripcion VARCHAR(250)
);
GO
CREATE TABLE TipoComida (
    IdTipoComida INT IDENTITY(1,1) PRIMARY KEY,
    NombreTipo VARCHAR(100) NOT NULL,
    Descripcion VARCHAR(250)
);
GO
CREATE TABLE CanalVenta (
    IdCanalVenta INT IDENTITY(1,1) PRIMARY KEY,
    NombreCanal VARCHAR(100) NOT NULL,
    Descripcion VARCHAR(250)
);
GO
CREATE TABLE Proveedor (
    IdProveedor INT IDENTITY(1,1) PRIMARY KEY,
    NombreProveedor VARCHAR(150) NOT NULL,
    Documento VARCHAR(20),
    Telefono VARCHAR(20),
    Direccion VARCHAR(200),
    Correo VARCHAR(100)
);
GO
CREATE TABLE Ingrediente (
    IdIngrediente INT IDENTITY(1,1) PRIMARY KEY,
    NombreIngrediente VARCHAR(100) NOT NULL,
    UnidadMedida VARCHAR(30),
    StockMinimo DECIMAL(12,2)
);
GO
CREATE TABLE Turno (
    IdTurno INT IDENTITY(1,1) PRIMARY KEY,
    NombreTurno VARCHAR(50) NOT NULL,
    HoraInicio TIME,
    HoraFin TIME
);
GO
CREATE TABLE Mesa (
    IdMesa INT IDENTITY(1,1) PRIMARY KEY,
    IdLocal INT NOT NULL,
    NumeroMesa INT NOT NULL,
    Capacidad INT,
    Estado VARCHAR(20),
    FOREIGN KEY (IdLocal) REFERENCES Local(IdLocal)
);
GO
CREATE TABLE Caja (
    IdCaja INT IDENTITY(1,1) PRIMARY KEY,
    IdLocal INT NOT NULL,
    NombreCaja VARCHAR(100) NOT NULL,
    Estado VARCHAR(20),
    FOREIGN KEY (IdLocal) REFERENCES Local(IdLocal)
);
GO
CREATE TABLE Categoria (
    IdCategoria INT IDENTITY(1,1) PRIMARY KEY,
    IdTipoComida INT NOT NULL,
    NombreCategoria VARCHAR(100) NOT NULL,
    Descripcion VARCHAR(250),
    FOREIGN KEY (IdTipoComida)
    REFERENCES TipoComida(IdTipoComida)
);
GO

CREATE TABLE Trabajador (
    IdTrabajador INT IDENTITY(1,1) PRIMARY KEY,
    IdLocal INT NOT NULL,
    IdCargo INT NOT NULL,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    Documento VARCHAR(20),
    Telefono VARCHAR(20),
    Estado VARCHAR(20),
    FOREIGN KEY (IdLocal) REFERENCES Local(IdLocal),
    FOREIGN KEY (IdCargo) REFERENCES Cargo(IdCargo)
);
GO

CREATE TABLE Plato (
    IdPlato INT IDENTITY(1,1) PRIMARY KEY,
    IdCategoria INT NOT NULL,
    NombrePlato VARCHAR(150) NOT NULL,
    Descripcion VARCHAR(250),
    Precio DECIMAL(12,2) NOT NULL,
    Estado VARCHAR(20),
    FOREIGN KEY (IdCategoria)
    REFERENCES Categoria(IdCategoria)
);
GO

CREATE TABLE Inventario (
    IdInventario INT IDENTITY(1,1) PRIMARY KEY,
    IdLocal INT NOT NULL,
    IdIngrediente INT NOT NULL,
    StockActual DECIMAL(12,2) NOT NULL,
    FechaActualizacion DATETIME,
    FOREIGN KEY (IdLocal) REFERENCES Local(IdLocal),
    FOREIGN KEY (IdIngrediente)
    REFERENCES Ingrediente(IdIngrediente)
);
GO

CREATE TABLE Pedido (
    IdPedido INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT NOT NULL,
    IdLocal INT NOT NULL,
    IdMesa INT NULL,
    IdTrabajador INT NOT NULL,
    IdCanalVenta INT NOT NULL,
    FechaPedido DATE NOT NULL,
    HoraPedido TIME NOT NULL,
    Estado VARCHAR(30),
    Total DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (IdCliente) REFERENCES Cliente(IdCliente),
    FOREIGN KEY (IdLocal) REFERENCES Local(IdLocal),
    FOREIGN KEY (IdMesa) REFERENCES Mesa(IdMesa),
    FOREIGN KEY (IdTrabajador) REFERENCES Trabajador(IdTrabajador),
    FOREIGN KEY (IdCanalVenta)
    REFERENCES CanalVenta(IdCanalVenta)
);
GO

CREATE TABLE Reserva (
    IdReserva INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT NOT NULL,
    IdMesa INT NOT NULL,
    FechaReserva DATE NOT NULL,
    HoraReserva TIME NOT NULL,
    CantidadPersonas INT NOT NULL,
    Estado VARCHAR(30),
    FOREIGN KEY (IdCliente) REFERENCES Cliente(IdCliente),
    FOREIGN KEY (IdMesa) REFERENCES Mesa(IdMesa)
);
GO

CREATE TABLE Pago (
    IdPago INT IDENTITY(1,1) PRIMARY KEY,
    IdPedido INT NOT NULL,
    FechaPago DATETIME NOT NULL,
    MetodoPago VARCHAR(50),
    Monto DECIMAL(12,2) NOT NULL,
    Estado VARCHAR(30),
    FOREIGN KEY (IdPedido) REFERENCES Pedido(IdPedido)
);
GO

CREATE TABLE DetallePedido (
    IdDetallePedido INT IDENTITY(1,1) PRIMARY KEY,
    IdPedido INT NOT NULL,
    IdPlato INT NOT NULL,
    Cantidad INT NOT NULL,
    PrecioUnitario DECIMAL(12,2) NOT NULL,
    Subtotal DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (IdPedido) REFERENCES Pedido(IdPedido),
    FOREIGN KEY (IdPlato) REFERENCES Plato(IdPlato)
);
GO

CREATE TABLE PlatoIngrediente (
    IdPlato INT NOT NULL,
    IdIngrediente INT NOT NULL,
    Cantidad DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (IdPlato, IdIngrediente),
    FOREIGN KEY (IdPlato) REFERENCES Plato(IdPlato),
    FOREIGN KEY (IdIngrediente)
    REFERENCES Ingrediente(IdIngrediente)
);
GO

CREATE TABLE Compra (
    IdCompra INT IDENTITY(1,1) PRIMARY KEY,
    IdProveedor INT NOT NULL,
    IdLocal INT NOT NULL,
    IdTrabajador INT NOT NULL,
    FechaCompra DATE NOT NULL,
    Total DECIMAL(12,2) NOT NULL,
    Estado VARCHAR(30),

    FOREIGN KEY (IdProveedor)
        REFERENCES Proveedor(IdProveedor),
    FOREIGN KEY (IdLocal) REFERENCES Local(IdLocal),
    FOREIGN KEY (IdTrabajador)
        REFERENCES Trabajador(IdTrabajador)
);
GO

CREATE TABLE DetalleCompra (
    IdDetalleCompra INT IDENTITY(1,1) PRIMARY KEY,
    IdCompra INT NOT NULL,
    IdIngrediente INT NOT NULL,
    Cantidad DECIMAL(12,2) NOT NULL,
    PrecioUnitario DECIMAL(12,2) NOT NULL,
    Subtotal DECIMAL(12,2) NOT NULL,

    FOREIGN KEY (IdCompra) REFERENCES Compra(IdCompra),
    FOREIGN KEY (IdIngrediente)
        REFERENCES Ingrediente(IdIngrediente)
);
GO

CREATE TABLE AperturaCaja (
    IdApertura INT IDENTITY(1,1) PRIMARY KEY,
    IdCaja INT NOT NULL,
    IdTrabajador INT NOT NULL,
    FechaApertura DATETIME NOT NULL,
    MontoInicial DECIMAL(12,2) NOT NULL,
    FechaCierre DATETIME NULL,
    MontoFinal DECIMAL(12,2) NULL,
    Estado VARCHAR(30),

    FOREIGN KEY (IdCaja) REFERENCES Caja(IdCaja),
    FOREIGN KEY (IdTrabajador)
        REFERENCES Trabajador(IdTrabajador)
);
GO

CREATE TABLE MovimientoCaja (
    IdMovimientoCaja INT IDENTITY(1,1) PRIMARY KEY,
    IdApertura INT NOT NULL,
    IdPedido INT NULL,
    TipoMovimiento VARCHAR(50) NOT NULL,
    Monto DECIMAL(12,2) NOT NULL,
    FechaMovimiento DATETIME NOT NULL,
    Descripcion VARCHAR(250),

    FOREIGN KEY (IdApertura)
        REFERENCES AperturaCaja(IdApertura),
    FOREIGN KEY (IdPedido) REFERENCES Pedido(IdPedido)
);
GO

CREATE TABLE MovimientoInventario (
    IdMovimiento INT IDENTITY(1,1) PRIMARY KEY,
    IdInventario INT NOT NULL,
    IdTrabajador INT NOT NULL,
    TipoMovimiento VARCHAR(50) NOT NULL,
    Cantidad DECIMAL(12,2) NOT NULL,
    FechaMovimiento DATETIME NOT NULL,
    Descripcion VARCHAR(250),

    FOREIGN KEY (IdInventario)
        REFERENCES Inventario(IdInventario),
    FOREIGN KEY (IdTrabajador)
        REFERENCES Trabajador(IdTrabajador)
);
GO

CREATE TABLE AsignacionTurno (
    IdAsignacion INT IDENTITY(1,1) PRIMARY KEY,
    IdTrabajador INT NOT NULL,
    IdTurno INT NOT NULL,
    Fecha DATE NOT NULL,
    FOREIGN KEY (IdTrabajador)
    REFERENCES Trabajador(IdTrabajador),
    FOREIGN KEY (IdTurno) REFERENCES Turno(IdTurno)
);
GO
