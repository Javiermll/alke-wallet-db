-- Paso 1: crear el entorno de trabajo para el proyecto Alke Wallet.
-- Antes de crear tablas o insertar datos, necesitamos una base de
-- datos donde vivan todos los objetos del proyecto.

CREATE DATABASE AlkeWallet;   -- crea la base de datos vacía, sin tablas todavía

USE AlkeWallet;               -- le indica al motor que las siguientes sentencias
                               -- se ejecuten dentro de AlkeWallet (evita tener que
                               -- escribir "AlkeWallet." delante de cada tabla)

SHOW DATABASES;               -- lista todas las bases de datos existentes en el
                               -- servidor, para confirmar visualmente que
                               -- AlkeWallet se creó correctamente.


-- ===========================================================
-- Paso 2: DDL — definición de las tablas del proyecto
-- ===========================================================

-- Tabla Usuario
CREATE TABLE usuario (
    user_id INT PRIMARY KEY AUTO_INCREMENT,   -- identificador único de cada usuario, se genera solo
    nombre VARCHAR(50) NOT NULL,              -- nombre del usuario, obligatorio
    correo_electronico VARCHAR(100) UNIQUE NOT NULL,  -- correo de contacto/login, único y obligatorio
    contrasena VARCHAR(255) NOT NULL,         -- contraseña del usuario, obligatoria
    saldo DECIMAL(10, 2) DEFAULT 0.00         -- dinero disponible, arranca en 0 si no se especifica
);


DESCRIBE usuario;  -- muestra la estructura de la tabla usuario, para confirmar que se creó correctamente

-- Tabla Moneda
CREATE TABLE moneda (
    currency_id INT PRIMARY KEY AUTO_INCREMENT,  -- identificador único de cada moneda, se genera solo
    currency_name VARCHAR(50) NOT NULL,               -- nombre de la moneda, obligatorio
    currency_symbol VARCHAR(10) UNIQUE NOT NULL        -- símbolo de la moneda, único y obligatorio
);

DESCRIBE moneda;  -- muestra la estructura de la tabla moneda, para confirmar que se creó correctamente

-- Tabla Transacción
CREATE TABLE transaccion (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,  -- identificador único de cada transaccion
    sender_user_id INT NOT NULL,                          -- referencia al usuario que envía dinero
    receiver_user_id INT NOT NULL,                        -- referencia al usuario que recibe dinero
    amount DECIMAL(10, 2) NOT NULL,                  -- cantidad de dinero transferida, obligatoria
    currency_id INT NOT NULL,                        -- referencia a la moneda utilizada en la transacción
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,  -- fecha y hora de la transacción, se genera automáticamente
    FOREIGN KEY (sender_user_id) REFERENCES usuario(user_id),  -- establece la relación con la tabla usuario
    FOREIGN KEY (receiver_user_id) REFERENCES usuario(user_id), -- establece la relación con la tabla
    FOREIGN KEY (currency_id) REFERENCES moneda(currency_id)  -- establece la relación con la tabla moneda
);

DESCRIBE transaccion;  -- muestra la estructura de la tabla transaccion, para confirmar que se creó correctamente

SHOW TABLES;     -- lista todas las tablas de la base de datos AlkeWallet, para confirmar que usuario se creó correctamente

-- ===========================================================
-- Paso 3: DML — carga de datos de prueba
-- ===========================================================

-- Paso 3.1:Datos de ejemplo para la tabla usuario
INSERT INTO usuario (nombre, correo_electronico, contrasena) VALUES 
('Juan Pérez', 'juan.perez@example.com', 'contrasena123');

INSERT INTO usuario (nombre, correo_electronico, contrasena)
VALUES ('Javier Muñoz', 'javier@example.com', 'clave123');

INSERT INTO usuario (nombre, correo_electronico, contrasena)
VALUES ('Ana Torres', 'ana@example.com', 'clave456');

SELECT * FROM usuario;  -- confirma que los tres usuarios se cargaron correctamente

