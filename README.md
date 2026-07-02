# Тестовое задание Junior DevOps

Развёртывание PHP-приложения Laravel с репликацией БД Master→Slave.

## Архитектура

┌──────────┐   ┌─────────────┐
│  Nginx   │───│   PHP-FPM   │
│   :80    │   │    (app)    │
└──────────┘   └─────┬───────┘
                     │
                ┌────┴────┐
                │         │
┌──────────────────┐ ┌──────────────────┐
│    writer-db     │─│    reader-db     │
│     (Master)     │ │    (Slave)       │
│      :3306       │ │     :3306        │
└──────────────────┘ └──────────────────┘

| Сервис     | Порт хоста | Назначение                    |
|------------|------------|-------------------------------|
| web        | 8080       | Nginx веб-сервер              |
| app        | -          | PHP-FPM 8.1                   |
| writer-db  | 3306       | MariaDB Master (запись)       |
| reader-db  | 3307       | MariaDB Slave (чтение)        |

## Запуск

```bash
# Подготовить среду
git clone https://github.com/froscrain/equip-group-devops.git
cd equip-group-devops
cp .env.example .env
docker compose up -d --build

# Открыть проект в браузере
http://localhost:8080
