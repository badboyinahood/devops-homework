# Домашнє завдання 8-9. Jenkins та Argo CD

**Автор:** Пак Константин

## 1. Мета проєкту

Реалізація автоматизованого CI/CD процесу для Django-застосунку
в Amazon EKS з використанням Terraform, Helm, Jenkins, Kaniko,
Amazon ECR та Argo CD.

Інфраструктура створюється за принципом Infrastructure as Code,
а розгортання застосунку реалізовано за підходом GitOps.

## 2. Використані технології

| Технологія | Призначення |
|---|---|
| Terraform | Створення та управління інфраструктурою |
| Amazon EKS | Kubernetes-кластер |
| Amazon ECR | Зберігання Docker-образів |
| Amazon VPC | Мережева інфраструктура |
| Amazon S3 | Зберігання Terraform State |
| DynamoDB | Блокування Terraform State |
| Helm | Встановлення Jenkins, Argo CD та застосунку |
| Jenkins | Автоматизація CI |
| Kaniko | Збірка Docker-образів у Kubernetes |
| Argo CD | Автоматизація CD |
| GitHub | Зберігання коду та GitOps-конфігурації |
| PostgreSQL | База даних Django |
| Metrics Server | Метрики для HPA |
| EKS Pod Identity | Надання AWS-дозволів Kubernetes Pod |
| EBS CSI Driver | Постійне сховище Jenkins |

## 3. Репозиторії

Основний репозиторій:

https://github.com/badboyinahood/devops-homework/tree/lesson-8-9

GitOps-репозиторій:

https://github.com/badboyinahood/devops-gitops

Основний репозиторій містить Terraform-модулі, Jenkinsfile,
конфігурацію Kubernetes Agent та вихідний код Django.

GitOps-репозиторій містить Helm Chart застосунку.
Jenkins автоматично оновлює тег образу в values.yaml,
а Argo CD відстежує зміни у гілці main.

## 4. Архітектура CI/CD

```mermaid
flowchart TD
    A[Developer] -->|Git Push| B[GitHub Source Repository]
    B -->|Poll SCM| C[Jenkins Pipeline]
    C --> D[Kubernetes Agent]
    D --> E[Checkout Source Code]
    E --> F[Authenticate to AWS ECR]
    F --> G[Kaniko Build]
    G -->|Push Docker Image| H[Amazon ECR]
    G --> I[Update Helm values.yaml]
    I -->|Git Commit and Push| J[GitOps Repository]
    J -->|Automatic Sync| K[Argo CD]
    K --> L[Amazon EKS]
    H -->|Pull Docker Image| L
    L --> M[Django Deployment]
    L --> N[PostgreSQL]
    L --> O[Horizontal Pod Autoscaler]
    P[Terraform and Helm] --> C
    P --> K
    P --> L
```

### Послідовність роботи

1. Розробник надсилає зміни до GitHub.
2. Jenkins перевіряє репозиторій кожні дві хвилини.
3. Jenkins створює тимчасовий Kubernetes Agent.
4. Agent отримує вихідний код застосунку.
5. AWS CLI виконує автентифікацію в Amazon ECR.
6. Kaniko збирає Docker-образ та завантажує його в ECR.
7. Jenkins оновлює тег образу в GitOps-репозиторії.
8. Argo CD виявляє новий коміт.
9. Argo CD автоматично синхронізує Helm Chart.
10. Kubernetes виконує Rolling Update застосунку.

## 5. Структура проєкту

```text
lesson-8-9/
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── Jenkinsfile
├── backend.tf
├── main.tf
├── outputs.tf
├── providers.tf
├── jenkins-agent/
│   └── agent.yaml
├── charts/
│   └── django-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── configmap.yaml
│           ├── deployment.yaml
│           ├── hpa.yaml
│           ├── migration-job.yaml
│           ├── postgres.yaml
│           └── service.yaml
└── modules/
    ├── s3-backend/
    ├── vpc/
    ├── ecr/
    ├── eks/
    │   ├── eks.tf
    │   ├── aws_ebs_csi_driver.tf
    │   ├── jenkins_ecr_access.tf
    │   ├── metrics_server.tf
    │   └── pod_identity.tf
    ├── jenkins/
    │   ├── jenkins.tf
    │   ├── providers.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── values.yaml
    └── argo_cd/
        ├── argo_cd.tf
        ├── providers.tf
        ├── variables.tf
        ├── outputs.tf
        ├── values.yaml
        └── charts/
            ├── Chart.yaml
            ├── values.yaml
            └── templates/
                ├── application.yaml
                └── repository.yaml
```

Вихідний код Django та Dockerfile знаходяться в директорії
lesson-4 основного репозиторію.

## 6. Конфігурація інфраструктури

