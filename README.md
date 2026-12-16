# TP Docker – WordPress + MySQL en CLI

![Énoncé du TP](captures/00-enonce.png)

## Création du réseau

```powershell
docker network create app
```

![Création du réseau](captures/01-reseau.png)

## Création des volumes

```powershell
docker volume create db_data
docker volume create wp_data
```

![Création des volumes](captures/06-volumes.png)

## Création des conteneurs avec mot de passe

MySQL avec son volume et son mot de passe :

```powershell
docker run -d --name db --network app -v db_data:/var/lib/mysql -e MYSQL_ROOT_PASSWORD=root123 -e MYSQL_DATABASE=wordpress -e MYSQL_USER=wp -e MYSQL_PASSWORD=contrasena123 mysql:8.4
```

WordPress sur le même réseau, avec son propre volume, connecté à MySQL via `db:3306`, port 8080 :

```powershell
docker run -d --name web --network app -v wp_data:/var/www/html -e WORDPRESS_DB_HOST=db:3306 -e WORDPRESS_DB_USER=wp -e WORDPRESS_DB_PASSWORD=contrasena123 -e WORDPRESS_DB_NAME=wordpress -p 8080:80 wordpress
```

![Création des conteneurs](captures/07-lancement-avec-volumes.png)

## Installation de WordPress

Installation depuis http://localhost:8080.

## Création de l'article

Article **Test**, contenu *testeando*.

![Article créé](captures/08-article.png)

## Arrêt et suppression des conteneurs

```powershell
docker stop c5c
docker stop 9a6
docker rm c5c
docker rm 9a6
```

![Arrêt et suppression des conteneurs](captures/09-stop-rm.png)

Vérification des volumes après la suppression :

```powershell
docker volume ls
```

![Volumes après la suppression des conteneurs](captures/12-volume-ls.png)

## Relance des conteneurs

Mêmes commandes, avec les mêmes volumes :

```powershell
docker run -d --name db --network app -v db_data:/var/lib/mysql -e MYSQL_ROOT_PASSWORD=root123 -e MYSQL_DATABASE=wordpress -e MYSQL_USER=wp -e MYSQL_PASSWORD=contrasena123 mysql:8.4

docker run -d --name web --network app -v wp_data:/var/www/html -e WORDPRESS_DB_HOST=db:3306 -e WORDPRESS_DB_USER=wp -e WORDPRESS_DB_PASSWORD=contrasena123 -e WORDPRESS_DB_NAME=wordpress -p 8080:80 wordpress
```

![Relance des conteneurs](captures/10-relance.png)

## Vérification de l'article

L'article **Test** est toujours présent après la suppression et la recréation des conteneurs, car les données sont stockées dans les volumes.

![Article après la relance](captures/11-article-persistant.png)

## Problèmes rencontrés

### `invalid reference format`

Utilisation de `\` pour couper les lignes, ce qui ne fonctionne pas sous PowerShell, et fautes de frappe (`6e` au lieu de `-e`, `mysql.84` au lieu de `mysql:8.4`). Correction : commande écrite sur une seule ligne.


### Port 8080 occupé

Port 8080 déjà utilisé par une application Spring Boot lancée en dehors de Docker.

![Erreur du port 8080](captures/04-erreur-port-8080.png)

Recherche du processus sur le port et arrêt :

```powershell
netstat -ano | findstr :8080
Stop-Process -Id 21044
```

![Processus sur le port 8080](captures/03-port-8080-processus.png)

### Nom `web` déjà utilisé

Conteneur `web` resté créé après la tentative échouée. Suppression, puis relance de WordPress.

```powershell
docker rm web
```

![Conflit de nom](captures/05-conflit-nom-web.png)

## WordPress fonctionnel

![WordPress fonctionnel](captures/13-wordpress-fonctionnel.png)

---

# Niveau 2 – Aller plus loin

![Énoncé du niveau 2](captures/14-enonce-niveau2.png)

## Dockerfile basé sur l'image WordPress

Image construite à partir de `wordpress:latest` (voir le fichier `Dockerfile`) :

```powershell
docker build -t mon-site .
```

![Construction de l'image](captures/19-docker-build.png)

## Health Check

Ajouté dans le `Dockerfile` : vérification de la page WordPress avec `curl`.

```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD curl -fs -o /dev/null http://localhost/ || exit 1
```

- `--interval=30s` : vérification toutes les 30 secondes
- `--timeout=5s` : au-delà de 5 secondes, la vérification compte comme un échec
- `--start-period=30s` : pendant les 30 premières secondes, les échecs ne comptent pas
- `--retries=3` : après 3 échecs consécutifs, le conteneur passe en `unhealthy`

Statut du conteneur :

```powershell
docker inspect web --format "{{.State.Health.Status}}"
```

![Statut healthy du conteneur](captures/20-health-status.png)

## Mots de passe dans un fichier `.env`

Mots de passe et configuration dans un fichier `.env`, chargé avec `--env-file` :

```env
MYSQL_ROOT_PASSWORD=****
MYSQL_DATABASE=****
MYSQL_USER=****
MYSQL_PASSWORD=****

