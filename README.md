# Infraestrutura de Persistência com Docker

## Introdução
Esta atividade teve como objetivo compreender e implementar mecanismos de persistência de dados utilizando Docker em ambientes containerizados. Durante o desenvolvimento foram aplicados conceitos relacionados a containers efêmeros, persistência de dados, Docker Volumes, Bind Mounts, backup e restauração de volumes, compartilhamento de dados entre containers e automação operacional.
Containers Docker normalmente comportamento stateless, ou seja, os dados armazenados dentro do container podem ser perdidos quando ele é removido. Para solucionar esse problema, o Docker utiliza mecanismos de persistência como Docker Volumes e Bind Mounts.
Além da implementação prática, toda a atividade foi organizada em um repositório GitHub , simulando práticas utilizadas em ambientes DevOps, Cloud Computing e Infraestrutura Moderna.

# Objetivos da Atividade
Os principais objetivos desta atividade foram:

- compreender a diferença entre containers stateless e stateful;
- criar e administrar volumes Docker;
- validar persistência de dados após remoção de containers;
- utilizar Bind Mounts em ambientes de desenvolvimento;
- automatizar processos operacionais utilizando scripts Bash;
- estruturar documentação técnica em repositórios GitHub

# Ambiente Utilizado

## Sistema Operacional 

- Ubuntu Linux

## Ferramentas Utilizadas 

- Docker Engine
- Docker Compose Plugin
- Git
- GitHub
- Visual Studio Code

## Verificações Iniciais 

Os seguintes comandos foram executados para validar o ambiente:

docker --version
docker-compose --version
git --version
docker run hello-world

# Cenário 1 - Persistência de Dados com MySQL e Named Volume

## Objetivo

Validar a persistência de dados após remoção de containers utilizando Docker Volumes

## Criação do Volume Docker
Foi criado um volume nomeado chamado mysql-prod-data para armazenar os dados do banco MySQL

docker volume create mysql-prod-data
docker volume ls

## Criação do Container MySQL
Foi criado um container MySQL utilizando o volume persistente criado anteriormente

docker run -d \
--name mysql-container \
-e MYSQL_ROOT_PASSWORD=123456 \
-e MYSQL_DATABASE=empresa \
-v mysql-prod-data:/var/lib/mysql \
-p 3306:3306 \
mysql:8

dokcer ps

- Criação do Banco e da Tabela

CREATE DATABASE empresa;

USE empresa;

CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100),
    email VARCHAR(100)
);

- Inserção de Dados

INSERT INTO usuarios (nome,email)
VALUES
('Henrick','henrick@email.com'),
('Maria','maria@email.com'),
('Joao','joao@email.com');

- Validação dos Dados

SELECT * FROM usuarios;

# Validação da Persistência

O container foi removido e recriado utilizando o mesmo volume Docker

docker rm -f mysql-container

docker run -d \
--name mysql-container2 \
-e MYSQL_ROOT_PASSWORD=123456 \
-v mysql-prod-data:/var/lib/mysql \
-p 3306:3306 \
mysql:8 

USE empresa;
SELECT * FROM usuarios;

Os prints deste cenário estão dispíveis em:
 screenshots/cenario1/

 # Cenário 2 - Backup e Restauração de Volume
 
 ## Objetivo
 Compreender estratégias de backup e recuperação de dados

 - Backup do Volume Docker

 docker run --rm \
 -v mysql-prod-data:/volume \
 -v $(pwd)/backups:/backup \
 ubuntu \
 tar czf /backup/mysql-backup.tar.gz -C /volume

 - Backup com Mysqldump

docker exec mysql-container2 mysqldump -u root -p123456 empresa > backups/empresa.sql

- Simulação de Perda do Volume

docker rm -f mysql-container2
docker volume rm mysql-prod-data

- Restauração dos Dados

docker volume create mysql-prod-data

