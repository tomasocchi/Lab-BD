# Implementación de OceanBase

Este documento permite reproducir desde cero la implementación de OceanBase en un contenedor Podman, junto con el modelo de datos tp1_reservas en modo de compatibilidad MySQL.

## Consideraciones

Los siguientes pasos para la instalación fueron desarrollados en base a los recursos disponibles en nuestro servidor.

- La imagen de OceanBase utilizada está destinada únicamente a pruebas.
- La imagen admite la configuración de un clúster de una sola instancia.
- Modo de compatibilidad: MySQL. Se eligió porque el grupo ya desarrolló el modelo en MySQL en trabajos anteriores.
- Los pasos para corregir errores fueron concluidos por nuestro medio. En caso de presentarse un error distinto, consultar la [documentación de OceanBase](https://www.oceanbase.com/docs).

## Requisitos previos

Para poder instalar el gestor sin problemas, se deben garantizar los siguientes requisitos mínimos:

- La máquina host debe contener al menos 2 núcleos. 
- Debe poseer un mínimo de 6GB de RAM 
- Debe tener espacio suficiente en almacenamiento secundario para almacenar 20GB 


## Versiones utilizadas
- Versión de Linux: Debian 13
- Versión de Podman: 5.4.2
- Versión de OceanBase: 4.4.2.0 



## Método de implementación

Los pasos de implementación que se describen a continuación corresponden con el método Docker. En nuestro caso utilizamos la herramienta Podman todos los pasos poseen la misma operación.

## Creación del contenedor

Todos los comandos se ejecutan con sudo porque los contenedores se ejecutan como root.

1_ Se descarga la imagen de una versión de OceanBase. La documentación recomienda utilizar una versión específica. En nuestro caso, utilizamos la versión 4.4.2.0: 

```bash
sudo podman pull docker.io/oceanbase/oceanbase-ce:4.4.2.0-100000032026021017
```

2_ Levantar el contenedor con la imagen descargada. Se utiliza la opción de utilización de recursos mínima (mini), se define una ip fija, se asigna el puerto 2881 y se define EXIT_WHILE_ERROR=false: 

```bash
sudo podman run -d --name oceanbase-ce \
  --network obnet --ip 10.89.0.10 \
  -p 2881:2881 \
  -e MODE=mini \
  -e EXIT_WHILE_ERROR=false \
  docker.io/oceanbase/oceanbase-ce:4.4.2.0-100000032026021017
```

3_ Verificar que el contenedor se levantó sin problemas:

```bash
sudo podman ps -a
```

La salida del comando debe contener el estado `UP`.

4_ Verificar que no hayan errores en los logs del contenedor: 

```bash
sudo podman logs -f oceanbase-ce
```

La salida debe contener el mensaje:

```text
boot success!
```

5_ Comprobar si el motor inició: 

```bash
sudo podman exec oceanbase-ce obd cluster list
```

La salida debe mostrar que obcluster está en estado: running

## Conexión a OceanBase

- Para poder realizar la conexión, se debe crea un tenant. Por defecto, cuando se instala OceanBase se crea el tenant sys.
- El tenant general predeterminado no-sys es prueba, por lo que 'root@prueba’ se utiliza como nombre de usuario. 


1_ Conectarse con la cuenta root del tenant sys: 

```bash
sudo podman exec -it oceanbase-ce obclient -h127.0.0.1 -P2881 -uroot@sys
```

2_ Una vez ingresado como sys, crear el grupo de recursos y se asocia con la configuración de la unidad: 

```sql
CREATE RESOURCE UNIT unit_prueba MAX_CPU=2, MIN_CPU=2, MEMORY_SIZE='2G', LOG_DISK_SIZE='2G';
```

```sql
CREATE RESOURCE POOL pool_prueba UNIT='unit_prueba', UNIT_NUM=1, ZONE_LIST=('zone1');
```

3_ Crear un tenant compatible con MySQL, se asocia con el grupo de recursos y se establece la lista de permisos: 

```sql
CREATE TENANT prueba CHARSET='utf8mb4', PRIMARY_ZONE='zone1', RESOURCE_POOL_LIST('pool_prueba') SET ob_tcp_invited_nodes='%';
```

4_ Verificar que se haya creado el tenant prueba: 

```sql
SELECT TENANT_NAME, COMPATIBILITY_MODE, STATUS FROM oceanbase.DBA_OB_TENANTS;
```

La salida debe aparecer el nombre ‘prueba’ y estado: NORMAL 

## Creación de la base de datos

La creación de la base de datos está establecida en base a la sintaxis de MySQL, debido a que toda la instalación previa fue realizada para mantener la consistencia con este motor.

1_ Conectarse como tenant `prueba`

```bash
sudo podman exec -it oceanbase-ce obclient -h127.0.0.1 -P2881 -uroot@prueba
```

2_ Crea la base de datos

```sql
CREATE DATABASE tp1_reservas DEFAULT CHARACTER SET utf8mb4;
```

3_ verificar la creación: 


```sql
SHOW DATABASES;
```

En la salida debe aparecer el nombre de la base de datos que hayan definido. En nuestro caso, debe aparecer:

```text
tp1_reservas
```

## Creación de tablas

La creación de las tablas se encuentra definida en base a la sintaxis de MySQL. En el siguiente enlace de GitHub se encuentra el script completo `script_creacional.sql`, utilizado para la creación:

[ script_creacional.sql ](script_creacional.sql)

1_ Conectarse como tenant `prueba`

```bash
sudo podman exec -it oceanbase-ce obclient -h127.0.0.1 -P2881 -uroot@prueba
```

2_ Ejemplo de creación de la tabla Reserva: 

```sql
CREATE TABLE Reserva (
    idReserva           INT PRIMARY KEY AUTO_INCREMENT,
    fechaInicio         DATE NOT NULL,
    fechaFin            DATE NOT NULL,
    cantPersonas        INT,
    precioTotal         INT,
    idUsuarioCliente    INT,
    idMensajeria        INT,
    FOREIGN KEY (idUsuarioCliente) REFERENCES Usuario_cliente(idUsuario)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (idMensajeria) REFERENCES Mensajeria(idMensajeria)
        ON DELETE SET NULL ON UPDATE CASCADE
) DEFAULT CHARSET=utf8mb4;
```

La salida debe mostrar:

```text
Query OK.
```

## Poblamiento de la base de datos

El poblamiento de la base de datos se encuentra definido en base a la sintaxis de MySQL. En el siguiente enlace de GitHub se encuentra el script completo `script_poblamiento.sql`, utilizado para la creación:

[ script_poblamiento.sql ](script_poblamiento.sql)

1_ Conectarse como tenant `prueba`

```bash
sudo podman exec -it oceanbase-ce obclient -h127.0.0.1 -P2881 -uroot@prueba
```

2_ Inserción en la tabla Reserva: 

```sql
INSERT INTO Reserva
  (idReserva, fechaInicio, fechaFin, cantPersonas, precioTotal, idUsuarioCliente, idMensajeria)
VALUES
  (1, '2027-01-10', '2027-01-15', 2, 250000, 1, NULL),
  (2, '2027-02-01', '2027-02-03', 2,  70000, 2, NULL);
```

## Soluciones a problemas

En caso de que en algunos de los pasos ocurran los siguientes errores, se muestran los pasos para poder solucionarlos. Si ocurre algún error que no está definido en esta sección, verificar en la documentación la manera de poder solucionarlo.

### 1. Error OBD-2003: `/ not enough disk space (Avail: 13G, Need: 14G)`

No hay suficiente espacio en el disco.

Eliminar el contenedor creado, volver a levantarlo con la configuración EXIT_WHILE_ERROR=false 

```bash
sudo podman run -p 2881:2881 \
  --name oceanbase-ce \
  -e MODE=mini \
  -e EXIT_WHILE_ERROR=false \
  docker.io/oceanbase/oceanbase-ce:4.4.2.0-100000032026021017
```

Si el error perdura, cambiar el archivo de configuración config.yaml reduciendo los valores de datafile_size y log_disk_size

```bash
sudo podman exec -it oceanbase-ce obd cluster edit-config obcluster
```

Verificar si el contenedor y el gestor iniciaron correctamente:

```bash
sudo podman ps -a
```

```bash
sudo podman exec -it oceanbase-ce obd cluster start obcluster
```

### 2. Error 2002 (HY000): `Can't connect to OceanBase server on '127.0.0.1' (115)`

Problemas para conectarse a la red.


Revisar los logs y la IP del contenedor:

```bash
sudo podman logs --tail 30 oceanbase-ce

sudo podman inspect oceanbase-ce \
  --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'
```

Si los valores no coinciden, se debe fijar una IP para el contenedor, de forma que el gestor se pueda conectar a la red.

Para ello, volver a crear el contenedor definiendo una IP fija:

```bash
sudo podman run -d --name oceanbase-ce \
  --network obnet --ip 10.89.0.10 \
  -p 2881:2881 \
  -e MODE=mini \
  -e EXIT_WHILE_ERROR=false \
  docker.io/oceanbase/oceanbase-ce:4.4.2.0-100000032026021017
```
