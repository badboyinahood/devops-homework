# Lesson DB Module: Universal AWS RDS and Aurora Terraform Module

## Автор

Пак Константин

Курс: DevOps

Гілка: `lesson-db-module`

## 1. Мета завдання

Метою роботи є створення універсального Terraform-модуля для
розгортання реляційних баз даних в AWS.

Модуль підтримує стандартний Amazon RDS та Amazon Aurora,
умовне створення ресурсів, повторне використання конфігурації,
налаштування параметрів бази даних, мережеву ізоляцію,
шифрування та високу доступність.

## 2. Підтримувані рушії

| Рушій | Engine | use_aurora | Порт |
|---|---|---|---|
| PostgreSQL | postgres | false | 5432 |
| MySQL | mysql | false | 3306 |
| Aurora PostgreSQL | aurora-postgresql | true | 5432 |
| Aurora MySQL | aurora-mysql | true | 3306 |

Версія рушія та сімейство Parameter Group визначаються
за допомогою `data.aws_rds_engine_version.selected`.

Якщо `engine_version = null`, використовується версія,
визначена AWS Provider відповідно до вибраного рушія.

## 3. Структура проєкту

```text
lesson-db-module/
├── main.tf
├── backend.tf
├── variables.tf
├── outputs.tf
├── README.md
├── .gitignore
├── .terraform.lock.hcl
├── examples/
│   ├── postgresql.tfvars.example
│   ├── mysql.tfvars.example
│   ├── aurora-postgresql.tfvars.example
│   └── aurora-mysql.tfvars.example
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   ├── eks/
│   ├── jenkins/
│   ├── argo_cd/
│   └── rds/
│       ├── rds.tf
│       ├── aurora.tf
│       ├── shared.tf
│       ├── availability_zones.tf
│       ├── variables.tf
│       └── outputs.tf
└── charts/
    └── django-app/
```

Модулі ECR, EKS, Jenkins, Argo CD та Helm Chart збережені
з попередніх домашніх завдань.

У поточній кореневій конфігурації активуються лише модулі
S3 Backend, VPC та RDS. Це дозволяє тестувати бази даних
без додаткових витрат на Kubernetes та CI/CD.

## 4. Архітектура

### 4.1. Стандартний Amazon RDS

```mermaid
flowchart TD
    APP[Application in VPC] --> SG[Database Security Group]
    SG --> DB[RDS DB Instance]
    DB --> PG[DB Parameter Group]
    DB --> SUB[Private DB Subnet Group]
    DB --> SM[AWS Secrets Manager]
    SUB --> AZ1[Private Subnet AZ 1]
    SUB --> AZ2[Private Subnet AZ 2]
    SUB --> AZ3[Private Subnet AZ 3]
    DB -. Multi-AZ .-> ST[Managed Standby Instance]
```

При `use_aurora = false` створюється один ресурс
`aws_db_instance`.

При `multi_az = true` AWS керує додатковим резервним
інстансом стандартного RDS.

Резервний інстанс використовується для високої доступності,
а не для масштабування операцій читання.

### 4.2. Amazon Aurora

```mermaid
flowchart TD
    APP[Application in VPC] --> SG[Database Security Group]
    SG --> CL[Aurora Cluster]
    CL --> WR[Writer Instance AZ 1]
    CL --> RD[Optional Reader Instance AZ 2]
    CL --> CPG[Cluster Parameter Group]
    CL --> SM[AWS Secrets Manager]
    WR --> PG[DB Parameter Group]
    RD --> PG
    WR --> ST[Distributed Aurora Storage]
    RD --> ST
```

При `use_aurora = true` створюються:

- Aurora Cluster.
- Writer Instance.
- DB Cluster Parameter Group.
- Спільні мережеві ресурси та DB Parameter Group.

При `multi_az = true` додатково створюється Reader Instance.

Writer та Reader розміщуються у різних Availability Zones.
Зони визначаються автоматично на основі переданих підмереж.

Для Aurora Multi-AZ модуль перевіряє наявність щонайменше
двох різних Availability Zones.

Aurora використовує розподілене сховище даних незалежно
від кількості обчислювальних інстансів.

## 5. Умовне створення ресурсів

