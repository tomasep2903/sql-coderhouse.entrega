CREATE DATABASE capstone_project;

-- Borramos en orden inverso para evitar conflictos de claves foráneas al reiniciar
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS productos;
DROP TABLE IF EXISTS clientes;

-- Garantizamos identidad única por email y fecha obligatoria para medir antigüedad
CREATE TABLE clientes (
    cliente_id     SERIAL       PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    email          VARCHAR(150) UNIQUE,
    ciudad         VARCHAR(60),                 -- Opcional: puede venir sin informar
    fecha_registro DATE         NOT NULL
);

-- Evitamos precios negativos y aseguramos exactitud decimal en moneda
CREATE TABLE productos (
    producto_id  SERIAL        PRIMARY KEY,
    nombre       VARCHAR(100)  NOT NULL,
    categoria    VARCHAR(50)   NOT NULL,
    precio_lista NUMERIC(10,2) NOT NULL CHECK (precio_lista >= 0)
);

-- Aseguramos integridad referencial y cantidades válidas; permitimos NULL en fecha y precio para tratarlos luego con COALESCE
CREATE TABLE pedidos (
    pedido_id       SERIAL        PRIMARY KEY,
    cliente_id      INT           NOT NULL REFERENCES clientes(cliente_id),
    producto_id     INT           NOT NULL REFERENCES productos(producto_id),
    fecha_pedido    DATE,                       -- Nulo permitido para limpieza con COALESCE
    cantidad        INT           NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10,2),              -- Nulo permitido para imputar con precio_lista
    estado          VARCHAR(20)   NOT NULL DEFAULT 'entregado'
);

BEGIN;

-- Insertamos clientes con algunos NULL en ciudad y email para simular datos faltantes
INSERT INTO clientes (nombre, email, ciudad, fecha_registro) VALUES
('Sol Andreo', 'sol.andreo@email.com', 'Buenos Aires', '2026-04-05'),
('Lucía Fernández', 'lucia.fernandez@email.com', 'Buenos Aires', '2025-01-10'),
('Mateo González', 'mateo.gonzalez@email.com', 'Córdoba', '2025-01-14'),
('Valentina Rodríguez', NULL, NULL, '2025-01-19'),
('Santiago López', 'santiago.lopez@email.com', 'Rosario', '2025-01-25'),
('Camila Martínez', 'camila.martinez@email.com', 'Mendoza', '2025-02-02'),
('Tomás Pérez', 'tomas.perez@email.com', 'La Plata', '2025-02-08'),
('Sofía Sánchez', 'sofia.sanchez@email.com', NULL, '2025-02-15'),
('Benjamín Romero', 'benjamin.romero@email.com', 'Mar del Plata', '2025-02-21'),
('Martina Sosa', 'martina.sosa@email.com', 'Salta', '2025-03-03'),
('Joaquín Torres', 'joaquin.torres@email.com', 'Buenos Aires', '2025-03-11'),
('Isabella Álvarez', 'isabella.alvarez@email.com', 'Tucumán', '2025-03-18'),
('Thiago Ruiz', NULL, NULL, '2025-03-27'),
('Catalina Ramírez', 'catalina.ramirez@email.com', 'Neuquén', '2025-04-04'),
('Bautista Flores', 'bautista.flores@email.com', 'Bahía Blanca', '2025-04-12'),
('Emilia Benítez', 'emilia.benitez@email.com', 'Santa Fe', '2025-04-20'),
('Lautaro Acosta', 'lautaro.acosta@email.com', 'Buenos Aires', '2025-05-01'),
('Julieta Medina', 'julieta.medina@email.com', NULL, '2025-05-09'),
('Santino Herrera', 'santino.herrera@email.com', 'Córdoba', '2025-05-16'),
('Olivia Suárez', 'olivia.suarez@email.com', 'Rosario', '2025-05-24'),
('Felipe Aguirre', 'felipe.aguirre@email.com', 'Mendoza', '2025-06-02'),
('Mía Giménez', 'mia.gimenez@email.com', 'La Plata', '2025-06-10'),
('Lucas Molina', 'lucas.molina@email.com', NULL, '2025-06-18'),
('Emma Castro', 'emma.castro@email.com', 'Mar del Plata', '2025-06-25'),
('Ignacio Ortiz', 'ignacio.ortiz@email.com', 'Salta', '2025-07-04'),
('Victoria Silva', 'victoria.silva@email.com', 'Neuquén', '2025-07-13'),
('Agustín Núñez', 'agustin.nunez@email.com', 'Tucumán', '2025-07-21'),
('Zoe Morales', 'zoe.morales@email.com', 'Buenos Aires', '2025-08-01'),
('Franco Vega', 'franco.vega@email.com', 'Santa Fe', '2025-08-12'),
('Renata Ríos', 'renata.rios@email.com', 'Bahía Blanca', '2025-08-23'),
('Dylan Mendoza', 'dylan.mendoza@email.com', 'Córdoba', '2025-09-02');

