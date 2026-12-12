USE tp1_reservas;

INSERT INTO Usuario_Alojamiento
  (idUsuario, CUIT, nroDni, tipoDni, nombre, apellido, correoElectronico, direccion, fechaNacimiento)
VALUES
  (1, 20301234567, 30123456, 'DNI', 'Marta', 'Gomez', 'marta@mail.com', 'Belgrano 100', '1980-05-10');

INSERT INTO Usuario_cliente
  (idUsuario, nroDni, tipoDni, nombre, apellido, correoElectronico, direccion, fechaNacimiento)
VALUES
  (1, 35111222, 'DNI', 'Ana',   'Lopez', 'ana@mail.com',   'Sarmiento 20', '1995-03-02'),
  (2, 36222333, 'DNI', 'Luis',  'Perez', 'luis@mail.com',  'Roca 310',     '1992-07-21'),
  (3, 37333444, 'DNI', 'Sofia', 'Diaz',  'sofia@mail.com', 'Moreno 55',    '1998-11-30');

INSERT INTO Alojamiento
  (idAlojamiento, nombre, descripcionA, imagenes, calle, numero, pais, ciudad, cantCamas, idUsuario)
VALUES
  (1, 'Cabana Lago',  'SIN DESCRIPCION', NULL, 'Mitre',   123, 'Argentina', 'Neuquen', 2, 1),
  (2, 'Depto Centro', 'SIN DESCRIPCION', NULL, 'Alberdi',  45, 'Argentina', 'Neuquen', 1, 1);

INSERT INTO Particular
  (idAlojamiento, tipoParticular, aptoMascotas, cantBanios, capacidad, precioPorNoche)
VALUES
  (1, 'Cabana',       TRUE,  1, 4, 50000),
  (2, 'Departamento', FALSE, 1, 2, 35000);

INSERT INTO Reserva
  (idReserva, fechaInicio, fechaFin, cantPersonas, precioTotal, idUsuarioCliente, idMensajeria)
VALUES
  (1, '2027-01-10', '2027-01-15', 2, 250000, 1, NULL),
  (2, '2027-02-01', '2027-02-03', 2,  70000, 2, NULL);

INSERT INTO Reserva_Particular (idReserva, idAlojamiento) VALUES (1, 1), (2, 2);

INSERT INTO Pago (idPago, senaPagada, totalPagado, idReserva) VALUES (1, TRUE, 100000.00, 1);
