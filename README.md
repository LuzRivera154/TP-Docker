# TP Docker – Niveau 3 : Docker Compose

Niveau 1 : voir la branche `master` · Niveau 2 : voir la branche `nivel-2`.

## Objectifs

- Décrire toute la stack dans un `docker-compose.yml`
- Lancer et arrêter : `docker compose up` / `down`
- Ajouter phpMyAdmin sur le port 8081
- MySQL sans publication de port sur l'hôte

## docker-compose.yml

```yaml
services:
  db:
    image: mysql:8.4
    restart: unless-stopped
    env_file: .env
    volumes:
      - db_data:/var/lib/mysql
  wordpress:
    build: .
    env_file: .env
    ports:
      - "8080:80"
    volumes:
      - wp_data:/var/www/html
    restart: unless-stopped
    mem_limit: 512m
    depends_on:
      - db
  phpmyadmin:
    image: phpmyadmin:latest
    restart: unless-stopped
    environment:
      PMA_HOST: db
    ports:
      - "8081:80"
    depends_on:
      - db

volumes:
  db_data:
    external: true
  wp_data:
    external: true
```

- `db` : MySQL sans `ports`, accessible uniquement depuis le réseau interne de Compose
- `wordpress` : image construite avec le `Dockerfile` du niveau 2 (health check), port 8080, limite 512 Mo
- `phpmyadmin` : port 8081, connecté à MySQL via `PMA_HOST: db`
- Volumes `external` : réutilisation des volumes existants, donc conservation de WordPress et de l'article

## Lancement de la stack

```powershell
docker compose up -d --build
```

![docker compose up](captures/23-compose-up-build.png)

```powershell
docker compose ps
```

MySQL sans port publié (`3306/tcp` uniquement), phpMyAdmin sur 8081, WordPress sur 8080 en `healthy` :

![docker compose ps](captures/24-compose-ps.png)

## phpMyAdmin

http://localhost:8081 : connexion au serveur `db` avec l'utilisateur `wp`.

![phpMyAdmin](captures/25-phpmyadmin.png)

## WordPress

http://localhost:8080 : article **Test** toujours présent.

![Article WordPress](captures/26-article-compose.png)

## Arrêt et relance

```powershell
docker compose down
docker compose up -d
```

![docker compose down / up](captures/27-compose-down-up.png)

`docker compose down` supprime les conteneurs et le réseau, mais pas les volumes : l'article est toujours présent après la relance.