Стандартний RDS:

```hcl
count = var.use_aurora ? 0 : 1
```

Aurora Cluster та Writer:

```hcl
count = var.use_aurora ? 1 : 0
```

Aurora Reader:

```hcl
count = var.use_aurora && var.multi_az ? 1 : 0
```

Lifecycle preconditions перевіряють відповідність
вибраного рушія режиму розгортання.

Стандартний RDS підтримує `postgres` та `mysql`.

Aurora підтримує `aurora-postgresql` та `aurora-mysql`.

## 6. Спільні ресурси

Файл `modules/rds/shared.tf` містить ресурси,
які повторно використовуються різними типами баз даних:

- DB Subnet Group.
- Database Security Group.
- Security Group Ingress Rules.
- DB Parameter Group.
- Data Source для визначення версії рушія.
- Умовну DB Cluster Parameter Group для Aurora.

Порт бази даних визначається автоматично.

Security Group підтримує доступ за CIDR та за ID
інших Security Groups.

## 7. Налаштування Parameter Group

| Параметр | Значення | PostgreSQL | MySQL |
|---|---|---|---|
| max_connections | 100 | pending-reboot | immediate |
| log_statement | ddl | immediate | Не застосовується |
| work_mem | 4096 KB | immediate | Не застосовується |

Параметри `log_statement` та `work_mem` додаються
лише для PostgreSQL та Aurora PostgreSQL.

Для MySQL та Aurora MySQL використовується
параметр `max_connections`.

Сумісність параметрів та способів їх застосування
перевірена через AWS RDS API для вибраних версій рушіїв.

Parameter Group Family визначається автоматично.

Для Aurora додатково створюється Cluster Parameter Group,
а параметри рівня інстанса налаштовуються через
DB Parameter Group.

## 8. Вхідні змінні модуля RDS

| Змінна | Тип | Default | Опис |
|---|---|---|---|
| identifier | string | app-db | Ідентифікатор бази даних |
| use_aurora | bool | false | Увімкнення Aurora |
| engine | string | postgres | Рушій бази даних |
| engine_version | string | null | Версія рушія |
| instance_class | string | db.t4g.micro | Клас інстанса |
| multi_az | bool | false | Резервний інстанс або Aurora Reader |
| vpc_id | string | Required | ID цільової VPC |
| subnet_ids | list(string) | Required | ID приватних підмереж |
| allowed_cidr_blocks | list(string) | [] | Дозволені CIDR |
| allowed_security_group_ids | list(string) | [] | Дозволені Security Groups |
| database_name | string | appdb | Назва початкової бази |
| master_username | string | dbadmin | Ім'я адміністратора |
| allocated_storage | number | 20 | Розмір сховища RDS у GiB |
| backup_retention_period | number | 7 | Термін зберігання резервних копій у днях |
| deletion_protection | bool | true | Захист від випадкового видалення |
| skip_final_snapshot | bool | false | Пропуск фінального snapshot |
| max_connections | number | 100 | Максимальна кількість з'єднань |
| log_statement | string | ddl | Рівень логування PostgreSQL |
| work_mem | number | 4096 | Робоча пам'ять PostgreSQL у KB |
| tags | map(string) | {} | Додаткові теги ресурсів |

Змінні `vpc_id` та `subnet_ids` є обов'язковими.

Підмережі повинні належати цільовій VPC та охоплювати
щонайменше дві Availability Zones.

Для Aurora необхідно вибрати сумісний клас інстанса,
оскільки стандартний `db.t4g.micro` не підходить
для протестованих конфігурацій Aurora.

## 9. Змінні кореневої конфігурації

| Змінна | Тип | Default |
|---|---|---|
| use_aurora | bool | false |
| engine | string | postgres |
| engine_version | string | null |
| instance_class | string | db.t4g.micro |
| multi_az | bool | false |
| deletion_protection | bool | true |
| skip_final_snapshot | bool | false |
| backup_retention_period | number | 7 |

Ці змінні передаються до універсального модуля RDS
через кореневий файл `main.tf`.

## 10. Outputs модуля RDS

