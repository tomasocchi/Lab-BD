# 01_prueba1_lectura_no_repetible.sql
# Dos sesiones (S1 y S2) abiertas en terminales distintas. Seguir el orden de los pasos.
# Objetivo: ver si S1, al leer dos veces la misma fila, obtiene valores distintos.

# ===== A) READ COMMITTED =====
# [1] S1
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 250000

# [2] S2 (autocommit)
UPDATE Reserva SET precioTotal=300000 WHERE idReserva=1;

# [3] S1
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 300000 (lectura no repetible)
COMMIT;

# [4] S2 (restaurar)
UPDATE Reserva SET precioTotal=250000 WHERE idReserva=1;

# ===== B) REPEATABLE READ =====
# [5] S1
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 250000

# [6] S2 (autocommit)
UPDATE Reserva SET precioTotal=300000 WHERE idReserva=1;

# [7] S1
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 250000 (lectura repetible)
COMMIT;

# [8] S2 (restaurar)
UPDATE Reserva SET precioTotal=250000 WHERE idReserva=1;