-- Paso 3.2: Datos de ejemplo para la tabla moneda
INSERT INTO moneda (currency_name, currency_symbol) VALUES
('Dólar estadounidense', 'USD'),
('Euro', 'EUR'),
('Peso chileno', 'CLP');

SELECT * FROM moneda; 

-- Paso 3.3: Datos de ejemplo para la tabla transaccion
INSERT INTO transaccion (sender_user_id, receiver_user_id, amount, currency_id) VALUES
(1, 2, 100.00, 1),  -- Juan envía 100 USD a Javier
(2, 3, 50.00, 2),   -- Javier envía 50 EUR a Ana
(3, 1, 2000.00, 3); -- Ana envía 2000 CLP a Juan

SELECT * FROM transaccion;

-- Paso 3.4: Consulta de ejemplo para verificar las transacciones realizadas
-- SELECT ... columnas ... :Columnas a mostrar en el resultado de la consulta
USE AlkeWallet;  -- Ejecutar dento de base de datos AlkeWallet
SELECT t.transaction_id,  
       u1.nombre AS sender_name, -- AS: renombrar la columna en el resultado de la consulta
       u2.nombre AS receiver_name, -- AS: renombrar la columna en el resultado de la consulta
       t.amount,
       m.currency_symbol,
       t.transaction_date
FROM transaccion t
JOIN usuario u1 ON t.sender_user_id = u1.user_id  -- "Trae la tabla usuario y la renombra como u1, luego hace un JOIN (conectar) con la tabla transaccion usando el campo sender_user_id"
JOIN usuario u2 ON t.receiver_user_id = u2.user_id  -- "Trae la tabla usuario y la renombra como u2, luego hace un JOIN (conectar) con la tabla transaccion usando el campo receiver_user_id"
JOIN moneda m ON t.currency_id = m.currency_id;  -- "Trae la tabla moneda y la renombra como m, luego hace un JOIN (conectar) con la tabla transaccion usando el campo currency_id"


-- Paso 3.5: Consulta para obtener todas las transacciones realizadas por un usuario específico (por ejemplo, el usuario con user_id = 1)
USE AlkeWallet;  -- Ejecutar dento de base de datos AlkeWallet
SELECT t.transaction_id,
       u1.nombre AS sender_name,
       u2.nombre AS receiver_name,
       t.amount,
       m.currency_symbol,
       t.transaction_date
FROM transaccion t
JOIN usuario u1 ON t.sender_user_id = u1.user_id
JOIN usuario u2 ON t.receiver_user_id = u2.user_id
JOIN moneda m ON t.currency_id = m.currency_id
-- Transacciones donde el usuario 1 participo, ya sea como emisor o como receptor.
WHERE t.sender_user_id = 1 OR t.receiver_user_id = 1;  

-- Paso 3.6: Consultar el nombre de la moneda elegida por un usuario específico (por ejemplo, el usuario con user_id = 2) en sus transacciones
USE AlkeWallet;  -- Ejecutar dento de base de datos AlkeWallet
SELECT m.currency_name 
FROM transaccion t  
JOIN moneda m ON t.currency_id = m.currency_id -- Trae la tabla moneda y la renombra como m, luego hace un JOIN (conectar) con la tabla transaccion usando el campo currency_id
-- Transacciones donde el usuario 2 participo, ya sea como emisor o como receptor.
WHERE t.sender_user_id = 2 OR t.receiver_user_id = 2;

-- ===========================================================
-- Paso 4: DML y transaccionalidad
-- ===========================================================

-- Pas 4.1: Update el saldo de un usuario después de una transacción

-- CASO 1: Juan envía 100 USD a Javier, y tiene suficiente saldo para hacerlo.
UPDATE usuario
SET saldo = 200.00
WHERE user_id = 1;  -- Inicializamos el saldo de Juan en 200.00 para este ejemplo

update usuario
SET saldo = 0.00
WHERE user_id = 2;  -- Inicializamos el saldo de Javier en 0.00 para este ejemplo

