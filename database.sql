-- Base distribuidora_ipap - TP Final (v2: visibilidad, IVA, vencimiento, provincias y cobertura)
-- Brian Iván Hollweg

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS distribuidora_ipap;
CREATE DATABASE distribuidora_ipap CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE distribuidora_ipap;

-- CreateTable
CREATE TABLE `categorias` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(60) NOT NULL,
    `descripcion` VARCHAR(255) NULL,

    UNIQUE INDEX `categorias_nombre_key`(`nombre`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `proveedores` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre_empresa` VARCHAR(100) NOT NULL,
    `contacto` VARCHAR(100) NOT NULL,
    `telefono` VARCHAR(30) NOT NULL,
    `email` VARCHAR(100) NOT NULL,
    `direccion` VARCHAR(150) NOT NULL,
    `localidad` VARCHAR(60) NOT NULL,
    `codigo_postal` VARCHAR(8) NOT NULL,
    `id_provincia` INTEGER NOT NULL,
    `cuit` VARCHAR(20) NOT NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `proveedores_cuit_key`(`cuit`),
    INDEX `proveedores_id_provincia_idx`(`id_provincia`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `productos` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    `descripcion` TEXT NULL,
    `precio` DECIMAL(10, 2) NOT NULL,
    `stock` INTEGER NOT NULL DEFAULT 0,
    `alicuota_iva` DECIMAL(4, 2) NOT NULL DEFAULT 21.00,
    `fecha_vencimiento` DATE NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,
    `id_categoria` INTEGER NOT NULL,
    `id_proveedor` INTEGER NOT NULL,

    INDEX `productos_id_categoria_idx`(`id_categoria`),
    INDEX `productos_id_proveedor_idx`(`id_proveedor`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `empleados` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(50) NOT NULL,
    `apellido` VARCHAR(50) NOT NULL,
    `dni` VARCHAR(20) NOT NULL,
    `cargo` VARCHAR(50) NOT NULL,
    `email` VARCHAR(100) NOT NULL,
    `telefono` VARCHAR(30) NOT NULL,
    `fecha_ingreso` DATE NOT NULL,
    `fecha_nacimiento` DATE NOT NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `empleados_dni_key`(`dni`),
    UNIQUE INDEX `empleados_email_key`(`email`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `clientes` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    `cuit_dni` VARCHAR(20) NOT NULL,
    `telefono` VARCHAR(30) NOT NULL,
    `email` VARCHAR(100) NOT NULL,
    `direccion` VARCHAR(150) NOT NULL,
    `localidad` VARCHAR(60) NOT NULL,
    `codigo_postal` VARCHAR(8) NOT NULL,
    `id_provincia` INTEGER NOT NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `clientes_cuit_dni_key`(`cuit_dni`),
    INDEX `clientes_id_provincia_idx`(`id_provincia`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `companias_envio` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    `telefono` VARCHAR(30) NOT NULL,
    `email` VARCHAR(100) NOT NULL,
    `activo` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `companias_envio_nombre_key`(`nombre`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `pedidos` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `numero_factura` VARCHAR(25) NOT NULL,
    `fecha` DATETIME(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0),
    `id_cliente` INTEGER NOT NULL,
    `id_empleado` INTEGER NOT NULL,
    `id_compania_envio` INTEGER NOT NULL,
    `estado` ENUM('Pendiente', 'Enviado', 'Entregado', 'Cancelado') NOT NULL DEFAULT 'Pendiente',
    `subtotal_neto` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `iva` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `total` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,

    UNIQUE INDEX `pedidos_numero_factura_key`(`numero_factura`),
    INDEX `pedidos_id_cliente_idx`(`id_cliente`),
    INDEX `pedidos_id_empleado_idx`(`id_empleado`),
    INDEX `pedidos_id_compania_envio_idx`(`id_compania_envio`),
    INDEX `pedidos_fecha_idx`(`fecha`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `pedidos_detalle` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `id_pedido` INTEGER NOT NULL,
    `id_producto` INTEGER NOT NULL,
    `cantidad` INTEGER NOT NULL,
    `precio_unitario` DECIMAL(10, 2) NOT NULL,
    `subtotal` DECIMAL(10, 2) NOT NULL,
    `alicuota_iva` DECIMAL(4, 2) NOT NULL DEFAULT 21.00,
    `iva` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,

    INDEX `pedidos_detalle_id_producto_idx`(`id_producto`),
    UNIQUE INDEX `pedidos_detalle_id_pedido_id_producto_key`(`id_pedido`, `id_producto`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `usuarios` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `email` VARCHAR(100) NOT NULL,
    `password_hash` VARCHAR(60) NOT NULL,
    `rol` ENUM('admin', 'empleado') NOT NULL DEFAULT 'empleado',
    `id_empleado` INTEGER NULL,

    UNIQUE INDEX `usuarios_email_key`(`email`),
    UNIQUE INDEX `usuarios_id_empleado_key`(`id_empleado`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `provincias` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(60) NOT NULL,

    UNIQUE INDEX `provincias_nombre_key`(`nombre`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `companias_envio_provincias` (
    `id_compania` INTEGER NOT NULL,
    `id_provincia` INTEGER NOT NULL,

    INDEX `companias_envio_provincias_id_provincia_idx`(`id_provincia`),
    PRIMARY KEY (`id_compania`, `id_provincia`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `proveedores` ADD CONSTRAINT `fk_proveedores_provincia` FOREIGN KEY (`id_provincia`) REFERENCES `provincias`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `productos` ADD CONSTRAINT `fk_productos_categoria` FOREIGN KEY (`id_categoria`) REFERENCES `categorias`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `productos` ADD CONSTRAINT `fk_productos_proveedor` FOREIGN KEY (`id_proveedor`) REFERENCES `proveedores`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `clientes` ADD CONSTRAINT `fk_clientes_provincia` FOREIGN KEY (`id_provincia`) REFERENCES `provincias`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `pedidos` ADD CONSTRAINT `fk_pedidos_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `clientes`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `pedidos` ADD CONSTRAINT `fk_pedidos_empleado` FOREIGN KEY (`id_empleado`) REFERENCES `empleados`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `pedidos` ADD CONSTRAINT `fk_pedidos_compania` FOREIGN KEY (`id_compania_envio`) REFERENCES `companias_envio`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `pedidos_detalle` ADD CONSTRAINT `fk_detalle_pedido` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `pedidos_detalle` ADD CONSTRAINT `fk_detalle_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `usuarios` ADD CONSTRAINT `fk_usuarios_empleado` FOREIGN KEY (`id_empleado`) REFERENCES `empleados`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `companias_envio_provincias` ADD CONSTRAINT `fk_cobertura_compania` FOREIGN KEY (`id_compania`) REFERENCES `companias_envio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `companias_envio_provincias` ADD CONSTRAINT `fk_cobertura_provincia` FOREIGN KEY (`id_provincia`) REFERENCES `provincias`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- checks (prisma no los tiene en el schema)
ALTER TABLE `productos` ADD CONSTRAINT `chk_productos_precio` CHECK (`precio` >= 0),
                        ADD CONSTRAINT `chk_productos_stock` CHECK (`stock` >= 0),
                        ADD CONSTRAINT `chk_productos_iva` CHECK (`alicuota_iva` IN (0, 10.5, 21, 27));
ALTER TABLE `pedidos` ADD CONSTRAINT `chk_pedidos_total` CHECK (`total` >= 0);
ALTER TABLE `pedidos_detalle` ADD CONSTRAINT `chk_detalle_cantidad` CHECK (`cantidad` > 0),
                              ADD CONSTRAINT `chk_detalle_precio` CHECK (`precio_unitario` >= 0);

-- ==========================================================
-- DATOS DE PRUEBA (SEEDING)
-- ==========================================================

-- Provincias (las 24 jurisdicciones)
INSERT INTO provincias (id, nombre) VALUES
(1, 'Buenos Aires'), (2, 'Ciudad Autónoma de Buenos Aires'), (3, 'Catamarca'), (4, 'Chaco'),
(5, 'Chubut'), (6, 'Córdoba'), (7, 'Corrientes'), (8, 'Entre Ríos'), (9, 'Formosa'), (10, 'Jujuy'),
(11, 'La Pampa'), (12, 'La Rioja'), (13, 'Mendoza'), (14, 'Misiones'), (15, 'Neuquén'),
(16, 'Río Negro'), (17, 'Salta'), (18, 'San Juan'), (19, 'San Luis'), (20, 'Santa Cruz'),
(21, 'Santa Fe'), (22, 'Santiago del Estero'), (23, 'Tierra del Fuego'), (24, 'Tucumán');

-- Categorías
INSERT INTO categorias (id, nombre, descripcion) VALUES
(1, 'Bebidas Sin Alcohol', 'Gaseosas, jugos, aguas minerales y saborizadas'),
(2, 'Bebidas Con Alcohol', 'Cervezas, vinos, aperitivos y licores'),
(3, 'Lácteos y Derivados', 'Leches, yogures, quesos y mantecas'),
(4, 'Almacén y Comestibles', 'Aceites, fideos, harinas, arroz y conservas'),
(5, 'Snacks y Golosinas', 'Galletitas, chocolates, alfajores y papas fritas');

-- Proveedores
INSERT INTO proveedores (id, nombre_empresa, contacto, telefono, email, direccion, localidad, codigo_postal, id_provincia, cuit) VALUES
(1, 'Molinos Río de la Plata', 'Carlos Bianchi', '011-4321-0001', 'ventas@molinos.com.ar', 'Av. Leandro N. Alem 1110', 'CABA', '1001', 2, '30-50012345-1'),
(2, 'Arcor S.A.I.C.', 'Mariana Ruiz', '0351-420-9000', 'comercial@arcor.com.ar', 'Av. Fulvio Pagani 487', 'Arroyito', '2434', 6, '30-50223344-2'),
(3, 'Cervecería y Maltería Quilmes', 'Esteban Quito', '011-4349-1000', 'contacto@quilmes.com.ar', '12 de Octubre y Gran Canaria', 'Quilmes', '1878', 1, '30-50119988-3'),
(4, 'Mastellone Hermanos S.A.', 'Laura Gómez', '0800-888-5324', 'ventas@laserenisima.com.ar', 'Almte. Brown 957', 'General Rodríguez', '1748', 1, '30-50334455-4'),
(5, 'Coca-Cola FEMSA Argentina', 'Gonzalo Morales', '011-4630-1500', 'distribucion@cocacola.com.ar', 'Amancio Alcorta 3570', 'CABA', '1437', 2, '30-50445566-5');

-- Productos: el precio es neto (sin IVA). Las alícuotas son de ejemplo.
-- El vino no tiene vencimiento (NULL); la leche vence pronto y el alfajor ya está vencido (no se puede vender).
INSERT INTO productos (id, nombre, descripcion, precio, stock, alicuota_iva, fecha_vencimiento, id_categoria, id_proveedor) VALUES
(1, 'Gaseosa Coca-Cola Original 2.25 L', 'Gaseosa cola botella retornable 2.25L pack x8', 2800.00, 150, 21.00, '2027-06-30', 1, 5),
(2, 'Agua Mineral Villavicencio 2 L', 'Agua mineral natural sin gas', 1200.00, 200, 21.00, '2027-10-31', 1, 5),
(3, 'Cerveza Quilmes Clásica 1 L', 'Cerveza rubia tradicional botella 1L', 2200.00, 120, 21.00, '2027-03-31', 2, 3),
(4, 'Vino Malbec Cafayate 750 ml', 'Vino tinto cosecha seleccionada', 3900.00, 80, 21.00, NULL, 2, 3),
(5, 'Leche Entera La Serenísima 1 L', 'Leche ultra pasterizada sachet 1L', 1450.00, 250, 10.50, '2026-12-20', 3, 4),
(6, 'Queso Cremoso La Serenísima 1 kg', 'Queso cremoso trozado por kilo', 7800.00, 60, 21.00, '2027-01-31', 3, 4),
(7, 'Aceite de Girasol Cocinero 1.5 L', 'Aceite comestible puro de girasol', 2400.00, 180, 21.00, '2027-11-30', 4, 1),
(8, 'Fideos Tallarines Matarazzo 500 g', 'Fideos secos al huevo paquete 500g', 1350.00, 220, 10.50, '2028-02-29', 4, 1),
(9, 'Galletitas Chocolinas 250 g', 'Galletitas dulces sabor chocolate', 1150.00, 300, 21.00, '2027-05-31', 5, 2),
(10, 'Alfajor Bon o Bon Chocolate Blanco 40 g', 'Alfajor relleno con pasta de maní', 750.00, 400, 21.00, '2026-12-10', 5, 2);

-- Empleados
INSERT INTO empleados (id, nombre, apellido, dni, cargo, email, telefono, fecha_ingreso, fecha_nacimiento) VALUES
(1, 'Martín', 'Palermo', '23111222', 'Gerente de Ventas', 'mpalermo@distribuidora.com', '011-5555-1001', '2021-03-01', '1980-04-12'),
(2, 'Román', 'Riquelme', '25333444', 'Preventista Mayorista', 'rriquelme@distribuidora.com', '011-5555-1002', '2022-06-15', '1985-06-24'),
(3, 'Guillermo', 'Barros', '24555666', 'Vendedor de Zona', 'gbarros@distribuidora.com', '011-5555-1003', '2023-01-10', '1984-09-15'),
(4, 'Marcelo', 'Delgado', '26777888', 'Administrativo de Facturación', 'mdelgado@distribuidora.com', '011-5555-1004', '2023-08-01', '1990-02-03');

-- Clientes
INSERT INTO clientes (id, nombre, cuit_dni, telefono, email, direccion, localidad, codigo_postal, id_provincia) VALUES
(1, 'Autoservicio San Cayetano', '30-71122334-9', '011-4765-8899', 'contacto@sancayetano.com.ar', 'Av. Mitre 2450', 'Avellaneda', '1870', 1),
(2, 'Kiosco El Sol', '20-33445566-7', '011-4201-3322', 'kioscoelsol@gmail.com', 'Calle 12 N° 580', 'La Plata', '1900', 1),
(3, 'Supermercado Central', '30-68990011-4', '011-4455-6677', 'administracion@supercentral.com', 'Belgrano 1230', 'Quilmes', '1878', 1),
(4, 'Restobar La Esquina', '30-75443322-1', '011-4822-9900', 'laesquina@restobar.com', 'Av. Santa Fe 3400', 'CABA', '1425', 2),
(5, 'Almacén Don Pepe', '27-29887766-3', '011-4999-1122', 'almacendonpepe@hotmail.com', 'Rivadavia 820', 'Morón', '1708', 1);

-- Compañías de Envíos
INSERT INTO companias_envio (id, nombre, telefono, email) VALUES
(1, 'Expreso Cargas Argentinas', '0810-333-2274', 'info@cargasargentinas.com.ar'),
(2, 'Logística Urbana SRL', '011-4700-1122', 'envios@logisticaurbana.com'),
(3, 'Distribuciones Flash Express', '011-4900-8844', 'contacto@flashexpress.com.ar');

-- Cobertura: Expreso Cargas llega a todo el país; Logística Urbana a CABA y Buenos Aires;
-- Flash Express además a Córdoba y Santa Fe
INSERT INTO companias_envio_provincias (id_compania, id_provincia)
SELECT 1, id FROM provincias;
INSERT INTO companias_envio_provincias (id_compania, id_provincia) VALUES
(2, 1), (2, 2),
(3, 1), (3, 2), (3, 6), (3, 21);

-- Pedidos (Facturación): total = subtotal_neto + iva
INSERT INTO pedidos (id, numero_factura, fecha, id_cliente, id_empleado, id_compania_envio, estado, subtotal_neto, iva, total) VALUES
(1, 'FAC-A-0001-00000101', '2024-05-10 10:30:00', 1, 2, 1, 'Entregado', 43600.00, 7518.00, 51118.00),
(2, 'FAC-A-0001-00000102', '2024-05-12 11:15:00', 2, 3, 2, 'Entregado', 18850.00, 3958.50, 22808.50),
(3, 'FAC-A-0001-00000103', '2024-05-15 15:45:00', 3, 2, 1, 'Enviado', 87200.00, 18312.00, 105512.00),
(4, 'FAC-B-0001-00000104', '2024-05-18 09:20:00', 4, 3, 3, 'Pendiente', 35400.00, 7434.00, 42834.00),
(5, 'FAC-B-0001-00000105', '2024-05-20 16:10:00', 5, 2, 2, 'Pendiente', 25650.00, 3864.00, 29514.00);

-- Detalle de los Pedidos
-- precio_unitario y alicuota_iva son los del momento de la venta, por eso no siempre coinciden con los actuales
-- Pedido 1: 10 Coca-Cola ($28000, IVA 21% $5880) + 12 Fideos ($15600, IVA 10,5% $1638)
INSERT INTO pedidos_detalle (id_pedido, id_producto, cantidad, precio_unitario, subtotal, alicuota_iva, iva) VALUES
(1, 1, 10, 2800.00, 28000.00, 21.00, 5880.00),
(1, 8, 12, 1300.00, 15600.00, 10.50, 1638.00);

-- Pedido 2: 15 Chocolinas ($17250, IVA $3622,50) + 2 Alfajores ($1600, IVA $336)
INSERT INTO pedidos_detalle (id_pedido, id_producto, cantidad, precio_unitario, subtotal, alicuota_iva, iva) VALUES
(2, 9, 15, 1150.00, 17250.00, 21.00, 3622.50),
(2, 10, 2, 800.00, 1600.00, 21.00, 336.00);

-- Pedido 3: 20 Cervezas ($44000, IVA $9240) + 8 Quesos ($43200, IVA $9072)
INSERT INTO pedidos_detalle (id_pedido, id_producto, cantidad, precio_unitario, subtotal, alicuota_iva, iva) VALUES
(3, 3, 20, 2200.00, 44000.00, 21.00, 9240.00),
(3, 6, 8, 5400.00, 43200.00, 21.00, 9072.00);

-- Pedido 4: 6 Vinos ($23400, IVA $4914) + 10 Aguas ($12000, IVA $2520)
INSERT INTO pedidos_detalle (id_pedido, id_producto, cantidad, precio_unitario, subtotal, alicuota_iva, iva) VALUES
(4, 4, 6, 3900.00, 23400.00, 21.00, 4914.00),
(4, 2, 10, 1200.00, 12000.00, 21.00, 2520.00);

-- Pedido 5: 10 Leches ($14500, IVA 10,5% $1522,50) + 5 Aceites ($11150, IVA $2341,50)
INSERT INTO pedidos_detalle (id_pedido, id_producto, cantidad, precio_unitario, subtotal, alicuota_iva, iva) VALUES
(5, 5, 10, 1450.00, 14500.00, 10.50, 1522.50),
(5, 7, 5, 2230.00, 11150.00, 21.00, 2341.50);

-- Usuarios de la API (capa de seguridad). Se guarda el hash bcrypt, nunca la contraseña.
-- admin@distribuidora.com / Admin-2026!       empleado@distribuidora.com / Empleado-2026!
-- id_empleado: la persona detrás de la cuenta (el empleado carga pedidos a su nombre)
INSERT INTO usuarios (id, email, password_hash, rol, id_empleado) VALUES
(1, 'admin@distribuidora.com', '$2b$12$essydd11LqmB/EG8r7jKKONZ2ouGCPIf/eRqioC.5wonwX1P0WvZ.', 'admin', 1),
(2, 'empleado@distribuidora.com', '$2b$12$87yzrLeTSBzKJf8/9e4w5u9DWNlwc2HJXxETnjjH3Y9ZhnJutjkju', 'empleado', 3);