WORDPRESS_DB_HOST=****
WORDPRESS_DB_USER=****
WORDPRESS_DB_PASSWORD=****
WORDPRESS_DB_NAME=****
```

Le `.env` est dans le `.gitignore` (non publié sur GitHub) et dans le `.dockerignore` (non copié dans l'image).

## Restart policy et limite mémoire à 512 Mo

Lancement de WordPress avec la nouvelle image, la restart policy et la limite mémoire :

```powershell
docker run -d --name web --network app --restart unless-stopped --memory 512m -v wp_data:/var/www/html --env-file .env -p 8080:80 mon-site
```

- `--restart unless-stopped` : redémarrage automatique, sauf arrêt manuel
- `--memory 512m` : limite de 512 Mo de RAM

Conteneur `web` en `healthy` :

![Lancement de WordPress niveau 2](captures/15-lancement-web-niveau2.png)

Vérification de la limite mémoire :

```powershell
docker stats web --no-stream
```

![Limite mémoire 512 Mo](captures/16-limite-memoire.png)

## Inspection du réseau

```powershell
docker network inspect app
```

Réseau `app` en mode `bridge`, sous-réseau `172.19.0.0/16` :

![Network inspect – configuration](captures/17-network-inspect-1.png)

Conteneurs `db` (`172.19.0.2`) et `web` (`172.19.0.3`) connectés au réseau `app` :

![Network inspect – conteneurs](captures/18-network-inspect-2.png)

## Principale difficulté

Le point qui m'a pris le plus de temps : le port **8080 déjà utilisé**.

```
Bind for 0.0.0.0:8080 failed: port is already allocated
```

Le conteneur `web` du niveau 1 (image `wordpress`) tournait encore sur le port 8080. Chaque `docker run` de la nouvelle image `mon-site` échouait et laissait un conteneur à l'état `Created`, avec un nom automatique (`admiring_mestorf`, `naughty_germain`…), visible seulement avec `docker ps -a`.

![Port 8080 déjà alloué](captures/21-port-already-allocated.png)

Autre perte de temps : le choix de l'image. L'image `wordpress:php8.6-fpm-alpine` ne contient pas de serveur web (PHP-FPM seul, port 9000) et ne s'ouvre pas dans le navigateur sans Nginx. Passage à `wordpress:latest` (Apache, port 80) et adaptation du Health Check avec `curl`, car `nc` n'existe pas dans cette image.

**Résolution :** en relisant les commandes et les messages d'erreur, et en vérifiant l'état des conteneurs avec `docker ps -a` :

```powershell
docker ps -a
docker stop 81b
docker rm 81b
docker rm -f web
docker run -d --name web --network app --restart unless-stopped --memory 512m -v wp_data:/var/www/html --env-file .env -p 8080:80 mon-site
```

![Nettoyage des conteneurs](captures/22-nettoyage-conteneurs.png)

## Aide-mémoire des commandes

Ajout du fichier [`comandas.md`](comandas.md) : toutes les commandes Docker utilisées pendant ce TP (réseau, volumes, images, lancement des conteneurs, health check, restart policy, limite mémoire, inspection, nettoyage…), regroupées par thème.

Objectif : avoir les commandes Docker à portée de main directement dans ce dépôt, pour pouvoir revenir à ce TP en cas de problème.
