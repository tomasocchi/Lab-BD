# 03_prueba3_lectura_fantasma.sql
# Objetivo: ver si el conteo de filas que cumplen una condicion cambia dentro de una transaccion.
# Se usa el cliente 1 y el anio 2029 para no activar el trigger verificarLimiteReservas
# (maximo 10 reservas por cliente por anio; el cliente 3 ya tiene 10 en 2028).

# ===== A) READ COMMITTED =====
# [1] S1
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT COUNT(*) FROM Reserva WHERE precioTotal = 100000;   # esperado: 10

# [2] S2 (autocommit)
INSERT INTO Reserva (idReserva, fechaInicio, fechaFin, cantPersonas, precioTotal, idUsuarioCliente, idMensajeria)
VALUES (201,'2029-01-10','2029-01-12',2,100000,1,NULL);

# [3] S1
SELECT COUNT(*) FROM Reserva WHERE precioTotal = 100000;   # esperado: 11 (lectura fantasma)
COMMIT;

# [4] S2 (restaurar)
DELETE FROM Reserva WHERE idReserva=201;

# ===== B) REPEATABLE READ =====
# [5] S1
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT COUNT(*) FROM Reserva WHERE precioTotal = 100000;   # esperado: 10

# [6] S2 (autocommit)
INSERT INTO Reserva (idReserva, fechaInicio, fechaFin, cantPersonas, precioTotal, idUsuarioCliente, idMensajeria)
VALUES (201,'2029-01-10','2029-01-12',2,100000,1,NULL);

# [7] S1
SELECT COUNT(*) FROM Reserva WHERE precioTotal = 100000;   # esperado: 10 (sin fantasma)
COMMIT;

# [8] S2 (restaurar)
DELETE FROM Reserva WHERE idReserva=201;
