--=====================================
--DROP TABLES
--=====================================
DROP TABLE REGION CASCADE CONSTRAINTS; 
DROP TABLE COMUNA CASCADE CONSTRAINTS; 
DROP TABLE PROVEEDOR CASCADE CONSTRAINTS; 
DROP TABLE CATEGORIA CASCADE CONSTRAINTS; 
DROP TABLE MARCA CASCADE CONSTRAINTS; 
DROP TABLE PRODUCTO CASCADE CONSTRAINTS; 
DROP TABLE AFP CASCADE CONSTRAINTS; 
DROP TABLE SALUD CASCADE CONSTRAINTS;
DROP TABLE EMPLEADO CASCADE CONSTRAINTS; 
DROP TABLE ADMINISTRATIVO CASCADE CONSTRAINTS; 
DROP TABLE VENDEDOR CASCADE CONSTRAINTS; 
DROP TABLE MEDIO_PAGO CASCADE CONSTRAINTS; 
DROP TABLE VENTA CASCADE CONSTRAINTS; 
DROP TABLE DETALLE_VENTA CASCADE CONSTRAINTS; 

--REGION 
CREATE TABLE REGION (
id_region NUMBER (4), 
nom_region VARCHAR2 (255) NOT NULL,
CONSTRAINT PK_REGION PRIMARY KEY (id_region)
); 

--COMUNA 
CREATE TABLE COMUNA (
id_comuna NUMBER (4), 
nom_comuna VARCHAR (100) NOT NULL, 
cod_region NUMBER (4) NOT NULL,
CONSTRAINT PK_COMUNA PRIMARY KEY (id_comuna),
CONSTRAINT FK_COMUNA_REGION FOREIGN KEY (cod_region) REFERENCES REGION (id_region) 
); 

--PROVEEDOR 
CREATE TABLE PROVEEDOR (
id_proveedor NUMBER (5), 
nombre_proveedor VARCHAR2 (150) NOT NULL,
rut_proveedor VARCHAR2 (10) NOT NULL, 
telefono VARCHAR2 (10) NOT NULL, 
email VARCHAR2 (200) NOT NULL, 
direccion VARCHAR2 (200) NOT NULL,
cod_comuna NUMBER (4) NOT NULL,
CONSTRAINT PK_PROVEEDOR PRIMARY KEY (id_proveedor), 
CONSTRAINT FK_PROVEEDOR_COMUNA FOREIGN KEY (cod_comuna) REFERENCES COMUNA (id_comuna)
); 

ALTER TABLE PROVEEDOR
ADD CONSTRAINT UQ_PROVEEDOR_EMAIL UNIQUE (email);

--CATEGORIA 
CREATE TABLE CATEGORIA (
id_categoria NUMBER (3), 
nombre_categoria VARCHAR2 (255) NOT NULL,
CONSTRAINT PK_CATEGORIA PRIMARY KEY (id_categoria)
);

--MARCA 
CREATE TABLE MARCA (
id_marca NUMBER (3), 
nombre_marca VARCHAR2 (25) NOT NULL,
CONSTRAINT PK_MARCA PRIMARY KEY (id_marca)
);

ALTER TABLE MARCA
ADD CONSTRAINT UQ_MARCA_NOM_MARCA UNIQUE (nombre_marca);

--PRODUCTO
CREATE TABLE PRODUCTO (
id_producto NUMBER (4), 
nombre_producto VARCHAR2 (100) NOT NULL, 
precio_unitario NUMBER NOT NULL, 
origen_nacional CHAR (1) NOT NULL,
stock_minimo NUMBER (3) NOT NULL, 
activo CHAR (1) NOT NULL, 
cod_marca NUMBER (3) NOT NULL, 
cod_categoria NUMBER (3) NOT NULL, 
cod_proveedor NUMBER (5) NOT NULL,
CONSTRAINT PK_PRODUCTO PRIMARY KEY (id_producto),
CONSTRAINT FK_PRODUCTO_MARCA FOREIGN KEY (cod_marca) REFERENCES MARCA (id_marca),
CONSTRAINT FK_PRODUCTO_CATEGORIA FOREIGN KEY (cod_categoria) REFERENCES CATEGORIA (id_categoria),
CONSTRAINT FK_PRODUCTO_PROVEEDOR FOREIGN KEY (cod_proveedor) REFERENCES PROVEEDOR (id_proveedor)
);

ALTER TABLE PRODUCTO 
ADD CONSTRAINT CK_PRODUCTO_STOCK_MIN CHECK (stock_minimo >= 3); 