| Параметр | Значення |
|---|---|
| AWS Region | eu-north-1 |
| VPC CIDR | 10.0.0.0/16 |
| Availability Zones | 3 |
| Public Subnets | 3 |
| Private Subnets | 3 |
| EKS Cluster | lesson-8-9-eks |
| Kubernetes Version | 1.35 |
| EC2 Instance Type | m7i-flex.large |
| Worker Nodes | 2 |
| ECR Repository | lesson-8-9-ecr |
| Jenkins Helm Chart | 5.15.20 |
| Jenkins Version | 2.580.3 |
| Jenkins Storage | 10 GiB, gp3 |
| Argo CD Helm Chart | 10.20.12 |
| Argo CD Version | 3.6.6 |
| Django Replicas | 2-6 |
| HPA Target CPU | 70% |
| PostgreSQL | 16 |

Worker Nodes розміщені у приватних підмережах.
Доступ до Jenkins, Argo CD та Django здійснюється через
kubectl port-forward та SSH-тунелі.

## 7. Попередні вимоги

Необхідні інструменти:

- Terraform
- AWS CLI
- kubectl
- Helm
- Git
- OpenSSL

Необхідно налаштувати AWS IAM permissions для створення
VPC, EKS, ECR, S3, DynamoDB та відповідних IAM-ролей.

Перед розгортанням в іншому AWS-акаунті потрібно змінити
ідентифікатор акаунта, назву S3 bucket, адресу ECR,
GitHub-репозиторії та дозволені IP-адреси EKS API.

Перевірка AWS credentials:

```bash
aws sts get-caller-identity
```

Клонування репозиторію:

```bash
git clone -b lesson-8-9 \
  https://github.com/badboyinahood/devops-homework.git

cd devops-homework/lesson-8-9
```

## 8. Створення Terraform Backend

Для першого запуску необхідно створити S3 bucket
та DynamoDB table з локальним Terraform State.

```bash
mv backend.tf backend.tf.disabled

terraform init

terraform plan \
  -target=module.s3_backend \
  -parallelism=1

terraform apply \
  -target=module.s3_backend \
  -parallelism=1
```

Після створення backend виконується міграція State:

```bash
mv backend.tf.disabled backend.tf

terraform init -migrate-state
```

S3 bucket має шифрування, versioning та блокування
публічного доступу.

DynamoDB використовується для блокування State.
Terraform попереджає про застарілий параметр dynamodb_table,
але поточна конфігурація залишається працездатною.

## 9. Створення VPC, ECR та EKS

```bash
terraform fmt -recursive
terraform validate

terraform plan \
  -target=module.vpc \
  -target=module.ecr \
  -target=module.eks \
  -parallelism=1

terraform apply \
  -target=module.vpc \
  -target=module.ecr \
  -target=module.eks \
  -parallelism=1
```

Налаштування доступу до Kubernetes:

```bash
aws eks update-kubeconfig \
  --region eu-north-1 \
  --name lesson-8-9-eks

kubectl get nodes
kubectl get pods -n kube-system
kubectl top nodes
```

Поетапне розгортання використовується для того,
щоб Kubernetes та Helm providers отримали доступ
до вже створеного EKS-кластера.

## 10. Встановлення Jenkins

Jenkins встановлюється через Terraform Helm provider.

```bash
terraform plan \
  -target=module.jenkins \
  -parallelism=1

terraform apply \
  -target=module.jenkins \
  -parallelism=1
```

Перевірка:

```bash
kubectl get pods,svc,pvc -n jenkins
helm list -n jenkins
```

Отримання початкового пароля адміністратора:

```bash
kubectl -n jenkins get secret jenkins \
  -o jsonpath='{.data.jenkins-admin-password}' \
  | base64 -d

echo
```

Port forwarding:

```bash
kubectl -n jenkins port-forward svc/jenkins 8080:8080
```

Якщо команда виконується на віддаленому EC2,
необхідно створити SSH-тунель з локального комп'ютера:

```bash
ssh -N -L 8080:127.0.0.1:8080 \
  -i /path/to/key.pem ubuntu@EC2_PUBLIC_IP
```

Jenkins доступний за адресою:

http://localhost:8080

## 11. Налаштування GitHub Credentials

Для запису змін до GitOps-репозиторію використовується
GitHub Fine-grained Personal Access Token.

Токен повинен мати доступ лише до GitOps-репозиторію
та дозвіл Contents: Read and write.

У Jenkins:

Manage Jenkins -> Credentials -> System ->
Global credentials -> Add Credentials.

| Поле | Значення |
|---|---|
| Kind | Username with password |
| Scope | Global |
| Username | GitHub username |
| Password | GitHub PAT |
| ID | github-gitops |

