# Alke Wallet

Proyecto: Evaluación del Módulo 5 — Bootcamp Full Stack Python Trainee (Talento Digital / Alkemy)

## Descripción

Alke Wallet es el diseño e implementación de una base de datos relacional para un sistema de monedero virtual, desarrollado como proyecto integrador del Módulo 5 (Fundamentos de Bases de Datos Relacionales) del bootcamp de Talento Digital/Alkemy. Modela un sistema donde los usuarios pueden almacenar y gestionar fondos, realizar transacciones entre sí en distintas monedas, y consultar su historial de movimientos.

Todo el modelo se implementó en SQL sobre un motor MariaDB, cubriendo desde la creación de la base de datos hasta la manipulación de datos con transaccionalidad y el modelo entidad-relación normalizado.

## 📦 Repositorio

Ver repositorio en GitHub

## 🛠️ Stack Tecnológico

- MariaDB (motor SQL, compatible con sintaxis MySQL)
- Docker (contenedor dedicado para el motor de base de datos)
- Visual Studio Code + extensión SQLTools (edición y ejecución de consultas)
- draw.io (diagrama entidad-relación)
- Sin dependencias externas — solo SQL estándar y procedimientos almacenados nativos de MariaDB

## 🎯 Alcance del proyecto

Sobre la consigna original, se ajustó el alcance de la siguiente forma:

- ❌ Plataforma sugerida (sqliteonline.com) — descartada por restricciones de permisos en el servidor demo compartido
- ✅ Entorno de ejecución — se implementó con un contenedor Docker propio de MariaDB, en lugar de un servicio online, para tener control total sobre la base de datos
- ✅ Tarea plus (50 transacciones aleatorias) — incorporada como entregable
- ✅ Simulación de error de integridad referencial con reversión

## 🗂️ Estructura del proyecto

```
alke-wallet-db/
├── AlkeWallet.sql          # Script completo con las 5 etapas del proyecto
├── docs/                   # Diagrama entidad-relación (ERD)
└── Alke_Wallet_Documentacion.docx   # Documento con código y capturas de resultados
```

## ✨ Funcionalidades

- **Base de datos relacional** con tres entidades: Usuario, Transacción y Moneda.
- **Tres relaciones 1:N**, todas con la clave foránea del lado de Transacción: dos hacia Usuario (como emisor y como receptor) y una hacia Moneda.
- **Restricciones de integridad**: claves primarias autoincrementales, claves foráneas, `NOT NULL` y `UNIQUE` donde corresponde.
- **Consultas SQL**: nombre de la moneda usada por un usuario específico, historial completo de transacciones, y transacciones de un usuario en particular (como emisor o receptor).
- **Transaccionalidad ACID**: actualización de saldo entre dos usuarios usando `START TRANSACTION`/`COMMIT`, y simulación de un intento de transferencia sin saldo suficiente revertida con `ROLLBACK`.
- **Manipulación de datos (DML)**: modificación de correo electrónico y eliminación de una transacción completa.
- **Carga masiva automatizada**: procedimiento almacenado con un bucle `WHILE` que genera 50 transacciones aleatorias entre los usuarios existentes.
- **Modelo entidad-relación normalizado** hasta Tercera Forma Normal (3FN), documentado y diagramado.

## 🧠 Decisiones técnicas

**Docker en lugar de un servicio SQL online.** La plataforma sugerida en la consigna (sqliteonline.com) resultó tener permisos limitados en su servidor demo compartido (no permitía `CREATE DATABASE`), y su modo de cuenta privada requería plan premium. Se optó por levantar un contenedor Docker dedicado de MariaDB, dando control total como usuario root y replicando un entorno más cercano al de un proyecto real.

**Dos alias de la misma tabla para representar emisor y receptor.** Como `Transacción` referencia dos veces a `Usuario` (una vez como emisor, otra como receptor), las consultas que cruzan ambos roles requieren traer la tabla `usuario` dos veces con alias distintos (`u1`, `u2`), en lugar de intentar resolverlo con una sola unión.

**`WHERE ... OR ...` para consultas por usuario.** Para obtener las transacciones o la moneda asociada a un usuario específico, se filtra por ambas columnas de referencia (`sender_user_id` y `receiver_user_id`) unidas con `OR`, ya que un usuario puede participar en una transacción en cualquiera de los dos roles.

**Procedimiento almacenado sin `DELIMITER`.** El comando `DELIMITER`, habitual en la consola clásica de MySQL, no es reconocido por el driver usado desde VS Code/SQLTools. El procedimiento de las 50 transacciones aleatorias se creó y se invocó en bloques de ejecución separados, sin necesidad de cambiar el delimitador.

**`DECIMAL(10,2)` para todo monto monetario.** Tanto `saldo` como `amount` se definieron como `DECIMAL` en lugar de `INT` o `FLOAT`, para evitar truncamiento de centavos y errores de redondeo propios de los tipos de punto flotante.

## 🏗️ Construcción

Resumen del proceso de armado del proyecto, paso a paso.

1. **Modelo conceptual.** Se definieron las tres entidades (Usuario, Transacción, Moneda) y sus relaciones: tres vínculos 1:N, todos con la clave foránea del lado de Transacción, sin tablas intermedias.

2. **Entorno de trabajo.** Se descartó el servidor demo sugerido por restricciones de permisos, y se levantó un contenedor Docker dedicado de MariaDB, conectado desde VS Code mediante la extensión SQLTools.

3. **Creación de la base de datos.** `CREATE DATABASE AlkeWallet`, selección con `USE`, y verificación con `SHOW DATABASES`.

4. **DDL — definición de tablas.** Se crearon `usuario` y `moneda` (sin dependencias), y por último `transaccion`, con sus tres claves foráneas hacia las tablas anteriores.

5. **Carga de datos de prueba.** Se insertaron usuarios, monedas y transacciones de ejemplo, verificando cada carga con `SELECT`.

6. **Consultas SQL.** Se resolvieron las tres consultas pedidas: todas las transacciones (con doble `JOIN` a usuario), transacciones de un usuario específico, y moneda usada por un usuario específico.

7. **DML y transaccionalidad.** Se implementó la actualización de saldo entre dos usuarios dentro de una transacción (`START TRANSACTION`/`COMMIT`), una simulación de saldo insuficiente revertida con `ROLLBACK`, la modificación de un correo electrónico, y la eliminación de una transacción.

8. **Carga masiva automatizada.** Se diseñó un procedimiento almacenado con un bucle `WHILE` para generar 50 transacciones aleatorias, evitando que un usuario se transfiera dinero a sí mismo.

9. **Modelo entidad-relación.** Se diagramó el modelo en draw.io, con notación de pata de gallo para las cardinalidades 1:N, y se documentó el cumplimiento de la Primera, Segunda y Tercera Forma Normal.

10. **Documentación final.** Se compiló todo el proceso —código y capturas de cada resultado— en un documento Word organizado por etapa.

## ▶️ Cómo ejecutar

```bash
docker run --name alkewallet-db -e MARIADB_ROOT_PASSWORD=<TU_CONTRASEÑA_AQUI> -p 3307:3306 -d mariadb:latest
```

Conectar desde VS Code con la extensión SQLTools (host `localhost`, puerto `3307`, usuario `root`) y ejecutar `AlkeWallet.sql` en orden, desde la creación de la base de datos hasta el modelo entidad-relación.
