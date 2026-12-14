# 02_prueba2_lectura_sucia.sql
# Objetivo: ver si S2 puede leer un cambio de S1 que todavia no se confirmo.
# Nota: READ UNCOMMITTED no se prueba porque, segun la documentacion consultada,
# OceanBase lo ejecuta como READ COMMITTED.

# [1] S1
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
UPDATE Reserva SET precioTotal=999999 WHERE idReserva=1;   # 1 fila afectada, sin confirmar

# [2] S1
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 999999 (su propio cambio)

# [3] S2
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 250000 (no ve el cambio)

# [4] S1
ROLLBACK;
SELECT precioTotal FROM Reserva WHERE idReserva=1;   # esperado: 250000
