SELECT SLEEP(10);
CHANGE MASTER TO
    MASTER_HOST='writer-db',
    MASTER_USER='repl_user',
    MASTER_PASSWORD='repl_password',
    MASTER_PORT=3306,
    MASTER_USE_GTID = slave_pos;
START SLAVE;