START TRANSACTION;  -- Inicia una transacción para asegurar que ambas operaciones se realicen correctamente

UPDATE usuario
SET saldo = saldo - 100.00
WHERE user_id = 1;  -- Juan envía 100 USD a Javier

UPDATE usuario
SET saldo = saldo + 100.00
WHERE user_id = 2;  -- Javier recibe 100 USD

COMMIT;  -- Confirma la transacción, haciendo permanentes los cambios en la base de datos.

SELECT user_id, nombre, saldo FROM usuario;  -- Verificar los saldos de ambos usuarios
SELECT saldo FROM usuario WHERE user_id = 1; -- Verficar el saldo del usuario Juan antes de la transacción


-- CASO 2: Juan intenta enviar 300 USD a Javier, pero no tiene suficiente saldo para hacerlo.
START TRANSACTION;  -- Inicia una transaccion

SELECT saldo FROM usuario WHERE user_id = 1; -- Verficar el saldo del usuario Juan antes de la transacción

UPDATE usuario
SET saldo = saldo - 300.00
WHERE user_id = 1;  -- Juan intenta enviar 300 USD a Javier

ROLLBACK;  -- Revierte la transacción, deshaciendo cualquier cambio realizado en la base de datos.

SELECT user_id, nombre, saldo FROM usuario;  -- Verificar que el saldo de Juan


-- 4.2: UPDATED de email de un usuario, con validación de correo electrónico único (Ana)
UPDATE usuario
SET correo_electronico = 'ana.torres.nueva@example.com'
WHERE user_id = 3;  -- Ana actualiza su correo electrónico

SELECT user_id, nombre, correo_electronico FROM usuario WHERE user_id = 3;

-- 4.3: DELETE de una transaccion completa.
DELETE FROM transaccion
WHERE transaction_id = 2;  -- Elimina la transacción con ID 2 (Javier envía 50 EUR a Ana)

SELECT * FROM transaccion;  -- Verificar que la transacción se eliminó correctamente

-- 4.4: Generar aleatoriamente 50 transacciones de prueba entre los usuarios existentes, 
-- con montos aleatorios y monedas aleatorias. Se asegura que el emisor y el receptor sean diferentes
-- para cada transacción.

CREATE PROCEDURE generar_transacciones_aleatorias()  -- Creación de un procedimiento almacenado llamado generar_transacciones_aleatorias
BEGIN
    DECLARE contador INT DEFAULT 0; -- Incializa un contador para controlar el número de transacciones generadas
    DECLARE sender_id INT;         -- Variable para almacenar el ID del usuario emisor
    DECLARE receiver_id INT;       -- Variable para almacenar el ID del usuario receptor

    WHILE contador < 50 DO        -- While: Mientras contador sea menor que 50. 
        SET sender_id = FLOOR(1 + (RAND() * 3));  -- Genera un número aleatorio entre 1 y 3 para el sender_user_id
        SET receiver_id = sender_id + 1;  -- Asegura que el receptor sea diferente del emisor.
        
        IF receiver_id> 3 THEN  
            SET receiver_id = 1;  -- Si el receptor supera el ID máximo, reinicia al primer usuario
        END IF;
    
        INSERT INTO transaccion (sender_user_id, receiver_user_id, amount, currency_id) 
        VALUES (
            sender_id,  -- Usuario emisor
            receiver_id,  -- Usuario receptor
            ROUND(RAND() * 1000, 2), -- Monto aleatorio entre 0 y 1000, redondeado a 2 decimales
            FLOOR(1 + (RAND() * 3))  -- Moneda aleatoria entre 1 y 3
        );

        SET contador = contador + 1;  -- Incrementa el contador en 1 para la siguiente iteración. 
    END WHILE;
END;

CALL generar_transacciones_aleatorias();  -- Llama al procedimiento para generar las transacciones aleatorias

SELECT COUNT(*) FROM transaccion;  -- Verifica que se hayan generado 50 transacciones adicionales