Токен зберігається в Jenkins Credentials.
Його не потрібно додавати до Jenkinsfile або Git.

## 12. Налаштування Jenkins Pipeline

Створити новий Jenkins Pipeline з назвою django-ci-cd.

| Поле | Значення |
|---|---|
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | https://github.com/badboyinahood/devops-homework.git |
| Credentials | None для публічного репозиторію |
| Branch Specifier | */lesson-8-9 |
| Script Path | lesson-8-9/Jenkinsfile |
| Lightweight checkout | Enabled |

Зберегти конфігурацію та запустити першу збірку вручну.

Наступні збірки запускаються автоматично через Poll SCM:

```groovy
triggers {
    pollSCM('H/2 * * * *')
}
```

## 13. Kubernetes Agent

Jenkins використовує динамічні Kubernetes Agents.

Конфігурація знаходиться у файлі:

jenkins-agent/agent.yaml

Agent містить такі контейнери:

- jnlp: підключення до Jenkins Controller.
- aws-cli: автентифікація в Amazon ECR.
- kaniko: збірка та завантаження Docker-образу.
- git: оновлення GitOps-репозиторію.

Для доступу до ECR використовується EKS Pod Identity
та Service Account jenkins-agent.

Постійні AWS Access Keys не зберігаються в Jenkins.

## 14. Етапи Jenkins Pipeline

### Checkout

Отримання вихідного коду та формування унікального тегу.

Формат тегу:

BUILD_NUMBER-GIT_COMMIT_SHORT

### ECR Authentication

Отримання тимчасового ECR authentication token
через AWS CLI.

### Build and Push

Kaniko збирає Docker-образ на основі lesson-4/Dockerfile
та завантажує його до Amazon ECR.

Docker daemon та privileged-контейнери не потрібні.

### Update GitOps

Jenkins клонує окремий GitOps-репозиторій,
оновлює image.tag у charts/django-app/values.yaml,
створює коміт та надсилає його до гілки main.

## 15. Підготовка Django Secrets

Перед встановленням Argo CD необхідно створити namespace
та Kubernetes Secret для Django і PostgreSQL.

```bash
kubectl create namespace django

kubectl create secret generic django-app-secret \
  -n django \
  --from-literal=DJANGO_SECRET_KEY="$(openssl rand -hex 32)" \
  --from-literal=POSTGRES_PASSWORD="$(openssl rand -hex 24)"
```

Секрети створюються поза Git та не зберігаються
у відкритому вигляді в Helm values.yaml.

Перед наступним розгортанням слід переконатися,
що GitOps values.yaml містить тег образу,
який існує в поточному ECR-репозиторії.

## 16. Встановлення Argo CD

```bash
terraform plan \
  -target=module.argo_cd \
  -parallelism=1

terraform apply \
  -target=module.argo_cd \
  -parallelism=1
```

Terraform створює namespace argocd та два Helm releases:

- argocd: встановлення Argo CD.
- argocd-applications: створення Application та Repository.

Перевірка:

```bash
kubectl get pods -n argocd
helm list -n argocd
kubectl get applications -n argocd
```

Отримання початкового пароля:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' \
  | base64 -d

echo
```

Port forwarding:

```bash
kubectl -n argocd port-forward svc/argocd-server 8081:443
```

SSH-тунель з локального комп'ютера:

```bash
ssh -N -L 8081:127.0.0.1:8081 \
  -i /path/to/key.pem ubuntu@EC2_PUBLIC_IP
```

Argo CD доступний за адресою:

https://localhost:8081

Для початкового входу використовується користувач admin.

## 17. Конфігурація Argo CD Application

| Параметр | Значення |
|---|---|
| Application | django-app |
| Project | default |
| Repository | devops-gitops |
| Target Revision | main |
| Chart Path | charts/django-app |
| Destination | in-cluster |
| Namespace | django |
| Automated Sync | Enabled |
| Prune | Enabled |
| Self Heal | Enabled |

Application створюється автоматично через Helm Chart.

Argo CD відстежує GitOps-репозиторій та підтримує
відповідність стану Kubernetes конфігурації в Git.

## 18. Django Helm Chart

Helm Chart створює:

- Django Deployment.
- Django ClusterIP Service.
- PostgreSQL Deployment.
- PostgreSQL Service.
- ConfigMap.
- Horizontal Pod Autoscaler.
- Migration Job.

Migration Job запускається після розгортання
та застосовує міграції бази даних.

HPA підтримує від 2 до 6 реплік Django
з цільовим завантаженням CPU 70%.

PostgreSQL використовує emptyDir для навчального середовища.
Для production необхідно використовувати постійне сховище
та резервне копіювання бази даних.

## 19. Результати тестування

### Перша збірка Jenkins

| Параметр | Результат |
|---|---|
| Build Number | 1 |
| Trigger | Manual |
| Source Commit | 2ed932f |
| Image Tag | 1-2ed932f |
| GitOps Commit | 2ccf023 |
| Jenkins Status | SUCCESS |
| Argo CD Sync | Synced |
| Argo CD Health | Healthy |

### Друга збірка Jenkins

Для перевірки автоматичного CI/CD було додано
Terraform-конфігурацію EKS Metrics Server.

Після git push Jenkins самостійно виявив зміни,
зібрав новий образ та оновив GitOps-репозиторій.

| Параметр | Результат |
|---|---|
| Build Number | 2 |
| Trigger | SCM Change |
| Source Commit | 6648d12 |
| Build Duration | 54 seconds |
| Image Tag | 2-6648d12 |
| GitOps Commit | 3747a72 |
| Jenkins Status | SUCCESS |
| Argo CD Sync | Synced |
| Argo CD Health | Healthy |
| Deployment Revision | 2 |

Ручний запуск Jenkins та ручна синхронізація Argo CD
під час другого тесту не використовувалися.

### Перевірка Kubernetes

```bash
kubectl get applications -n argocd
kubectl get pods,hpa -n django