-- Insertamos la carta de productos con precios en pesos argentinos
INSERT INTO productos (nombre, categoria, precio_lista) VALUES
('Hamburguesa Clásica Simple', 'Hamburguesas', 6800.00),
('Hamburguesa Doble con Queso', 'Hamburguesas', 8900.00),
('Hamburguesa Triple Bacon', 'Hamburguesas', 10800.00),
('Hamburguesa Crispy Chicken', 'Hamburguesas', 8400.00),
('Hamburguesa Veggie Medallón', 'Hamburguesas', 8100.00),
('Papas Fritas Regulares', 'Acompañamientos', 3800.00),
('Papas Fritas Grandes', 'Acompañamientos', 4800.00),
('Papas con Cheddar y Bacon', 'Acompañamientos', 6400.00),
('Aros de Cebolla x8', 'Acompañamientos', 5100.00),
('Nuggets de Pollo x6', 'Acompañamientos', 5500.00),
('Nuggets de Pollo x10', 'Acompañamientos', 7900.00),
('Coca-Cola Mediana 500ml', 'Bebidas', 2900.00),
('Coca-Cola Grande 750ml', 'Bebidas', 3600.00),
('Sprite Mediana 500ml', 'Bebidas', 2900.00),
('Agua Mineral Sin Gas 500ml', 'Bebidas', 2400.00),
('Agua Saborizada Naranja 500ml', 'Bebidas', 2700.00),
('Batido de Vainilla', 'Postres', 4900.00),
('Batido de Chocolate', 'Postres', 4900.00),
('Batido de Frutilla', 'Postres', 4900.00),
('Sundae con Salsa de Chocolate', 'Postres', 4100.00),
('Sundae con Dulce de Leche', 'Postres', 4200.00),
('Cono de Helado Vainilla', 'Postres', 2500.00),
('Combo Doble Queso + Papas + Coca-Cola', 'Combos', 12900.00),
('Combo Triple Bacon + Papas Grandes + Coca-Cola', 'Combos', 15200.00),
('Combo Crispy Chicken + Papas + Coca-Cola', 'Combos', 12200.00),
('Combo Familiar 4 Hamburguesas + 2 Papas Grandes', 'Combos', 34500.00),
('Salsa Barbacoa', 'Salsas', 1100.00),
('Salsa Mostaza y Miel', 'Salsas', 1100.00),
('Salsa Cheddar Extra', 'Salsas', 1500.00),
('Café Americano', 'Cafetería', 3100.00);

-- Insertamos pedidos vinculados a clientes y productos (1..30),
-- con algunos NULL en fecha_pedido y precio_unitario para limpiar luego con COALESCE
INSERT INTO pedidos (cliente_id, producto_id, fecha_pedido, cantidad, precio_unitario, estado) VALUES
(1, 23, '2025-01-15', 1, 12900.00, 'entregado'),
(2, 2,  '2025-01-18', 2, 8900.00,  'entregado'),
(3, 12, NULL,         1, 2900.00,  'entregado'),
(4, 24, '2025-01-29', 1, NULL,     'entregado'),
(5, 7,  '2025-02-05', 2, 4800.00,  'entregado'),
(6, 26, '2025-02-10', 1, 34500.00, 'entregado'),
(7, 4,  '2025-02-17', 1, 8400.00,  'cancelado'),
(8, 21, NULL,         2, NULL,     'entregado'),
(9, 10, '2025-03-06', 1, 5500.00,  'entregado'),
(10, 23, '2025-03-14', 2, 12900.00, 'entregado'),
(11, 13, '2025-03-20', 3, 3600.00,  'entregado'),
(12, 8,  '2025-03-29', 1, NULL,     'entregado'),
(1, 3,  '2025-04-06', 2, 10800.00, 'entregado'),
(14, 18, '2025-04-15', 1, 4900.00,  'entregado'),
(15, 25, NULL,         1, 12200.00, 'pendiente'),
(16, 26, '2025-05-04', 1, 34500.00, 'entregado'),
(17, 6,  '2025-05-11', 2, 3800.00,  'entregado'),
(18, 24, '2025-05-19', 1, 15200.00, 'entregado'),
(19, 1,  '2025-05-26', 2, 6800.00,  'entregado'),
(20, 22, '2025-06-04', 3, NULL,     'entregado'),
(2, 23, '2025-06-12', 1, 12900.00, 'entregado'),
(22, 9,  '2025-06-20', 1, 5100.00,  'cancelado'),
(23, 26, '2025-06-28', 1, 34500.00, 'entregado'),
(24, 14, NULL,         2, 2900.00,  'entregado'),
(25, 27, '2025-07-15', 2, 1100.00,  'entregado'),
(26, 30, '2025-07-23', 1, 3100.00,  'entregado'),
(1, 24, '2025-08-03', 2, NULL,     'entregado'),
(28, 5,  '2025-08-14', 1, 8100.00,  'entregado'),
(29, 11, '2025-08-25', 1, 7900.00,  'entregado'),
(10, 26, '2025-09-05', 1, 34500.00, 'entregado');

COMMIT;
