# 04_prueba4_conflicto_escritura.sql
# Objetivo: ver que hace el motor cuando dos transacciones modifican la misma fila.

# [1] S1
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 250000

# [2] S2 (autocommit)
UPDATE Reserva SET precioTotal=300000 WHERE idReserva=1;

# [3] S1: intenta modificar la misma fila
UPDATE Reserva SET precioTotal=111111 WHERE idReserva=1;
# esperado: ERROR 6235 (25000): can't serialize access for this transaction
ROLLBACK;

# [4] S2 (restaurar)
UPDATE Reserva SET precioTotal=250000 WHERE idReserva=1;

# Verificacion final
SELECT idReserva, precioTotal FROM Reserva WHERE idReserva IN (1,2);
