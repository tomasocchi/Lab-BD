#!/bin/sh
# Abre una sesion SQL contra el tenant "prueba" dentro del contenedor.
# Ejecutarlo en DOS terminales distintas (una sera S1 y la otra S2).
sudo podman exec -it oceanbase-ce obclient -h127.0.0.1 -P2881 -uroot@prueba -A tp1_reservas
