#!/bin/bash
DATA=$(date +%Y%m%d_%H%M%S)
docker exec mysql-restored mysqldump -u root -p123456 empresa > backups/backup_$DATA.sql
tar -czf backups/backup_$DATA.tar.gz backups/backup_$DATA.sql
echo "Backup realizado com sucesso!"