| Output | Опис |
|---|---|
| endpoint | Основна адреса підключення |
| reader_endpoint | Reader Endpoint для Aurora або null |
| port | Порт бази даних |
| database_name | Назва бази даних |
| identifier | Ідентифікатор бази даних |
| engine | Вибраний рушій |
| engine_version | Версія рушія |
| security_group_id | ID Database Security Group |
| subnet_group_name | Назва DB Subnet Group |
| parameter_group_name | Назва DB Parameter Group |
| cluster_parameter_group_name | Назва Aurora Cluster Parameter Group або null |
| master_user_secret_arn | ARN секрету адміністратора |
| use_aurora | Ознака використання Aurora |

Коренева конфігурація експортує відповідні значення
з префіксом `database_`, а також `vpc_id`,
`public_subnet_ids` та `private_subnet_ids`.

Для перегляду результатів:

```bash
terraform output
```

ARN секрету не містить самого пароля бази даних.

## 11. Приклад повторного використання модуля

```hcl
module "rds" {
  source = "./modules/rds"

  identifier     = "example-db"
  use_aurora     = false
  engine         = "postgres"
  engine_version = "18.3"
  instance_class = "db.t4g.micro"
  multi_az       = false

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  allowed_cidr_blocks = ["10.0.0.0/16"]

  database_name   = "appdb"
  master_username = "dbadmin"

  allocated_storage       = 20
  backup_retention_period = 7
  deletion_protection     = true
  skip_final_snapshot     = false

  max_connections = 100
  log_statement   = "ddl"
  work_mem        = 4096

  tags = {
    Environment = "production"
    Component   = "database"
  }
}
```

Приклад використовує production-oriented значення
резервного копіювання та захисту від видалення.

Для реального production-середовища необхідно окремо
визначити розмір інстансів, вимоги до доступності,
моніторингу, резервного копіювання та доступу.

## 12. Приклади конфігурацій

| Файл | Engine | Version | Instance Class | Multi-AZ |
|---|---|---|---|---|
| postgresql.tfvars.example | postgres | 18.3 | db.t4g.micro | false |
| mysql.tfvars.example | mysql | 8.4.13 | db.t4g.micro | true |
| aurora-postgresql.tfvars.example | aurora-postgresql | 17.9 | db.t4g.medium | false |
| aurora-mysql.tfvars.example | aurora-mysql | 8.0.mysql_aurora.3.10.3 | db.t4g.medium | true |

Версії та класи інстансів перевірені в регіоні
`eu-north-1` під час виконання домашнього завдання.

Доступність версій може змінюватися з часом.

Приклади містять тестові налаштування:

```hcl
backup_retention_period = 1
deletion_protection     = false
skip_final_snapshot     = true
```

Ці значення спрощують тестування та видалення ресурсів.
Вони не є рекомендованими production-налаштуваннями.

## 13. Передумови розгортання

- AWS Account.
- Налаштовані AWS credentials або IAM Role.
- Terraform версії від 1.10 до 2.0, не включаючи 2.0.
- AWS Provider версії 6.x відповідно до lock-файлу.
- AWS CLI.
- Git.
- IAM-дозволи для VPC, RDS, S3, DynamoDB та Secrets Manager.

Перевірка інструментів:

```bash
terraform version
aws --version
aws sts get-caller-identity
```

## 14. Ініціалізація S3 Backend

Перейти до директорії проєкту:

```bash
cd lesson-db-module
```

Перед розгортанням в іншому AWS Account необхідно
вказати власну глобально унікальну назву S3 Bucket
у `main.tf` та `backend.tf`.

Назва DynamoDB Table та регіон також повинні
відповідати в обох конфігураціях.

Для першого розгортання Backend тимчасово вимикається:

```bash
mv backend.tf backend.tf.disabled
terraform init
```

Створення ресурсів Backend:

```bash
terraform plan \
  -target=module.s3_backend \
  -out=backend.tfplan

terraform apply backend.tfplan
```

Після створення Backend відновлюється конфігурація:

```bash
mv backend.tf.disabled backend.tf
terraform init -migrate-state
```

Підтвердити перенесення стану, якщо Terraform
запропонує відповідний запит.

Backend використовує:

