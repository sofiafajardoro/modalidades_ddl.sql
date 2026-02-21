-- ============================================
-- SISTEMA DE ENVÍO DE ENCOMIENDAS
-- ============================================

CREATE TABLE cliente_envio (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE,
    telefono VARCHAR(20)
);

CREATE TABLE sucursal (
    id_sucursal SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL
);

CREATE TABLE tarifa (
    id_tarifa SERIAL PRIMARY KEY,
    descripcion VARCHAR(100),
    precio NUMERIC(10,2) NOT NULL CHECK (precio >= 0)
);

CREATE TABLE encomienda (
    id_encomienda SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL REFERENCES cliente_envio(id_cliente),
    id_sucursal INT NOT NULL REFERENCES sucursal(id_sucursal),
    id_tarifa INT NOT NULL REFERENCES tarifa(id_tarifa),
    fecha_envio DATE NOT NULL,
    peso NUMERIC(8,2) CHECK (peso > 0)
);

CREATE TABLE estado (
    id_estado SERIAL PRIMARY KEY,
    descripcion VARCHAR(50) NOT NULL
);

CREATE TABLE historial_estado (
    id_encomienda INT REFERENCES encomienda(id_encomienda) ON DELETE CASCADE,
    id_estado INT REFERENCES estado(id_estado),
    fecha_estado TIMESTAMP NOT NULL,
    PRIMARY KEY (id_encomienda, id_estado, fecha_estado)
);

-- ============================================
-- SISTEMA DE VENTA RETAIL
-- ============================================

CREATE TABLE cliente_retail (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE
);

CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE producto (
    id_producto SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio NUMERIC(10,2) NOT NULL CHECK (precio >= 0),
    id_categoria INT REFERENCES categoria(id_categoria)
);

CREATE TABLE pedido (
    id_pedido SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL REFERENCES cliente_retail(id_cliente),
    fecha DATE NOT NULL
);

CREATE TABLE detalle_pedido (
    id_pedido INT REFERENCES pedido(id_pedido) ON DELETE CASCADE,
    id_producto INT REFERENCES producto(id_producto),
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10,2) NOT NULL CHECK (precio_unitario >= 0),
    PRIMARY KEY (id_pedido, id_producto)
);

CREATE TABLE pago (
    id_pago SERIAL PRIMARY KEY,
    id_pedido INT UNIQUE REFERENCES pedido(id_pedido),
    monto NUMERIC(12,2) CHECK (monto >= 0),
    metodo VARCHAR(50)
);

-- ============================================
-- SISTEMA ADMINISTRADOR DE CUENTAS BANCARIAS
-- ============================================

CREATE TABLE cliente_banco (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    rut VARCHAR(12) UNIQUE
);

CREATE TABLE tipo_cuenta (
    id_tipo_cuenta SERIAL PRIMARY KEY,
    descripcion VARCHAR(50) NOT NULL
);

CREATE TABLE cuenta (
    id_cuenta SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL REFERENCES cliente_banco(id_cliente),
    id_tipo_cuenta INT REFERENCES tipo_cuenta(id_tipo_cuenta),
    saldo NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (saldo >= 0)
);

CREATE TABLE tipo_transaccion (
    id_tipo_transaccion SERIAL PRIMARY KEY,
    descripcion VARCHAR(50) NOT NULL
);

CREATE TABLE transaccion (
    id_transaccion SERIAL PRIMARY KEY,
    id_cuenta INT NOT NULL REFERENCES cuenta(id_cuenta) ON DELETE CASCADE,
    id_tipo_transaccion INT REFERENCES tipo_transaccion(id_tipo_transaccion),
    monto NUMERIC(14,2) NOT NULL CHECK (monto > 0),
    fecha TIMESTAMP NOT NULL
);

SELECT p.id_pedido, c.nombre, pr.nombre, dp.cantidad
FROM pedido p
JOIN cliente_retail c ON p.id_cliente = c.id_cliente
JOIN detalle_pedido dp ON p.id_pedido = dp.id_pedido
JOIN producto pr ON dp.id_producto = pr.id_producto;