-- v2: estado de visibilidad, IVA, vencimiento, fecha de nacimiento, provincias y cobertura de envíos.
-- Escrita a mano a partir de `prisma migrate diff`, porque el diff automático
--   * borraba la columna clientes.ciudad (DROP COLUMN) en vez de renombrarla: se perdían los datos;
--   * agregaba columnas NOT NULL sin valor para las filas que ya existen.
-- Por eso: se renombra, se agregan las columnas como NULL, se completan y recién después pasan a NOT NULL.

-- 1. Provincias (las 24 jurisdicciones)
CREATE TABLE `provincias` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(60) NOT NULL,

    UNIQUE INDEX `provincias_nombre_key`(`nombre`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

INSERT INTO `provincias` (`id`, `nombre`) VALUES
(1, 'Buenos Aires'), (2, 'Ciudad Autónoma de Buenos Aires'), (3, 'Catamarca'), (4, 'Chaco'),
(5, 'Chubut'), (6, 'Córdoba'), (7, 'Corrientes'), (8, 'Entre Ríos'), (9, 'Formosa'), (10, 'Jujuy'),
(11, 'La Pampa'), (12, 'La Rioja'), (13, 'Mendoza'), (14, 'Misiones'), (15, 'Neuquén'),
(16, 'Río Negro'), (17, 'Salta'), (18, 'San Juan'), (19, 'San Luis'), (20, 'Santa Cruz'),
(21, 'Santa Fe'), (22, 'Santiago del Estero'), (23, 'Tierra del Fuego'), (24, 'Tucumán');

-- 2. Clientes: ciudad pasa a ser localidad (RENAME conserva los datos)
ALTER TABLE `clientes` RENAME COLUMN `ciudad` TO `localidad`;
ALTER TABLE `clientes` ADD COLUMN `activo` BOOLEAN NOT NULL DEFAULT true,
    ADD COLUMN `codigo_postal` VARCHAR(8) NULL,
    ADD COLUMN `id_provincia` INTEGER NULL;
UPDATE `clientes` SET
    `id_provincia` = CASE WHEN `localidad` = 'CABA' THEN 2 ELSE 1 END,
    `codigo_postal` = CASE `localidad`
        WHEN 'Avellaneda' THEN '1870' WHEN 'La Plata' THEN '1900' WHEN 'Quilmes' THEN '1878'
        WHEN 'CABA' THEN '1425' WHEN 'Morón' THEN '1708' WHEN 'Lanús' THEN '1824'
        ELSE '0000' END; -- '0000': no se reconoció la localidad, hay que revisarlo a mano
ALTER TABLE `clientes` MODIFY `codigo_postal` VARCHAR(8) NOT NULL, MODIFY `id_provincia` INTEGER NOT NULL;
CREATE INDEX `clientes_id_provincia_idx` ON `clientes`(`id_provincia`);

-- 3. Proveedores (datos de los 5 proveedores de prueba)
ALTER TABLE `proveedores` ADD COLUMN `activo` BOOLEAN NOT NULL DEFAULT true,
    ADD COLUMN `codigo_postal` VARCHAR(8) NULL,
    ADD COLUMN `id_provincia` INTEGER NULL,
    ADD COLUMN `localidad` VARCHAR(60) NULL;
UPDATE `proveedores` SET
    `localidad` = CASE `id` WHEN 1 THEN 'CABA' WHEN 2 THEN 'Arroyito' WHEN 3 THEN 'Quilmes'
        WHEN 4 THEN 'General Rodríguez' WHEN 5 THEN 'CABA' ELSE 'Sin informar' END,
    `codigo_postal` = CASE `id` WHEN 1 THEN '1001' WHEN 2 THEN '2434' WHEN 3 THEN '1878'
        WHEN 4 THEN '1748' WHEN 5 THEN '1437' ELSE '0000' END,
    `id_provincia` = CASE `id` WHEN 1 THEN 2 WHEN 2 THEN 6 WHEN 5 THEN 2 ELSE 1 END;
ALTER TABLE `proveedores` MODIFY `localidad` VARCHAR(60) NOT NULL,
    MODIFY `codigo_postal` VARCHAR(8) NOT NULL, MODIFY `id_provincia` INTEGER NOT NULL;
CREATE INDEX `proveedores_id_provincia_idx` ON `proveedores`(`id_provincia`);

-- 4. Empleados
ALTER TABLE `empleados` ADD COLUMN `activo` BOOLEAN NOT NULL DEFAULT true,
    ADD COLUMN `fecha_nacimiento` DATE NULL;
UPDATE `empleados` SET `fecha_nacimiento` = CASE `id`
    WHEN 1 THEN '1980-04-12' WHEN 2 THEN '1985-06-24' WHEN 3 THEN '1984-09-15' WHEN 4 THEN '1990-02-03'
    ELSE '1990-01-01' END;
ALTER TABLE `empleados` MODIFY `fecha_nacimiento` DATE NOT NULL;

-- 5. Productos: IVA, vencimiento y estado
ALTER TABLE `productos` ADD COLUMN `activo` BOOLEAN NOT NULL DEFAULT true,
    ADD COLUMN `alicuota_iva` DECIMAL(4, 2) NOT NULL DEFAULT 21.00,
    ADD COLUMN `fecha_vencimiento` DATE NULL;
UPDATE `productos` SET `alicuota_iva` = 10.50 WHERE `id` IN (5, 8);
UPDATE `productos` SET `fecha_vencimiento` = CASE `id`
    WHEN 1 THEN '2027-06-30' WHEN 2 THEN '2027-10-31' WHEN 3 THEN '2027-03-31'
    WHEN 5 THEN '2026-12-20' WHEN 6 THEN '2027-01-31' WHEN 7 THEN '2027-11-30'
    WHEN 8 THEN '2028-02-29' WHEN 9 THEN '2027-05-31' WHEN 10 THEN '2026-12-10'
    ELSE NULL END;
ALTER TABLE `productos` ADD CONSTRAINT `chk_productos_iva` CHECK (`alicuota_iva` IN (0, 10.5, 21, 27));

-- 6. Compañías de envío: estado y cobertura (muchos a muchos)
ALTER TABLE `companias_envio` ADD COLUMN `activo` BOOLEAN NOT NULL DEFAULT true;
CREATE TABLE `companias_envio_provincias` (
    `id_compania` INTEGER NOT NULL,
    `id_provincia` INTEGER NOT NULL,

    INDEX `companias_envio_provincias_id_provincia_idx`(`id_provincia`),
    PRIMARY KEY (`id_compania`, `id_provincia`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- Expreso Cargas Argentinas llega a todo el país; las otras dos solo a CABA y alrededores
INSERT INTO `companias_envio_provincias` (`id_compania`, `id_provincia`)
    SELECT c.`id`, p.`id` FROM `companias_envio` c JOIN `provincias` p
    WHERE (c.`id` = 1)
       OR (c.`id` = 2 AND p.`id` IN (1, 2))
       OR (c.`id` = 3 AND p.`id` IN (1, 2, 6, 21));

-- 7. Pedidos: neto, IVA y total (los existentes se recalculan con la alícuota de cada producto)
ALTER TABLE `pedidos` ADD COLUMN `iva` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    ADD COLUMN `subtotal_neto` DECIMAL(10, 2) NOT NULL DEFAULT 0.00;
ALTER TABLE `pedidos_detalle` ADD COLUMN `alicuota_iva` DECIMAL(4, 2) NOT NULL DEFAULT 21.00,
    ADD COLUMN `iva` DECIMAL(10, 2) NOT NULL DEFAULT 0.00;
UPDATE `pedidos_detalle` d JOIN `productos` p ON p.`id` = d.`id_producto`
    SET d.`alicuota_iva` = p.`alicuota_iva`, d.`iva` = ROUND(d.`subtotal` * p.`alicuota_iva` / 100, 2);
UPDATE `pedidos` pe SET
    `subtotal_neto` = (SELECT COALESCE(SUM(`subtotal`), 0) FROM `pedidos_detalle` WHERE `id_pedido` = pe.`id`),
    `iva` = (SELECT COALESCE(SUM(`iva`), 0) FROM `pedidos_detalle` WHERE `id_pedido` = pe.`id`);
UPDATE `pedidos` SET `total` = `subtotal_neto` + `iva`;

-- 8. Usuarios: la persona detrás de la cuenta
ALTER TABLE `usuarios` ADD COLUMN `id_empleado` INTEGER NULL;
CREATE UNIQUE INDEX `usuarios_id_empleado_key` ON `usuarios`(`id_empleado`);
UPDATE `usuarios` SET `id_empleado` = 1 WHERE `email` = 'admin@distribuidora.com';
UPDATE `usuarios` SET `id_empleado` = 3 WHERE `email` = 'empleado@distribuidora.com';

-- 9. Claves foráneas
ALTER TABLE `proveedores` ADD CONSTRAINT `fk_proveedores_provincia` FOREIGN KEY (`id_provincia`) REFERENCES `provincias`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `clientes` ADD CONSTRAINT `fk_clientes_provincia` FOREIGN KEY (`id_provincia`) REFERENCES `provincias`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `usuarios` ADD CONSTRAINT `fk_usuarios_empleado` FOREIGN KEY (`id_empleado`) REFERENCES `empleados`(`id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `companias_envio_provincias` ADD CONSTRAINT `fk_cobertura_compania` FOREIGN KEY (`id_compania`) REFERENCES `companias_envio`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `companias_envio_provincias` ADD CONSTRAINT `fk_cobertura_provincia` FOREIGN KEY (`id_provincia`) REFERENCES `provincias`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