- S3 для зберігання Terraform State.
- S3 Versioning.
- Server-side encryption.
- S3 Public Access Block.
- DynamoDB для блокування стану.

DynamoDB-based locking є застарілим механізмом
Terraform S3 Backend. Він збережений для сумісності
з модулем попередніх домашніх завдань.

Для нових production-проєктів варто розглянути
нативний S3 locking через `use_lockfile`.

## 15. Розгортання PostgreSQL

Перевірка конфігурації:

```bash
terraform fmt -check -recursive
terraform validate
```

Створення плану:

```bash
terraform plan \
  -var-file=examples/postgresql.tfvars.example \
  -out=postgresql.tfplan
```

Після перевірки плану:

```bash
terraform apply postgresql.tfplan
```

Перегляд результатів:

```bash
terraform output
```

Перевірка через AWS CLI:

```bash
aws rds describe-db-instances \
  --region eu-north-1 \
  --query 'DBInstances[].{ID:DBInstanceIdentifier,Engine:Engine,Status:DBInstanceStatus}'
```

## 16. Перемикання між рушіями

Для стандартного MySQL:

```bash
terraform plan \
  -var-file=examples/mysql.tfvars.example
```

Для Aurora PostgreSQL:

```bash
terraform plan \
  -var-file=examples/aurora-postgresql.tfvars.example
```

Для Aurora MySQL:

```bash
terraform plan \
  -var-file=examples/aurora-mysql.tfvars.example
```

Для перемикання між RDS та Aurora необхідно змінити
`use_aurora`, `engine`, `engine_version` та `instance_class`
на сумісні значення.

ВАЖЛИВО: перемикання рушія або типу бази даних може
призводити до видалення та створення ресурсів.

Цей модуль не виконує автоматичну міграцію даних
між PostgreSQL, MySQL та Aurora.

Перед зміною production-бази необхідно створити
резервні копії та підготувати окремий план міграції.

Aurora та Multi-AZ можуть вимагати платного AWS Account
та спричиняти додаткові витрати.

## 17. Безпека та оптимізація витрат

Реалізовані механізми:

- Розміщення баз даних у приватних підмережах.
- Відсутність публічного доступу до DB Instance.
- Шифрування сховища.
- Керування паролем адміністратора через AWS Secrets Manager.
- Обмеження доступу через Security Group.
- Налаштування автоматичних резервних копій.
- Захист від випадкового видалення за замовчуванням.
- Фінальний snapshot за замовчуванням.
- Розміщення Aurora Writer та Reader у різних AZ.
- Тегування ресурсів.
- Відсутність NAT Gateway у тестовій VPC.

У кореневій навчальній конфігурації доступ дозволений
з CIDR `10.0.0.0/16`.

Для production рекомендовано обмежувати доступ
конкретними Security Groups застосунків.

Значення `max_connections` та `work_mem` необхідно
підбирати відповідно до ресурсів інстанса та навантаження.

Фіксоване ім'я фінального snapshot може конфліктувати
з уже наявним snapshot при повторному видаленні бази.
У production необхідно забезпечити унікальність таких імен.

## 18. Результати тестування

Тестування виконувалося в AWS Region `eu-north-1`.

| Конфігурація | Terraform Plan | Terraform Apply |
|---|---|---|
| PostgreSQL 18.3 | Успішно | Успішно |
| MySQL 8.4.13 Multi-AZ | Успішно | Не виконувався |
| Aurora PostgreSQL 17.9 | Успішно | Обмеження AWS Free Plan |
| Aurora MySQL Multi-AZ | Успішно | Не виконувався |

### PostgreSQL

Фактично створено RDS PostgreSQL з такими параметрами:

- Engine version: 18.3.
- Instance class: db.t4g.micro.
- Storage: 20 GiB gp3.
- Storage encryption: enabled.
- Public access: disabled.
- Backup retention: 1 day.
- Database status: available.
- Master password managed by Secrets Manager.

Повторний Terraform Plan після розгортання
не виявив змін інфраструктури.

Через AWS API підтверджено значення:

- max_connections = 100.
- log_statement = ddl.
- work_mem = 4096.

SQL-підключення не тестувалося, оскільки робочий EC2
перебував в іншій VPC. Публічний доступ до бази
для цього тесту не відкривався.

