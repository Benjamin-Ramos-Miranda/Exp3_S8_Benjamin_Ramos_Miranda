
-- =============================================================
-- MiniMarket "Doña Marta" - Semana 8
-- Script completo: Caso 1 (DDL) + Caso 2 (ALTER) + Caso 3 (DML)
-- + Caso 4 (Informes)
-- Usuario esperado: PRY2204_S8 (conexión PRY2204_SEMANA8)
-- Base de datos: Oracle (SQL Developer)
-- =============================================================

-- =============================================================
-- CASO 1: CREACIÓN DE TABLAS (DDL)
-- =============================================================

-- TABLAS BASE (independientes)
CREATE TABLE REGION (
    id_region       NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre          VARCHAR2(100) NOT NULL,
    CONSTRAINT region_pk PRIMARY KEY (id_region)
);

CREATE TABLE MARCA (
    id_marca        NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre          VARCHAR2(100) NOT NULL,
    CONSTRAINT marca_pk PRIMARY KEY (id_marca)
);

CREATE TABLE PROVEEDOR (
    id_proveedor    NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre          VARCHAR2(100) NOT NULL,
    correo          VARCHAR2(100) NOT NULL,
    telefono        VARCHAR2(50),
    id_region       NUMBER,
    CONSTRAINT proveedor_pk PRIMARY KEY (id_proveedor),
    CONSTRAINT proveedor_fk_region FOREIGN KEY (id_region) REFERENCES REGION(id_region)
);

-- AFP: id_afp inicia en 210 y aumenta en 6
CREATE TABLE AFP (
    id_afp          NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 210 INCREMENT BY 6),
    nombre          VARCHAR2(100) NOT NULL,
    CONSTRAINT afp_pk PRIMARY KEY (id_afp)
);

-- SALUD: se pobla con SECUENCIA (Caso 3)
CREATE TABLE SALUD (
    id_salud        NUMBER NOT NULL,
    nombre          VARCHAR2(100) NOT NULL,
    CONSTRAINT salud_pk PRIMARY KEY (id_salud)
);

CREATE TABLE MEDIO_PAGO (
    id_pago         NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre          VARCHAR2(50) NOT NULL,
    CONSTRAINT medio_pago_pk PRIMARY KEY (id_pago)
);

-- TABLAS DEPENDIENTES
CREATE TABLE EMPLEADO (
    id_empleado     NUMBER NOT NULL,
    nombre          VARCHAR2(100) NOT NULL,
    apellido_p      VARCHAR2(100) NOT NULL,
    apellido_m      VARCHAR2(100),
    sueldo_base     NUMBER(10,2) NOT NULL,
    bono_jefatura   NUMBER(10,2),
    activo          CHAR(1) CHECK (activo IN ('S','N')),
    id_afp          NUMBER,
    id_salud        NUMBER,
    CONSTRAINT empleado_pk PRIMARY KEY (id_empleado),
    CONSTRAINT empleado_fk_afp FOREIGN KEY (id_afp) REFERENCES AFP(id_afp),
    CONSTRAINT empleado_fk_salud FOREIGN KEY (id_salud) REFERENCES SALUD(id_salud)
);

