# Module 5 – MySQL Dockerfile and Database

**Topics:** 61–70

## Is module ka goal

Is module ke end tak aapko concepts samajh aane chahiye aur lab commands khud run karke verify kar paane chahiye.

## Topic checklist

- [ ] 61 Official MySQL Docker image
- [ ] 62 MySQL Dockerfile creation
- [ ] 63 MySQL environment variables
- [ ] 64 init.sql and SQL initialization
- [ ] 65 /docker-entrypoint-initdb.d/
- [ ] 66 Database, tables and records creation
- [ ] 67 MySQL container login and SQL commands
- [ ] 68 MySQL port 3306 mapping
- [ ] 69 MySQL database persistence using volumes
- [ ] 70 MySQL initialization troubleshooting

## Concepts – simple explanation

### Official MySQL image

Official image provides MySQL server with documented environment variables and initialization behavior. Choose a supported version tag.

### MySQL Dockerfile

Usually prefer official MySQL image instead of rebuilding database server yourself; customize only when there is a clear requirement.

### Environment variables

`MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD` initialize credentials/database on first initialization. Do not commit real secrets.

### init.sql

SQL script can create tables/seed data. Test SQL independently before container startup.

### /docker-entrypoint-initdb.d/

Official MySQL entrypoint runs supported initialization scripts on first initialization of an empty data directory. Existing initialized volume generally skips first-time init scripts.

### Database/tables/records

Database groups tables; table has columns/rows; SQL commands include CREATE DATABASE, CREATE TABLE, INSERT, SELECT.

### Login

`docker exec -it mysql-db mysql -u root -p` opens MySQL client inside the container if client is available.

### Port 3306

MySQL default internal port is 3306. Publish only when required; prefer private Docker network or private VPC access.

### Persistence

Mount named volume at MySQL data directory so data survives container replacement. Container removal alone should not delete named volume.

### Troubleshooting

Check `docker logs`, env values, initialization script syntax, file permissions, volume state and MySQL readiness. Changing init env vars does not reinitialize an already-populated volume.

## Module flow

```text
MySQL Container
      |
      v
/var/lib/mysql  <---- Named Volume
      |
      v
Data survives container replacement
```

## Practice / self-check

1. Har command ko pehle test environment mein run karein.
2. Command ke baad `docker ps -a`, `docker images`, `docker inspect` ya relevant verify command chalayein.
3. Error aaye toh pehle exact error aur logs padhein; bina samjhe cleanup/delete command na chalayein.
4. Apne notes mein command, expected output aur actual output likhein.

## Revision

- Concept ka purpose ek sentence mein bolkar samjhayen.
- Us concept ka ek practical command/configuration likhein.
- Batayein ki ye pichhle module ke concept se kaise connected hai.
