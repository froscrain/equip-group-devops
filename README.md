# Тестовое задание Junior DevOps

Развёртывание PHP-приложения Laravel с репликацией БД Master→Slave.

## Архитектура

| Сервис     | Порт хоста | Назначение                    |
|------------|------------|-------------------------------|
| web        | 8082       | Nginx веб-сервер              |
| app        | -          | PHP-FPM 8.1                   |
| writer-db  | 3308       | MariaDB Master (запись)       |
| reader-db  | 3309       | MariaDB Slave (чтение)        |

## Запуск

```bash
# Подготовить среду
git clone https://github.com/froscrain/equip-group-devops.git
cd equip-group-devops
cp .env.example .env
docker compose up -d --build

# Открыть проект в браузере
http://localhost:8080