docker run -d \
--name mysql-restored \
-e MYSQL_ROOT_PASSWORD=123456 \
-v mysql-prod-data:/var/lib/mysql \
-p 3306:3306 \
mysql:8

- Restauração do Banco

docker exec -it mysql-restored mysql -u root -p123456

CREATE DATABASE empresa;

docker exec -i mysql-restored mysql -u root -p123456 empresa < backups/empresa.sql

- Validação da Restauração

docker exec -it mysql-restored mysql -u root -p123456

USE empresa;
SELECT * FROM usuarios;

Os prints deste cenário estão dispíveis em:
 screenshots/cenario2/

 # Cenário 3 - Bind Mount e Desenvolvimento

 ## Objetivo

 Compreender o funcionamento de Bind Mounts em ambientes de desenvolvimento 

 - Criação de DIretório Local

 mkdir app

 - Criação de Arquivo no Host
 
 echo "Arquivo criado no host" > app.test.txt

 - Criação do Container com Bind Mount

 docker run -it --name ubuntu-bind -v $(pwd)/app:/dados ubuntu bash

 - Validação do Compartilhamento

 cd /dados
 ls
 cat test.txt

 echo "Arquivo criado no container" > container.txt

 - Validação no Host

 cat app/container.txt

 Os prints deste cenário estão dispíveis em:
 screenshots/cenario3/

 # Cenário 4 - Compartilhamento Entre Containers

 ## Objetivo

 Compreender compartilhamento de armazenamento entre múltiplos containers

 - Criação do Volume Compartilhado 

 docker volume create shared-volume

- Criação dos Containers 

docker run -d --name produtor -v shared-volume:/dados ubuntu sleep infinity

docker run -d --name consumidor -v shared-volume:/dados ubuntu sleep infinity 

- Compartilhamento de Dados

docker exec -it produtor bash

echo "Dados compartilhados" > /dados/info.txt

docker exec -it consumidor bash

cat /dados/info.txt

Os prints deste cenário estão dispíveis em:
 screenshots/cenario4/

 # Cenário 5 - Automação de Backup 

 ## Objetivo

 Automatizar backups utilizando scripts Bash

 - Criação do Arquivo
 
 scripts/backup.sh

 #!/bin/bash
 DATA=$(date +%Y%m%d_%H%M%S)
 docker exec mysql-restored mysqldump -u root -p123456 empresa > backups/backup_$DATA.sql
 tar -czf backups/backup_$DATA.tar.gz backups/bakcup_$DATA.sql
 echo "Backup realizado com sucesso!"

 - Permissão de Execução

 chmod +x scripts/backup.sh

 ./scripts/backup.sh

 ls backups

 Os prints deste cenário estão dispíveis em:
 screenshots/cenario5/

 # Problemas Encontrados

 Durante o desenvolvimento da atividade alguns problemas me ocasionaram

 Os principais foram:

 - erro no comando docker compose version, acabei utilizando (docker-compose --version);

 - dificuldade na criação automática no banco empresa;

 - falhas durante restauração do volume;

 - problemas relacionados à inicialização do MySQL;

 - dificuldades iniciais na utilização do GitHub e Vs Code;

 Todos os problemas foram solucionados utilizando troubleshotting operacional e validações manuais 

 # Conclusão 

 A atividade permitiu compreender de forma prática o funcionamento da persistência de dados em ambientes Docker

 Foi possível aplicar conceitos importantes relacionados a:

 - Docker Volumes;
 - Persistência de dados;
 - Containers stateful;
 - Backup e restauração;
 - Bind Mounts;
 - Compartilhamento entre containers;
 - Automação com Bash;
 - Organização de documentação técnica;
 - Utilização do GitHub em projetos de infraestrutura;

 Os cenários desenvolvidos simulam práticas utilizadas em ambientes DevOps e Infraestrutura Moderna, contribuindo significativamente para o aprendizado sobre gerenciamento de dados persistentes em containers Docker
