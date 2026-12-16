# TP Docker – WordPress + MySQL en CLI

Niveau 2 : voir la branche `nivel-2` · Niveau 3 : voir la branche `nivel-3`.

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
