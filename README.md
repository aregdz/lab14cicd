# Лабораторная работа № 14 — GitOps с Argo CD

**Выполнил:** Джараян Арег. **Базовый уровень, вариант № 14:** Nginx (несколько реплик), манифесты plain YAML — Deployment + Service.

## Суть работы
В репозитории лежат манифесты Kubernetes и Argo CD Application. Argo CD отслеживает ветку main и папку manifests/ как источник желаемого состояния приложения. При изменении количества реплик в Git контроллер синхронизирует кластер без ручного `kubectl apply` для приложения.

## Что запускается в GitHub Actions
1. На временной машине GitHub создаётся Kubernetes-кластер Kind.
2. Устанавливается Argo CD, проверяется готовность его компонентов.
3. Создаётся Application `lab14-nginx` с `automated`, `prune: true`, `selfHeal: true`.
4. Синхронизируются 2 реплики Nginx, проверяется HTTP-ответ.
5. GitHub Actions меняет `replicas: 2` на `3` **в Git** и отправляет коммит. Argo CD автоматически развёртывает 3 реплики.
6. Ручное изменение `kubectl scale ... --replicas=1` вызывает расхождение; Argo CD должен восстановить 3 реплики по Git.
7. Новый Git-коммит возвращает `replicas: 2`, Argo CD синхронизирует откат.
8. Логи и состояния сохраняются в артефакте `lab14-gitops-report`.

## Основные файлы
- `manifests/deployment.yaml` — nginx Deployment;
- `manifests/service.yaml` — Kubernetes Service;
- `apps/application.yaml` — GitOps Application;
- `scripts/check_gitops.sh` — проверка Synced / Healthy и числа реплик;
- `scripts/check_http.sh` — проверка веб-страницы;
- `.github/workflows/gitops.yml` — автоматический процесс.

[Открыть GitHub Actions](https://github.com/aregdz/lab14cicd/actions)

**Важно:** кластер создаётся на временной машине GitHub Actions и после работы удаляется. Постоянного публичного сайта нет.
