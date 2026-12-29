# netology-diplom

Дипломный проект DevOps в Yandex Cloud. Автор — Стрельников Александр.

Репозиторий содержит конфигурации облачной инфраструктуры, Kubernetes-кластера, мониторинга и Terraform pipeline для [дипломной работы](https://github.com/netology-code/devops-diplom-yandexcloud).

Ход выполнения и подтверждённые результаты находятся в [REPORT.md](REPORT.md).

### Структура проекта

[bootstrap/](bootstrap/) — бакет Terraform state, Container Registry и права сервисного аккаунта terra.

[terraform/](terraform/) — сеть, подсети, NAT-шлюз, группа безопасности, виртуальные машины и генерация inventory.

[ansible/](ansible/) — установка и настройка Kubernetes через K3s.

[kubernetes/](kubernetes/) — настройки Traefik, манифесты приложения и мониторинга.

[.github/workflows/](.github/workflows/) — Terraform workflow для GitHub Actions с локальным self-hosted runner.

### Архитектура

Кластер состоит из одной master-ноды и двух worker-нод в разных зонах доступности. Публичный IP назначен master-ноде, worker-ноды используют внутренние адреса и выходят в интернет через NAT-шлюз. SSH-подключение к worker-нодам выполняется через control.

Traefik принимает HTTP-трафик на порту 80: приложение доступно по пути /, Grafana — по /grafana/. Мониторинг развёрнут через kube-prometheus-stack и включает Prometheus, Grafana, Alertmanager, node-exporter и kube-state-metrics.

### Тестовое приложение

Исходники nginx-приложения и Dockerfile находятся в отдельном репозитории [netology-diplom-app](https://github.com/Stvrrow/netology-diplom-app).

Образ приложения: cr.yandex/crpgghcl2qvfu775cepo/netology-diplom-app:v1.0.0.

### Terraform pipeline

Подготовлен [workflow](.github/workflows/terraform.yml), описывающий автоматические init, plan и apply при коммите в main. Ключ сервисного аккаунта, креды для S3 и tfvars читаются с локальной машины, на которой запускается runner.