CREATE TABLE VENDEDOR (
    id_vendedor     NUMBER GENERATED ALWAYS AS IDENTITY,
    id_empleado     NUMBER NOT NULL,
    comision        NUMBER(5,2),
    CONSTRAINT vendedor_pk PRIMARY KEY (id_vendedor),
    CONSTRAINT vendedor_fk_empleado FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE PRODUCTO (
    id_producto     NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre          VARCHAR2(100) NOT NULL,
    formato         VARCHAR2(50),
    categoria       VARCHAR2(50),
    stock           NUMBER NOT NULL,
    precio          NUMBER(10,2) NOT NULL,
    id_marca        NUMBER,
    id_proveedor    NUMBER,
    CONSTRAINT producto_pk PRIMARY KEY (id_producto),
    CONSTRAINT producto_fk_marca FOREIGN KEY (id_marca) REFERENCES MARCA(id_marca),
    CONSTRAINT producto_fk_proveedor FOREIGN KEY (id_proveedor) REFERENCES PROVEEDOR(id_proveedor)
);

-- VENTA: id_venta inicia 5050, incrementa 3
CREATE TABLE VENTA (
    id_venta        NUMBER GENERATED ALWAYS AS IDENTITY (START WITH 5050 INCREMENT BY 3),
    fecha           DATE DEFAULT SYSDATE,
    id_vendedor     NUMBER,
    id_pago         NUMBER,
    CONSTRAINT venta_pk PRIMARY KEY (id_venta),
    CONSTRAINT venta_fk_vendedor FOREIGN KEY (id_vendedor) REFERENCES VENDEDOR(id_vendedor),
    CONSTRAINT venta_fk_pago FOREIGN KEY (id_pago) REFERENCES MEDIO_PAGO(id_pago)
);

CREATE TABLE DETALLE_VENTA (
    id_detalle      NUMBER GENERATED ALWAYS AS IDENTITY,
    id_venta        NUMBER NOT NULL,
    id_producto     NUMBER NOT NULL,
    cantidad        NUMBER NOT NULL,
    subtotal        NUMBER(10,2),
    CONSTRAINT detalle_pk PRIMARY KEY (id_detalle),
    CONSTRAINT detalle_fk_venta FOREIGN KEY (id_venta) REFERENCES VENTA(id_venta),
    CONSTRAINT detalle_fk_producto FOREIGN KEY (id_producto) REFERENCES PRODUCTO(id_producto)
);

-- =============================================================
-- CASO 2: RESTRICCIONES ADICIONALES (ALTER TABLE)
-- =============================================================

-- 1) Sueldo base mínimo $400.000
ALTER TABLE EMPLEADO
ADD CONSTRAINT ck_empleado_sueldo CHECK (sueldo_base >= 400000);

-- 2) Comisión de vendedor entre 0 y 0.25
ALTER TABLE VENDEDOR
ADD CONSTRAINT ck_vendedor_comision CHECK (comision >= 0 AND comision <= 0.25);

-- 3) Stock mínimo de productos (al menos 3 unidades)
ALTER TABLE PRODUCTO
ADD CONSTRAINT ck_producto_stock CHECK (stock >= 3);

-- 4) Correo único de proveedores
ALTER TABLE PROVEEDOR
ADD CONSTRAINT unq_proveedor_correo UNIQUE (correo);

-- 5) Nombre de marca único
ALTER TABLE MARCA
ADD CONSTRAINT unq_marca_nombre UNIQUE (nombre);

-- 6) Cantidad positiva en detalle de venta (>0)
ALTER TABLE DETALLE_VENTA
ADD CONSTRAINT ck_detalle_cantidad CHECK (cantidad > 0);

-- =============================================================
-- CASO 3: SECUENCIAS + POBLAMIENTO (DML)
-- =============================================================

-- SECUENCIAS requeridas
BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_SALUD';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
CREATE SEQUENCE SEQ_SALUD
  START WITH 2050
  INCREMENT BY 10
  NOCACHE
  NOCYCLE;

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_EMPLEADO';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
CREATE SEQUENCE SEQ_EMPLEADO
  START WITH 750
  INCREMENT BY 3
  NOCACHE
  NOCYCLE;

-- Poblado de tablas maestras
INSERT INTO REGION (nombre) VALUES ('Región de Valparaíso');
INSERT INTO REGION (nombre) VALUES ('Región Metropolitana');
INSERT INTO REGION (nombre) VALUES ('Región del Biobío');

INSERT INTO MARCA (nombre) VALUES ('Colun');
INSERT INTO MARCA (nombre) VALUES ('Coca-Cola');
INSERT INTO MARCA (nombre) VALUES ('Watt''s');

INSERT INTO AFP (nombre) VALUES ('AFP Habitat');
INSERT INTO AFP (nombre) VALUES ('AFP Provida');

