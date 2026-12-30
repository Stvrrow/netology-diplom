# netology-diplom

Дипломный проект DevOps в Yandex Cloud. Автор — Стрельников Александр.

Репозиторий содержит конфигурации облачной инфраструктуры, Kubernetes-кластера, мониторинга и Terraform pipeline для [дипломной работы](https://github.com/netology-code/devops-diplom-yandexcloud).

Ход выполнения и подтверждённые результаты находятся в [REPORT.md](REPORT.md).

### Структура проекта

[bootstrap/](bootstrap/) — сервисная УЗ, её права, бакет Terraform state и Container Registry.

[terraform/](terraform/) — сеть, подсети, NAT-шлюз, группа безопасности, виртуальные машины и генерация inventory.

[ansible/](ansible/) — установка и настройка Kubernetes через K3s.

[kubernetes/](kubernetes/) — настройки Traefik, манифесты приложения и мониторинга.

[.github/workflows/](.github/workflows/) — Terraform workflow для GitHub Actions с локальным self-hosted runner.

### Архитектура

Кластер состоит из одной master-ноды и двух worker-нод в разных зонах доступности. Публичный IP назначен master-ноде, worker-ноды используют внутренние адреса и выходят в интернет через NAT-шлюз. SSH-подключение к worker-нодам выполняется через master-ноду.

Traefik принимает HTTP-трафик на порту 80: приложение доступно по пути /, Grafana — по /grafana/. Мониторинг развёрнут через kube-prometheus-stack и включает Prometheus, Grafana, Alertmanager, node-exporter и kube-state-metrics.

### Тестовое приложение

Исходники nginx-приложения и Dockerfile находятся в отдельном репозитории [netology-diplom-app](https://github.com/Stvrrow/netology-diplom-app).

Образ приложения: cr.yandex/crpgghcl2qvfu775cepo/netology-diplom-app:v1.0.1.

### Terraform pipeline

Настроен [workflow](.github/workflows/terraform.yml), выполняющий автоматические init, plan и apply при коммите в main. Ключ сервисного аккаунта, креды для S3 и tfvars читаются с локальной машины, на которой запускается runner. [Первый запуск](https://github.com/Stvrrow/netology-diplom/actions/runs/52613629452) завершился успешно.

В репозитории приложения настроен [workflow](https://github.com/Stvrrow/netology-diplom-app/blob/main/.github/workflows/application.yml) сборки и публикации образа при коммите, а также деплоя в Kubernetes при создании Git-тега. Сборка по коммиту и деплой по тегу v1.0.1 проверены.