--AFP 
CREATE TABLE AFP (
id_afp NUMBER GENERATED ALWAYS AS IDENTITY START WITH 210 INCREMENT BY 6, 
nom_afp VARCHAR2 (255) NOT NULL,
CONSTRAINT PK_AFP PRIMARY KEY (id_afp)
); 

--SALUD 
CREATE TABLE SALUD (
id_salud NUMBER (4), 
nom_salud VARCHAR2 (40) NOT NULL,
CONSTRAINT PK_SALUD PRIMARY KEY (id_salud)
); 

--EMPLEADO 
CREATE TABLE EMPLEADO (
id_empleado NUMBER (4), 
rut_empleado VARCHAR2 (10) NOT NULL, 
nombre_empleado VARCHAR2 (25) NOT NULL, 
apellido_paterno VARCHAR2 (25) NOT NULL, 
apellido_materno VARCHAR2 (25) NOT NULL, 
fecha_contratacion DATE NOT NULL, 
sueldo_base NUMBER (10) NOT NULL, 
bono_jefatura NUMBER (10), 
activo CHAR (1) NOT NULL, 
tipo_empleado VARCHAR2 (25) NOT NULL, 
cod_empleado NUMBER (4), 
cod_salud NUMBER (4) NOT NULL, 
cod_afp NUMBER (5) NOT NULL,
CONSTRAINT PK_EMPLEADO PRIMARY KEY (id_empleado),
CONSTRAINT FK_EMPLEADO_SALUD FOREIGN KEY (cod_salud) REFERENCES SALUD (id_salud), 
CONSTRAINT FK_EMPLEADO_AFP FOREIGN KEY (cod_afp) REFERENCES AFP (id_afp)
); 

ALTER TABLE EMPLEADO 
ADD CONSTRAINT CK_EMPLEADO_SUELDO CHECK (sueldo_base >= 400000);

--ADMINISTRATIVO 
CREATE TABLE ADMINISTRATIVO (
id_empleado NUMBER (4),
CONSTRAINT PK_ADMINISTRATIVO PRIMARY KEY (id_empleado),
CONSTRAINT FK_ADMIN_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO (id_empleado)
); 

--VENDEDOR 
CREATE TABLE VENDEDOR (
id_empleado NUMBER (4), 
comision_venta NUMBER (5,2) NOT NULL,
CONSTRAINT PK_VENDEDOR PRIMARY KEY (id_empleado),
CONSTRAINT FK_VENDEDOR_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO (id_empleado)
);

ALTER TABLE VENDEDOR 
ADD CONSTRAINT CK_VENDEDOR_COMISION CHECK (comision_venta >= 0 AND comision_venta <= 0.25); 

--MEDIO_PAGO 
CREATE TABLE MEDIO_PAGO (
id_mpago NUMBER (3), 
nombre_mpago VARCHAR2 (50) NOT NULL,
CONSTRAINT PK_MEDIO_PAGO PRIMARY KEY (id_mpago)
);

--VENTA 
CREATE TABLE VENTA (
id_venta NUMBER GENERATED ALWAYS AS IDENTITY START WITH 5050 INCREMENT BY 3, 
fecha_venta DATE NOT NULL, 
total_venta NUMBER (10) NOT NULL, 
cod_mpago NUMBER (3) NOT NULL, 
cod_empleado NUMBER (4) NOT NULL,
CONSTRAINT PK_VENTA PRIMARY KEY (id_venta),
CONSTRAINT FK_VENTA_MEDIO_PAGO FOREIGN KEY (cod_mpago) REFERENCES MEDIO_PAGO (id_mpago), 
CONSTRAINT FK_VENTA_EMPLEADO FOREIGN KEY (cod_empleado) REFERENCES EMPLEADO (id_empleado)
); 

--DETALLE_VENTA 
CREATE TABLE DETALLE_VENTA (
cod_venta NUMBER (4), 
cod_producto NUMBER (4), 
cantidad NUMBER (6) NOT NULL,
CONSTRAINT PK_DETALLE_VENTA PRIMARY KEY (cod_venta, cod_producto),
CONSTRAINT FK_DET_VENTA_VENTA FOREIGN KEY (cod_venta) REFERENCES VENTA (id_venta),
CONSTRAINT FK_DET_VENTA_PRODUCTO FOREIGN KEY (cod_producto) REFERENCES PRODUCTO (id_producto)
);

