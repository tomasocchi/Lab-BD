# TP6 Laboratorio de Bases de Datos: experimento de niveles de aislamiento en OceanBase CE

Grupo 1 (FAIBnB). Universidad Nacional del Comahue, Facultad de Informatica.
Integrantes: Agostina Iara Addesso Lopez, Giulianna Vicentino, Tomas Occhi, Milagros Ruiz.

## Objetivo

Comprobar si OceanBase CE respeta los niveles de aislamiento que declara su documentacion, usando dos sesiones concurrentes (S1 y S2) sobre la tabla `Reserva` de nuestro dominio.

## Entorno

* OceanBase CE 4.4.2.0 (`docker.io/oceanbase/oceanbase-ce:4.4.2.0-100000032026021017`)
* Podman con `sudo`, modo mini, un unico nodo
* Tenant de usuario `prueba` (modo compatibilidad MySQL), base `tp1_reservas`
* Cliente: `obclient`

Los scripts de creacion y poblamiento de la base estan en este repositorio como `script_creacional.sql` y `script_poblamiento.sql` (agregar aca los archivos si no estan).

## Estructura

| Archivo | Contenido |
|---|---|
| `conectar.sh` | Abre una sesion SQL en el contenedor (usar en dos terminales) |
| `sql/00_preparacion.sql` | Deja el estado inicial y verifica version y nivel por defecto |
| `sql/01_prueba1_lectura_no_repetible.sql` | Prueba 1, con READ COMMITTED y REPEATABLE READ |
| `sql/02_prueba2_lectura_sucia.sql` | Prueba 2 |
| `sql/03_prueba3_lectura_fantasma.sql` | Prueba 3, con ambos niveles |
| `sql/04_prueba4_conflicto_escritura.sql` | Prueba 4 |
| `sql/99_restauracion.sql` | Restaura los datos si una prueba se interrumpe |

## Como ejecutarlo

1. Abrir dos terminales y en cada una ejecutar `./conectar.sh`. Esperar el prompt de `obclient` (no pegar SQL en el prompt `$` del sistema).
2. En una sesion ejecutar `sql/00_preparacion.sql`. Debe dar reserva 1 = 250000, reserva 2 = 70000 y conteo = 10.
3. Para cada prueba, abrir el archivo y copiar cada paso en la sesion indicada (S1 o S2), respetando el orden numerado. Los comentarios con `# esperado:` indican el resultado que debe verse.
4. Al terminar cada prueba el propio archivo restaura los datos. Si algo se interrumpe, ejecutar `sql/99_restauracion.sql`.

Las pruebas no se pueden correr como un unico script porque dependen de la alternancia entre dos sesiones simultaneas.

## Datos de prueba usados

* Reserva 1: `precioTotal` 250000. Reserva 2: `precioTotal` 70000.
* Diez reservas (ids 101 a 110) con `precioTotal` 100000.
* Reserva 201 (cliente 1, anio 2029), insertada y borrada en la prueba 3. Se usa ese cliente y anio para no activar el trigger `verificarLimiteReservas` (maximo 10 reservas por cliente por anio).

## Resultados observados

Version del servidor: `5.7.25-OceanBase_CE-v4.4.2.0`. Nivel por defecto: `READ-COMMITTED`.

| Prueba | Nivel | Resultado observado |
|---|---|---|
| 1. Lectura no repetible | READ COMMITTED | S1 lee 250000 y luego 300000 |
| 1. Lectura no repetible | REPEATABLE READ | S1 lee 250000 las dos veces |
| 2. Lectura sucia | READ COMMITTED | S1 ve 999999, S2 ve 250000; tras ROLLBACK queda 250000 |
| 3. Lectura fantasma | READ COMMITTED | El conteo pasa de 10 a 11 |
| 3. Lectura fantasma | REPEATABLE READ | El conteo se mantiene en 10 |
| 4. Conflicto de escritura | REPEATABLE READ | S1 recibe `ERROR 6235 (25000): can't serialize access for this transaction` |

Las capturas y el analisis completo estan en el informe del trabajo practico.

## Limitaciones

* Un unico nodo y modo mini: no se puede evaluar tolerancia a fallas ni comportamiento distribuido.
* No se probo READ UNCOMMITTED: segun la documentacion consultada, OceanBase acepta la sentencia pero lo ejecuta como READ COMMITTED.
* La documentacion de OceanBase varia segun la version en como describe REPEATABLE READ, por eso se verifico empiricamente en la 4.4.2.0.

## Referencia

Documentacion de niveles de aislamiento de OceanBase: https://en.oceanbase.com/docs/common-oceanbase-database-10000000001889055
