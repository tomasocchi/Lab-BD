Motor: OceanBase Database Community Edition

Versión: 4.2.2.0 (imagen oceanbase-ce:4.4.2.0-100000032026021017)

Sitio oficial: https://github.com/oceanbase/oceanbase

Documentación: https://docs.oceanbase.com/

Licencia verificada: Mulan PSL v2 (Mulan Permissive Software License, versión 2), una licencia de código abierto permisiva. Verificacion: https://github.com/oceanbase/oceanbase/blob/master/LICENSE

Forma de ejecución: contenedor Podman (version 5.4.2) en el servidor de la cátedra, con la imagen oficial docker.io/oceanbase/oceanbase-ce. Por la limitación de recursos del servidor, el motor se despliega en modo mini, con un único nodo, y se accede con el cliente obclient incluido en la imagen, en modo de compatibilidad MySQL.

Operación mínima: conexión al tenant del sistema y consulta de la versión del motor.

sudo podman exec -it oceanbase-ce obclient -h127.0.0.1 -P2881 -uroot@sys
SELECT version();

captura de funcionamiento:
![Motor funcionando](operacion_minima.png)

Caso de uso: se modelará el dominio de reservas de alojamientos desarrollado en los trabajos anteriores (tp1_reservas): clientes, alojamientos, reservas y pagos. Sobre él se probarán operaciones de lectura, actualización y eliminación, entre otras, restricciones de integridad referencial, un trigger y el comportamiento de los niveles de aislamiento ante transacciones concurrentes. 