ALTER TABLE DETALLE_VENTA
ADD CONSTRAINT CK_DETALLE_VENTA_CANTIDAD CHECK (cantidad >= 1); 

-- ====================================
-- SEQUENCES
-- ====================================
DROP SEQUENCE SEQ_SALUD; 

CREATE SEQUENCE SEQ_SALUD
START  WITH 2050
INCREMENT BY 10
NOCACHE; 

DROP SEQUENCE SEQ_EMPLEADO; 

CREATE SEQUENCE SEQ_EMPLEADO 
START  WITH 750
INCREMENT BY 3
NOCACHE; 

--=====================================
--SALUD 
--=====================================
INSERT INTO SALUD (id_salud, nom_salud) VALUES (2050, 'Fonasa'); 
INSERT INTO SALUD (id_salud, nom_salud) VALUES (2060, 'Isapre Colmena'); 
INSERT INTO SALUD (id_salud, nom_salud) VALUES (2070, 'Isapre Banmédica');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (2080, 'Isapre Cruz Blanca'); 

--=====================================
--AFP 
--=====================================
INSERT INTO AFP (nom_afp) VALUES ('AFP Habitat'); 
INSERT INTO AFP (nom_afp) VALUES ('AFP Cuprum'); 
INSERT INTO AFP (nom_afp) VALUES ('AFP Provida');
INSERT INTO AFP (nom_afp) VALUES ('AFP PlanVital');

--=====================================
--EMPLEADOS 
--=====================================
--Administrativos 
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '22482645-2', 'Marcela', 'González', 'Pérez', SYSDATE, 950000, NULL, 'S', 'Administrativo', 2050, 210); 
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '19567871-8', 'Carlos', 'Ramírez', 'Torres', SYSDATE, 1000000, 100000, 'S', 'Administrativo', 2080, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '20457723-3', 'Claudio', 'López', 'Ramírez', SYSDATE, 920000, NULL, 'S', 'Administrativo', 2070, 222);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '21372037-4', 'Patricia', 'Morales', 'Fernández', SYSDATE, 980000, 80000, 'S', 'Administrativo', 2050, 210);

--Vendedores 
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '21765432-1', 'María', 'López', 'Ramírez', SYSDATE, 600000, NULL, 'S', 'Vendedor', 2060, 216); 
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '20367336-7', 'Armando', 'Gómez', 'Tapia', SYSDATE, 480000, NULL, 'S', 'Vendedor', 2070, 222); 
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '21741288-K', 'Felipe', 'Lagos', 'Contreras', SYSDATE, 700000, NULL, 'S', 'Vendedor', 2050, 222);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '20457238-9', 'Javier', 'Fuentes', 'Cárdenas', SYSDATE, 600000, NULL, 'S', 'Vendedor', 2050, 216);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '21896388-2', 'Carolina', 'Rojas', 'Silca', SYSDATE, 700000, NULL, 'S', 'Vendedor', 2080, 210);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp)
VALUES (SEQ_EMPLEADO.NEXTVAL, '19886742-5', 'Diego', 'Mendoza', 'Torres', SYSDATE, 700000, NULL, 'S', 'Vendedor', 2060, 210);

--=====================================
--MEDIOS DE PAGO
--=====================================
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (1, 'Efectivo'); 
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (2, 'Tarjeta Débito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (3, 'Tarjeta Crédito'); 
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (4, 'Transferencia'); 

--=====================================
--VENTAS
--=====================================
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado)
VALUES (SYSDATE, 78000, 3, 762); 
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado)
VALUES (SYSDATE, 25000, 1, 765); 
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) 
VALUES (SYSDATE, 95000, 4, 768);
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado)
VALUES (SYSDATE, 67000, 2, 771); 
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado)
VALUES (SYSDATE, 45000, 1, 777);

--=====================================
--VENDEDOR
--=====================================
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (762, 0.10); 
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (765, 0.08);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (768, 0.12);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (771, 0.09);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (774, 0.11);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (777, 0.07); 

--*************************************
--TABLAS OPCIONALES QUE DECIDÍ POBLAR GRACIAS A SUS CONSEJOS DADOS EN CLASES
--*************************************

--=====================================
--REGION
--=====================================
INSERT INTO REGION (id_region, nom_region) VALUES (1, 'Región Metropolitana'); 
INSERT INTO REGION (id_region, nom_region) VALUES (2, 'Valparaíso'); 
INSERT INTO REGION (id_region, nom_region) VALUES (3, 'Biobío'); 
INSERT INTO REGION (id_region, nom_region) VALUES (4, 'Araucanía'); 

