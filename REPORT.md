# Дипломный практикум в Yandex.Cloud - Стрельников Александр

## Цели:

1. Подготовить облачную инфраструктуру на базе облачного провайдера Яндекс.Облако.
2. Запустить и сконфигурировать Kubernetes кластер.
3. Установить и настроить систему мониторинга.
4. Настроить и автоматизировать сборку тестового приложения с использованием Docker-контейнеров.
5. Настроить CI для автоматической сборки и тестирования.
6. Настроить CD для автоматического развёртывания приложения.

## Результаты:

1. Конфигурации Terraform: [основная инфраструктура](https://github.com/Stvrrow/netology-diplom/tree/main/terraform) и [bootstrap](https://github.com/Stvrrow/netology-diplom/tree/main/bootstrap). Создание ресурсов описано в Terraform, state основной инфраструктуры хранится в S3.
2. Terraform pipeline: [успешный запуск GitHub Actions](https://github.com/Stvrrow/netology-diplom/actions/runs/52791158429) и [скриншот](img/11-terraform-pipeline.jpg).
3. [Ansible-плейбук и шаблоны для установки Kubernetes](https://github.com/Stvrrow/netology-diplom/tree/main/ansible).
4. [Репозиторий приложения с Dockerfile](https://github.com/Stvrrow/netology-diplom-app). Образ: `cr.yandex/crpgghcl2qvfu775cepo/netology-diplom-app:v1.0.1`.
5. [Конфигурационные файлы Kubernetes](https://github.com/Stvrrow/netology-diplom/tree/main/kubernetes).
6. [Тестовое приложение](http://51.250.12.242/) и [Grafana](http://51.250.12.242/grafana/). Данные доступа к Grafana передам преподавателю отдельно.
7. Оба репозитория размещены на GitHub.

## Создание облачной инфраструктуры

Подготовил конфигурацию Terraform. Использовал существующие облако и каталог.

![Облако и каталог](img/01-cloud-folder.png)

В [bootstrap](bootstrap/) описал сервисную УЗ, создание бакета для state, Container Registry и назначение прав сервисной УЗ.

Существующую сервисную УЗ импортировал в state bootstrap:

```text
$ terraform import yandex_iam_service_account.terraform ajeajnsgvtn9tq2mvu5k
Import successful!
```

После импорта план bootstrap не предлагает изменений.

Создал бакет netology-state-bucket. Подключил основную конфигурацию к S3 backend, для блокировки state использовал use_lockfile.

```hcl
key          = "diplom/terraform.tfstate"
use_lockfile = true
```

![Бакет для state](img/03-state-bucket.png)

Создал реестр netology-app для хранения образов приложения.

![Container Registry](img/04-container-registry.png)

В [terraform](terraform/) описал сеть, три подсети в разных зонах доступности, группу безопасности и три ВМ с Ubuntu 22.04. Для worker-нод использовал прерываемые ВМ.

Публичный IP назначил только master-ноде. Для выхода worker-нод в интернет добавил NAT-шлюз и таблицу маршрутизации.

```hcl
nat = each.value.role == "control"
```

SSH-ключ передал через cloud-init. Разрешил SSH, Kubernetes API, HTTP и обмен трафиком между узлами.

![Виртуальные машины](img/08-virtual-machines.jpg)

## Создание Kubernetes кластера

Подготовил [Ansible-плейбук](ansible/site.yml) и установил K3s v1.37.4+k3s1 на три узла. Узел netology-control использовал в качестве master-ноды, netology-worker-1 и netology-worker-2 — в качестве worker-нод.

Inventory генерируется Terraform в terraform/hosts.ini. Подключение к worker-нодам настроил по внутренним адресам через ProxyJump на master-ноду.

Настроил Traefik на master-ноде с hostPort 80. Параметры находятся в [traefik-values.yml](kubernetes/traefik-values.yml).

Плейбук сохранил kubeconfig в ~/.kube/config. Установил локальный kubectl и проверил доступ к кластеру командами kubectl get nodes и kubectl get pods --all-namespaces.

```text
$ kubectl get nodes
NAME                STATUS   ROLES           AGE   VERSION
netology-control    Ready    control-plane   21h   v1.37.4+k3s1
netology-worker-1   Ready    <none>          21h   v1.37.4+k3s1
netology-worker-2   Ready    <none>          21h   v1.37.4+k3s1
```

## Создание тестового приложения

Подготовил статическую страницу на nginx, Dockerfile и конфигурацию сервера. Разместил их в отдельном репозитории: https://github.com/Stvrrow/netology-diplom-app.

```dockerfile
FROM nginx:1.30.9-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html
```

Собрал образ и загрузил его в Yandex Container Registry:

```text
cr.yandex/crpgghcl2qvfu775cepo/netology-diplom-app:v1.0.0
```

## Мониторинг и деплой приложения

Подготовил [манифест приложения](kubernetes/application.yml): Deployment, Service и Ingress. Создал Secret yandex-registry из существующего ключа сервисной УЗ и развернул приложение.

Через [kube-prometheus-stack](kubernetes/monitoring.yml) установил Prometheus, Grafana, Alertmanager, node-exporter и kube-state-metrics.

Настроил HTTP-доступ через Traefik. Приложение доступно по адресу http://51.250.12.242/, Grafana — http://51.250.12.242/grafana/.

![Тестовое приложение](img/09-application.jpg)

Проверил состояние подов:

```text
$ kubectl get pods --all-namespaces
NAMESPACE     NAME                                                     READY   STATUS    RESTARTS        AGE
default       netology-diplom-app-648bbdd457-9ql4h                     1/1     Running   0               9m50s
kube-system   coredns-b665f9f77-k25vv                                  1/1     Running   0               21h
kube-system   local-path-provisioner-6bdf7ff66-cxrqn                   1/1     Running   0               21h
kube-system   metrics-server-7ff696777f-jq45p                          1/1     Running   0               21h
kube-system   traefik-47l6m                                            1/1     Running   0               21h
monitoring    alertmanager-monitoring-kube-prometheus-alertmanager-0   2/2     Running   0               7m57s
monitoring    monitoring-grafana-84895459d4-5zxcv                      3/3     Running   0               11m
monitoring    monitoring-kube-prometheus-operator-664d7698b8-xbnnb     1/1     Running   0               9m50s
monitoring    monitoring-kube-state-metrics-ff7ff689b-b4rkp            1/1     Running   0               11m
monitoring    monitoring-prometheus-node-exporter-279tv                1/1     Running   1 (8m13s ago)   19h
monitoring    monitoring-prometheus-node-exporter-66fqd                1/1     Running   1 (8m1s ago)    19h
monitoring    monitoring-prometheus-node-exporter-r2gdm                1/1     Running   0               19h
monitoring    prometheus-monitoring-kube-prometheus-prometheus-0       2/2     Running   0               8m8s
```

Открыл дашборд Kubernetes / Compute Resources / Nodes Overview. Prometheus получает метрики всех трёх узлов.

![Мониторинг узлов](img/10-grafana-nodes.jpg)

## CI/CD

Настроил [Terraform workflow](.github/workflows/terraform.yml) в GitHub Actions. При коммите в main он выполняет terraform init, plan и apply на локальном self-hosted runner. Ключ сервисной УЗ, параметры Terraform и credentials S3 читаются с локальной машины.

Подключил runner и проверил [выполнение pipeline](https://github.com/Stvrrow/netology-diplom/actions/runs/52613629452). Все шаги завершились успешно.

![Terraform pipeline](img/11-terraform-pipeline.jpg)

В репозитории приложения настроил [workflow](https://github.com/Stvrrow/netology-diplom-app/blob/main/.github/workflows/application.yml) сборки и публикации образов. При коммите используется тег `sha-<commit>`. При создании Git-тега образ получает такой же тег, после публикации выполняется деплой в Kubernetes.

Проверил [сборку при коммите в main](https://github.com/Stvrrow/netology-diplom-app/actions/runs/52790425220). Образ собран и отправлен в реестр.

![Сборка приложения](img/12-application-build.jpg)

Опубликовал тег v1.0.1. [Pipeline](https://github.com/Stvrrow/netology-diplom-app/actions/runs/52790425189) собрал образ с тегом v1.0.1, загрузил его в реестр и выполнил деплой. Проверил образ в Deployment:

```text
$ kubectl get deployment netology-diplom-app -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
cr.yandex/crpgghcl2qvfu775cepo/netology-diplom-app:v1.0.1
```

![Деплой приложения по тегу](img/13-application-deploy.jpg)