kubectl get deployment django-app -n django \
  -o jsonpath='{.spec.template.spec.containers[0].image}'
```

Фактичний результат:

```text
django-app   Synced   Healthy

Django Pods:       2/2 Running
PostgreSQL:        1/1 Running
Container Restarts: 0
HPA CPU:           5%/70%
HPA Min Replicas:  2
HPA Max Replicas:  6
Image Tag:         2-6648d12
```

### Перевірка HTTP

```bash
kubectl run django-http-test \
  -n django \
  --rm -i \
  --restart=Never \
  --image=curlimages/curl:8.12.1 \
  -- curl -sS -I -H 'Host: localhost' http://django-app/admin/
```

Фактичний результат:

```text
HTTP/1.1 302 Found
Location: /admin/login/?next=/admin/
```

HTTP-запит успішно оброблено Django.
Перенаправлення на сторінку авторизації є очікуваним.

### Перевірка міграцій

```bash
kubectl exec -n django deployment/django-app -- \
  python manage.py migrate --check
```

Результат: Database migrations OK.

### Фінальна перевірка Terraform

```bash
terraform plan -parallelism=1
```

Фактичний результат:

```text
No changes. Your infrastructure matches the configuration.
```

Розгорнута інфраструктура повністю відповідає
Terraform-конфігурації.

## 20. Безпека

У проєкті реалізовано:

- Приватні підмережі для EKS Worker Nodes.
- Обмежений доступ до EKS API.
- ClusterIP Services замість публічних Load Balancers.
- EKS Pod Identity для доступу Jenkins Agent до ECR.
- Jenkins Credentials для GitHub PAT.
- Kubernetes Secrets для Django та PostgreSQL.
- Шифрування Terraform State та EBS.
- Блокування публічного доступу до S3.
- Immutable image tags та ECR image scanning.
- Збірку Docker-образів без privileged-контейнерів.

Початкові паролі адміністраторів та тимчасові токени
необхідно замінювати або відкликати після тестування.

## 21. Видалення інфраструктури

Після завершення тестування необхідно видалити
створені AWS-ресурси для уникнення додаткових витрат.

Рекомендована послідовність:

1. Зупинити автоматичні збірки Jenkins.
2. Видалити Argo CD Application та ресурси Django.
3. Видалити Terraform-модулі Argo CD та Jenkins.
4. Перевірити видалення PVC, PV та EBS volumes.
5. Видалити Docker-образи з ECR.
6. Видалити EKS, ECR та VPC через Terraform.
7. Перенести Terraform State до локального backend.
8. Видалити всі версії об'єктів із S3 bucket.
9. Видалити S3 bucket та DynamoDB table через Terraform.
10. Перевірити відсутність створених платних ресурсів.

Kubernetes та Helm ресурси необхідно видаляти
до видалення EKS-кластера.

Перед кожним terraform destroy необхідно перевіряти
план видалення ресурсів.

## 22. Висновок

У рамках домашнього завдання реалізовано повний
автоматизований CI/CD процес для Django-застосунку.

Jenkins та Argo CD встановлено за допомогою Terraform
та Helm. Jenkins використовує Kubernetes Agents
і Kaniko для збірки Docker-образів.

Оновлення GitOps-репозиторію та розгортання нової версії
застосунку відбуваються автоматично.

Працездатність CI/CD підтверджено двома успішними
збірками, автоматичним Rolling Update, перевіркою
HTTP-запитів, міграцій PostgreSQL та стану Terraform.