INSERT INTO SALUD (id_salud, nombre) VALUES (SEQ_SALUD.NEXTVAL, 'Fonasa');
INSERT INTO SALUD (id_salud, nombre) VALUES (SEQ_SALUD.NEXTVAL, 'Isapre Colmena');

INSERT INTO MEDIO_PAGO (nombre) VALUES ('Efectivo');
INSERT INTO MEDIO_PAGO (nombre) VALUES ('Tarjeta Débito');
INSERT INTO MEDIO_PAGO (nombre) VALUES ('Tarjeta Crédito');
COMMIT;

-- PROVEEDOR (FK -> REGION)
INSERT INTO PROVEEDOR (nombre, correo, telefono, id_region)
VALUES ('Distribuidora Sur', 'contacto@distsur.cl', '+56 9 1111 1111',
        (SELECT id_region FROM REGION WHERE nombre='Región de Valparaíso'));

INSERT INTO PROVEEDOR (nombre, correo, telefono, id_region)
VALUES ('Bebidas Chile', 'ventas@bebidaschile.cl', '+56 2 2222 2222',
        (SELECT id_region FROM REGION WHERE nombre='Región Metropolitana'));
COMMIT;

-- EMPLEADO (usa SEQ_EMPLEADO) + FKs AFP/SALUD
INSERT INTO EMPLEADO (
  id_empleado, nombre, apellido_p, apellido_m, sueldo_base, bono_jefatura, activo, id_afp, id_salud
) VALUES (
  SEQ_EMPLEADO.NEXTVAL, 'Marta', 'Pérez', 'Gómez', 650000, 50000, 'S',
  (SELECT id_afp FROM AFP WHERE nombre='AFP Habitat'),
  (SELECT id_salud FROM SALUD WHERE nombre='Fonasa')
);

INSERT INTO EMPLEADO (
  id_empleado, nombre, apellido_p, apellido_m, sueldo_base, bono_jefatura, activo, id_afp, id_salud
) VALUES (
  SEQ_EMPLEADO.NEXTVAL, 'Juan', 'Soto', 'López', 520000, NULL, 'S',
  (SELECT id_afp FROM AFP WHERE nombre='AFP Provida'),
  (SELECT id_salud FROM SALUD WHERE nombre='Isapre Colmena')
);

INSERT INTO EMPLEADO (
  id_empleado, nombre, apellido_p, apellido_m, sueldo_base, bono_jefatura, activo, id_afp, id_salud
) VALUES (
  SEQ_EMPLEADO.NEXTVAL, 'Carla', 'Muñoz', 'Rivas', 780000, 80000, 'N',
  (SELECT id_afp FROM AFP WHERE nombre='AFP Habitat'),
  (SELECT id_salud FROM SALUD WHERE nombre='Fonasa')
);
COMMIT;

-- VENDEDOR (FK -> EMPLEADO)
INSERT INTO VENDEDOR (id_empleado, comision)
VALUES ((SELECT id_empleado FROM EMPLEADO WHERE nombre='Marta' AND apellido_p='Pérez'), 0.10);

INSERT INTO VENDEDOR (id_empleado, comision)
VALUES ((SELECT id_empleado FROM EMPLEADO WHERE nombre='Juan' AND apellido_p='Soto'), 0.08);
COMMIT;

-- PRODUCTO (FK -> MARCA, PROVEEDOR)
INSERT INTO PRODUCTO (nombre, formato, categoria, stock, precio, id_marca, id_proveedor)
VALUES ('Leche Entera 1L', '1L', 'Lácteos', 50, 1190,
        (SELECT id_marca FROM MARCA WHERE nombre='Colun'),
        (SELECT id_proveedor FROM PROVEEDOR WHERE nombre='Distribuidora Sur'));

INSERT INTO PRODUCTO (nombre, formato, categoria, stock, precio, id_marca, id_proveedor)
VALUES ('Bebida Cola 1.5L', '1.5L', 'Bebidas', 35, 1890,
        (SELECT id_marca FROM MARCA WHERE nombre='Coca-Cola'),
        (SELECT id_proveedor FROM PROVEEDOR WHERE nombre='Bebidas Chile'));

