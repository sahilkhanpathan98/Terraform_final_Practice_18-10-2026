# Project 2 – MySQL + Persistent Volume

## Goal
MySQL container run karna, named volume se data persist karna, aur container recreate karne ke baad data verify karna.

## Architecture

```text
MySQL Client
    |
    v
MySQL Container :3306
    |
    v
Named Volume: mysql-data
    |
    v
Persistent database files
```

## Run

Create a `.env` file locally (do not commit it):

```env
MYSQL_ROOT_PASSWORD=change-this-lab-password
MYSQL_DATABASE=booksdb
MYSQL_USER=bookuser
MYSQL_PASSWORD=change-this-user-password
```

```bash
docker volume create mysql-data
docker run -d --name mysql-db \
  --env-file .env \
  -v mysql-data:/var/lib/mysql \
  -p 127.0.0.1:3306:3306 \
  mysql:8.4
```

Wait for readiness:

```bash
docker logs -f mysql-db
```

Login:

```bash
docker exec -it mysql-db mysql -u root -p
```

Inside MySQL:

```sql
USE booksdb;
CREATE TABLE books (id INT PRIMARY KEY AUTO_INCREMENT, title VARCHAR(150));
INSERT INTO books (title) VALUES ('Docker Fundamentals');
SELECT * FROM books;
```

Persistence test:

```bash
docker rm -f mysql-db
docker run -d --name mysql-db \
  --env-file .env \
  -v mysql-data:/var/lib/mysql \
  -p 127.0.0.1:3306:3306 \
  mysql:8.4
```

Then login and run `SELECT * FROM books;`.

## Important
- This project binds host port to localhost only. For remote access, prefer private network/VPN and firewall rules instead of public DB exposure.
- Keep `.env` out of Git.
- Back up volume before destructive cleanup.