### MySQL

Перевірено план створення п'яти ресурсів.

Підтверджено порт 3306, сімейство mysql8.4,
Multi-AZ та застосування max_connections через immediate.

### Aurora PostgreSQL

Перевірено план створення семи ресурсів.

Під час спроби розгортання AWS повернув
FreeTierRestrictionError через обмеження
поточного типу AWS Account.

Створені допоміжні ресурси були видалені.

### Aurora MySQL

Перевірено план створення восьми ресурсів,
включаючи Cluster, Writer та Reader.

Після додавання автоматичного визначення Availability Zones
підтверджено такі параметри плану:

| Instance | Availability Zone | Promotion Tier |
|---|---|---|
| Writer | eu-north-1a | 0 |
| Reader | eu-north-1b | 1 |

Фактичне розгортання Aurora MySQL не виконувалося.

Terraform Plan підтверджує структуру запланованих ресурсів,
але не замінює повноцінне тестування розгорнутої бази.

## 19. Видалення тестової інфраструктури

Перед видаленням необхідно переконатися,
що важливі дані збережені.

Для тестових конфігурацій захист від видалення вимкнений.

Для production-конфігурацій спочатку необхідно
окремо вимкнути deletion protection через Terraform Apply.

### Видалення бази даних

Використовувати той самий файл змінних,
з яким база була розгорнута.

Наприклад, для PostgreSQL:

```bash
terraform plan \
  -destroy \
  -target=module.rds \
  -var-file=examples/postgresql.tfvars.example \
  -out=rds-destroy.tfplan

terraform apply rds-destroy.tfplan
```

### Видалення VPC

```bash
terraform plan \
  -destroy \
  -target=module.vpc \
  -var-file=examples/postgresql.tfvars.example \
  -out=vpc-destroy.tfplan

terraform apply vpc-destroy.tfplan
```

### Перенесення State до локального Backend

```bash
mv backend.tf backend.tf.disabled
terraform init -migrate-state
terraform state list
```

Переконатися, що локальний `terraform.tfstate` існує
та містить ресурси S3 Backend.

### Очищення S3 Bucket

Перед видаленням versioned S3 Bucket необхідно
видалити всі версії об'єктів та delete markers.

Це незворотна операція. Виконувати її можна лише після
успішного перенесення State до локального Backend.

Перевірити вміст власного бакета:

```bash
aws s3api list-object-versions \
  --bucket YOUR_BUCKET_NAME
```

Видалити всі версії та delete markers через AWS Console
або AWS CLI, після чого повторно перевірити бакет.

### Видалення Backend

```bash
terraform plan \
  -destroy \
  -target=module.s3_backend \
  -out=backend-destroy.tfplan

terraform apply backend-destroy.tfplan

terraform state list
```

Відновити конфігурацію Backend:

```bash
mv backend.tf.disabled backend.tf
```

Не запускати повторний Terraform Init до відновлення
S3 Backend.

Параметр `-target` використовується тут для контрольованого
порядку очищення навчальної інфраструктури.

### Результат очищення

Після завершення тестування підтверджено:

- Відсутність тестових RDS Instances та Aurora Clusters.
- Відсутність тестових DB Snapshots.
- Видалення секрету RDS у Secrets Manager.
- Видалення тестової VPC.
- Видалення всіх дев'яти версій Terraform State із S3.
- Видалення S3 Bucket.
- Видалення DynamoDB Table.
- Порожній список ресурсів Terraform State.

Робочий EC2 та його IAM Role належать до попередньої
інфраструктури і не керуються цим Terraform-проєктом.

## 20. Висновок

У межах домашнього завдання реалізовано універсальний
Terraform-модуль для стандартного Amazon RDS та Aurora.

Модуль підтримує чотири рушії баз даних, умовне створення
ресурсів, повторне використання мережевої конфігурації,
Parameter Groups, Multi-AZ, шифрування та Secrets Manager.

Стандартний PostgreSQL успішно розгорнуто та перевірено
через AWS API. Інші конфігурації перевірено на рівні
Terraform Plan з урахуванням обмежень AWS Free Plan.

Після тестування створену інфраструктуру видалено.
