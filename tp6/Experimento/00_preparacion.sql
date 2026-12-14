# 00_preparacion.sql
# Ejecutar en UNA sesion antes de empezar y despues de cada prueba si hace falta.
# Deja la base en el estado inicial del experimento.

USE tp1_reservas;

# Estado inicial esperado: reserva 1 = 250000, reserva 2 = 70000, conteo = 10
UPDATE Reserva SET precioTotal=250000 WHERE idReserva=1;
UPDATE Reserva SET precioTotal=70000  WHERE idReserva=2;
DELETE FROM Reserva WHERE idReserva=201;

# Verificacion del entorno y del nivel de aislamiento por defecto
SELECT version();
SHOW VARIABLES LIKE '%isolation%';

# Verificacion de datos (esperado: 250000 y 70000, y conteo 10)
SELECT idReserva, precioTotal FROM Reserva WHERE idReserva IN (1,2);
SELECT COUNT(*) FROM Reserva WHERE precioTotal = 100000;
