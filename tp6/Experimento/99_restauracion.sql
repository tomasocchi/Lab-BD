# 99_restauracion.sql
# Deja la base como estaba antes del experimento (por si una prueba se interrumpe).
# Si alguna sesion quedo con una transaccion abierta, hacer ROLLBACK; en ella antes.

USE tp1_reservas;
UPDATE Reserva SET precioTotal=250000 WHERE idReserva=1;
UPDATE Reserva SET precioTotal=70000  WHERE idReserva=2;
DELETE FROM Reserva WHERE idReserva=201;

SELECT idReserva, precioTotal FROM Reserva WHERE idReserva IN (1,2);
SELECT COUNT(*) FROM Reserva WHERE precioTotal = 100000;   # esperado: 10
