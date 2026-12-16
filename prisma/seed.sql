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
