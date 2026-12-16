# Comandos usados – TP Docker

## Red

```powershell
docker network create app        # crear la red "app"
docker network ls                # listar todas las redes
docker network inspect app       # ver toda la info de la red (subred, contenedores conectados…)
```

Ver solo los contenedores conectados y sus IPs:

```powershell
docker network inspect app --format "{{range .Containers}}{{.Name}} -> {{.IPv4Address}}{{println}}{{end}}"
```

Comprobar desde `web` que el nombre `db` se resuelve (que la red funciona):

```powershell
docker exec web getent hosts db
```

## Volúmenes

```powershell
docker volume create db_data     # volumen para MySQL
docker volume create wp_data     # volumen para WordPress
docker volume ls                 # listar volúmenes
docker volume rm db_data         # borrar un volumen (¡se pierden los datos!)
```

## Imágenes

```powershell
docker pull wordpress:latest     # descargar una imagen
docker images                    # listar imágenes descargadas
docker images mysql              # ver solo las imágenes de mysql
```

## Dockerfile: construir la imagen

```powershell
docker build -t mon-site .       # construir la imagen "mon-site" con el Dockerfile de la carpeta actual
```

## Lanzar los contenedores

MySQL con volumen y contraseñas (desde el `.env`):

```powershell
docker run -d --name db --network app --restart unless-stopped -v db_data:/var/lib/mysql --env-file .env mysql:8.4
```

WordPress con mi imagen, volumen, restart policy, límite de memoria y puerto:

```powershell
docker run -d --name web --network app --restart unless-stopped --memory 512m -v wp_data:/var/www/html --env-file .env -p 8080:80 mon-site
```

| Opción | Qué hace |
|---|---|
| `-d` | En segundo plano |
| `--name web` | Nombre del contenedor |
| `--network app` | Lo conecta a la red `app` |
| `--restart unless-stopped` | Se reinicia solo, salvo si lo paro yo |
| `--memory 512m` | Límite de 512 MB de RAM |
| `-v wp_data:/var/www/html` | Monta el volumen |
| `--env-file .env` | Carga las variables (contraseñas) del `.env` |
| `-e CLAVE=valor` | Pasa una variable suelta (alternativa a `--env-file`) |
| `-p 8080:80` | Puerto 8080 de mi PC → puerto 80 del contenedor |

## Modificar un contenedor que ya está en marcha

```powershell
docker update --restart unless-stopped db                 # añadir restart policy
docker update --memory 512m --memory-swap 512m web        # añadir límite de memoria
```

## Ver el estado de los contenedores

```powershell
docker ps                                  # contenedores en marcha
docker ps -a                               # todos (también parados y fallidos)
docker ps -a --filter status=created       # solo los que nunca arrancaron
docker logs db                             # ver los logs
docker logs -f db                          # seguir los logs en directo (salir con Ctrl + C)
docker exec web env                        # ver las variables de entorno dentro del contenedor
docker stats web --no-stream               # uso de CPU y memoria (y el límite)
```

## Healthcheck

```powershell
docker inspect web --format "{{.State.Health.Status}}"     # starting / healthy / unhealthy
docker inspect web --format "{{json .State.Health}}"       # detalle de las últimas comprobaciones
docker ps --filter health=healthy                          # solo los contenedores healthy
docker ps --filter health=unhealthy                        # solo los unhealthy
```

## Inspeccionar la configuración

```powershell
docker inspect web --format "{{.HostConfig.RestartPolicy.Name}}"   # restart policy
docker inspect web --format "{{.HostConfig.Memory}}"               # límite de memoria en bytes (512 MB = 536870912)
docker inspect admiring_mestorf --format "{{.State.Error}}"        # por qué falló un contenedor
```

## Parar y borrar

```powershell
docker stop web          # parar
docker rm web            # borrar (tiene que estar parado)
docker rm -f web         # parar y borrar a la vez
docker container prune   # borrar TODOS los contenedores parados (¡también los de otros proyectos!)
```

## Problemas: puerto ocupado

```powershell
netstat -ano | findstr :8080     # ver qué proceso usa el puerto 8080 (último número = PID)
Get-Process -Id 21044            # ver qué programa es ese PID
Stop-Process -Id 21044           # pararlo
```


## Recordatorios

- La restart policy y el límite de memoria **no van en el Dockerfile**: van en `docker run`.
- El `.env` **no va en el Dockerfile**: se pasa con `--env-file .env`.
