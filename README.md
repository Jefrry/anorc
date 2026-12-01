# Ресурсный центр

Сайт на WordPress и PHP. В `theme/` лежит тема, в `plugins/` и `mu-plugins/` — плагины.

## Локальный запуск через Podman

Понадобятся Bash 4.4+, Podman, Node.js 22–26, pnpm 11, `curl` и `unzip`.
На Windows команды можно выполнять в Git Bash.
`scripts/setup-local.sh` собирает подсветку кода, создаёт `.env` и подготавливает редактор
Markup Markdown и русские языковые файлы.

В Bash из корня репозитория:

```bash
pnpm install --frozen-lockfile
bash scripts/setup-local.sh
podman compose up -d --build --wait
```

Если Windows/WSL не перенаправляет порт Podman на localhost, запустите в отдельном
окне `node ./localhost.mjs` и оставьте его открытым.

Сайт: <http://localhost:8080/>. Админка: <http://localhost:8080/wp-admin/>.
При первом открытии завершите обычную установку WordPress: название
«Ресурсный центр», свои логин, пароль и email. Тема активируется автоматически.

PHP/CSS темы в `theme/` и локальный запрет индексации в `mu-plugins/` подключены
с компьютера: сохраните файл и обновите страницу. Пересборка не нужна.

Для работы с публикациями скрипт подготовки скачивает бесплатный Markup Markdown
4.0.2 из каталога WordPress. На существующей установке повторите `bash scripts/setup-local.sh`
и `podman compose up -d --force-recreate --wait`, чтобы подключить плагины.
В админке активируйте сначала **Markup Markdown**, затем **Публикации
Ресурсного центра**. Назначайте авторам штатную роль **Автор**.
Исходники плагина сайта в `plugins/resource-center-publications/`
подключены с компьютера и обновляются без пересборки.

Статья и оглавление рендерятся в PHP. Для рендера нужны расширения DOM и
mbstring. Подсветка кода подключается отдельным локальным скриптом.

## Комплект для FTP

Для упаковки нужен `zip` или системный `tar.exe` на Windows.
Запустите из корня репозитория после `pnpm install`:

```bash
bash scripts/build-ftp-package.sh
```

Готовый архив появляется в `dist/resource-center-ftp.zip`.
Сборка использует редактор из локального кеша либо скачивает его из каталога
WordPress. Если сборочная машина без интернета, передайте официальный
[`markup-markdown.4.0.2.zip`](https://downloads.wordpress.org/plugin/markup-markdown.4.0.2.zip)
параметром `--markup-markdown-zip PATH`. Параметр `--core-language-zip PATH` принимает ZIP
русского выпуска WordPress 6.7.1 или архив с языковыми файлами в корне.
Инструкция [FTP.md](FTP.md) также входит в архив.

## Повторный локальный запуск

Команды выполняются из корня репозитория.

```bash
podman compose up -d --build --force-recreate --wait # после правок Dockerfile/php-local.ini/apache-local.conf/compose.yaml
podman compose stop                             # остановка
podman compose up -d --wait                      # повторный запуск
```

Перенаправление остановите Ctrl+C в его окне; при необходимости снова запустите
`node ./localhost.mjs`. После перезапуска машины Podman перезапустите помощник,
чтобы он заново определил её адрес.

Данные живут в отдельных томах `desnica-wordpress_mysql_data` и
`desnica-wordpress_wordpress_data`. `stop`, `up` и пересборка их сохраняют.
Не используйте `down -v` и не удаляйте тома. `.env` содержит сгенерированные
локальные пароли БД, исключён из Git; повторный запуск подготовки его не меняет.
Не меняйте пароли в `.env` после создания MySQL без отдельной смены паролей в БД.

Точные образы закреплены по digest: WordPress 6.7.1, PHP 8.3.16,
Apache 2.4.62, MySQL Community 8.0.40, Linux amd64. Ядро, плагины и темы
не обновляются через админку локального окружения. Эти версии не являются
подтверждением конфигурации Timeweb. Индексация заблокирована локальным
обязательным плагином: HTTP-заголовок, meta robots, robots.txt.

Для проверки FTP-комплекта на отдельной установке запустите
`podman compose -f compose.yaml -f compose.acceptance.yaml up -d --build --wait`.
Установка доступна на порту 8081 и использует отдельные тома.
Инструкция по установке комплекта доступна в [FTP.md](FTP.md).