INSERT INTO PRODUCTO (nombre, formato, categoria, stock, precio, id_marca, id_proveedor)
VALUES ('Néctar Durazno 1L', '1L', 'Jugos', 20, 1290,
        (SELECT id_marca FROM MARCA WHERE nombre='Watt''s'),
        (SELECT id_proveedor FROM PROVEEDOR WHERE nombre='Distribuidora Sur'));
COMMIT;

-- VENTA (identity: START 5050, INC 3)
INSERT INTO VENTA (fecha, id_vendedor, id_pago)
VALUES (SYSDATE,
        (SELECT id_vendedor FROM VENDEDOR V
           JOIN EMPLEADO E ON E.id_empleado = V.id_empleado
         WHERE E.nombre='Marta' AND E.apellido_p='Pérez'),
        (SELECT id_pago FROM MEDIO_PAGO WHERE nombre='Efectivo'));

INSERT INTO VENTA (fecha, id_vendedor, id_pago)
VALUES (SYSDATE - 1,
        (SELECT id_vendedor FROM VENDEDOR V
           JOIN EMPLEADO E ON E.id_empleado = V.id_empleado
         WHERE E.nombre='Juan' AND E.apellido_p='Soto'),
        (SELECT id_pago FROM MEDIO_PAGO WHERE nombre='Tarjeta Débito'));
COMMIT;

-- DETALLE_VENTA (FK -> VENTA, PRODUCTO)
INSERT INTO DETALLE_VENTA (id_venta, id_producto, cantidad, subtotal)
VALUES (
  (SELECT MAX(id_venta) FROM VENTA),
  (SELECT id_producto FROM PRODUCTO WHERE nombre='Leche Entera 1L'),
  3,
  3 * (SELECT precio FROM PRODUCTO WHERE nombre='Leche Entera 1L')
);

INSERT INTO DETALLE_VENTA (id_venta, id_producto, cantidad, subtotal)
VALUES (
  (SELECT MAX(id_venta) FROM VENTA),
  (SELECT id_producto FROM PRODUCTO WHERE nombre='Bebida Cola 1.5L'),
  2,
  2 * (SELECT precio FROM PRODUCTO WHERE nombre='Bebida Cola 1.5L')
);

INSERT INTO DETALLE_VENTA (id_venta, id_producto, cantidad, subtotal)
VALUES (
  (SELECT MIN(id_venta) FROM VENTA),
  (SELECT id_producto FROM PRODUCTO WHERE nombre='Néctar Durazno 1L'),
  4,
  4 * (SELECT precio FROM PRODUCTO WHERE nombre='Néctar Durazno 1L')
);
COMMIT;

-- =============================================================
-- CASO 4: INFORMES (SELECT)
-- =============================================================

-- INFORME 1: Empleados activos con bono, sueldo simulado
SELECT
  e.id_empleado                                   AS "IDENTIFICADOR",
  (e.nombre || ' ' || e.apellido_p || ' ' ||
   NVL(e.apellido_m, ''))                         AS "NOMBRE COMPLETO",
  e.sueldo_base                                   AS "SALARIO",
  e.bono_jefatura                                 AS "BONIFICACION",
  (e.sueldo_base + e.bono_jefatura)               AS "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.activo = 'S'
  AND e.bono_jefatura IS NOT NULL
ORDER BY
  "SALARIO SIMULADO" DESC,
  e.apellido_p DESC;

-- INFORME 2: Sueldos entre 550.000 y 800.000 con aumento 8%
SELECT
  (e.nombre || ' ' || e.apellido_p || ' ' ||
   NVL(e.apellido_m, ''))           AS "EMPLEADO",
  e.sueldo_base                     AS "SUELDO",
  0.08                              AS "POSIBLE AUMENTO",
  (e.sueldo_base * 1.08)            AS "SALARIO SIMULADO"
FROM EMPLEADO e
WHERE e.sueldo_base BETWEEN 550000 AND 800000
ORDER BY
  e.sueldo_base ASC;

-- =============================================================
-- FIN DE SCRIPT
-- =============================================================