--=====================================
--COMUNA
--=====================================
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (1, 'Santiago', 1); 
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (2, 'Providencia', 1);
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (3, 'Valparaíso', 2); 
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (4, 'Viña del Mar', 2); 
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (5, 'Concepción', 3);
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (6, 'Talcahuano', 3); 
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (7, 'Temuco', 4); 
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (8, 'Padre Las Casas', 4); 

--=====================================
--MARCAS
--=====================================
INSERT INTO MARCA (id_marca, nombre_marca) VALUES (1, 'Coca Cola'); 
INSERT INTO MARCA (id_marca, nombre_marca) VALUES (2, 'Pepsi'); 
INSERT INTO MARCA (id_marca, nombre_marca) VALUES (3, 'Nestlé'); 
INSERT INTO MARCA (id_marca, nombre_marca) VALUES (4, 'Unilever');

--=====================================
--CATEGORÍAS
--=====================================
INSERT INTO CATEGORIA (id_categoria, nombre_categoria) VALUES (1, 'Bebidas'); 
INSERT INTO CATEGORIA (id_categoria, nombre_categoria) VALUES (2, 'Snacks'); 
INSERT INTO CATEGORIA (id_categoria, nombre_categoria) VALUES (3, 'Lácteaos'); 
INSERT INTO CATEGORIA (id_categoria, nombre_categoria) VALUES (4, 'Higiene'); 

--=====================================
--PROVEEDORES
--=====================================
INSERT INTO PROVEEDOR (id_proveedor, nombre_proveedor, rut_proveedor, telefono, email, direccion, cod_comuna)
VALUES (1001, 'Joaquín Gimenéz Cerda', '21348790-0', 988767732, 'proveedorA@gmail.com', 'Calle Linda 32', 1); 
INSERT INTO PROVEEDOR (id_proveedor, nombre_proveedor, rut_proveedor, telefono, email, direccion, cod_comuna)
VALUES (1002, 'Paulina Albornoz Peréz', '22836637-3', 966371124, 'proveedorB@gmail.com', 'Avenida Siempre Linda 456', 4); 

--=====================================
--PRODUCTOS
--=====================================
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) 
VALUES (5001, 'Coca Cola 500ml', 1200, 'S', 10, 'S', 1, 1, 1001); 
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) 
VALUES (5002, 'Pepsi 500ml', 1100, 'S', 10, 'S', 2, 1, 1002); 
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) 
VALUES (5003, 'Lays Papas 150g', 1500, 'S', 5, 'S', 3, 2, 1002); 
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) 
VALUES (5004, 'Lecha Entera 1L', 950, 'S', 8, 'S', 3, 3, 1001); 

--=====================================
--INFORME 1
--=====================================
SELECT
id_empleado AS IDENTIFICADOR,
nombre_empleado || ' ' || apellido_paterno || ' ' || apellido_materno AS "NOMBRE COMPLETO", 
sueldo_base AS SALARIO, 
bono_jefatura AS BONIFICACION, 
(sueldo_base + bono_jefatura) AS "SALARIO SIMULADO"
FROM EMPLEADO 
WHERE activo = 'S'
AND bono_jefatura IS NOT NULL
ORDER BY "SALARIO SIMULADO" DESC, apellido_paterno DESC; 

--=====================================
--INFORME 2
--=====================================
SELECT 
nombre_empleado || ' ' || apellido_paterno || ' ' || apellido_materno AS EMPLEADO, 
sueldo_base AS SUELDO, 
0.08 AS "POSIBLE AUMENTO", 
sueldo_base * 1.08 AS "SALARIO SIMULADO"
FROM EMPLEADO 
WHERE sueldo_base BETWEEN 550000 AND 800000
ORDER BY sueldo_base ASC; 

--****************************************
--INFORME EXTRAS 
--****************************************

SELECT 
id_producto AS IDENTIFICADOR, 
nombre_producto AS PRODUCTO, 
precio_unitario AS PRECIO, 
nombre_proveedor AS PROVEEDOR, 
nom_comuna AS COMUNA, 
nom_region AS REGION
FROM PRODUCTO 
JOIN PROVEEDOR ON cod_proveedor = id_proveedor 
JOIN COMUNA ON cod_comuna = id_comuna 
JOIN REGION ON cod_region = id_region 
ORDER BY nom_region ASC, nombre_proveedor ASC, nombre_producto ASC; 

