<img src="https://raw.githubusercontent.com/sqeezy-53/school-day/v1.2.0/packaging/icons/io.github.sqeezy_53.school-day.svg" width="72" alt="Логотип">

# Школьный день

Бесплатное приложение для расписания уроков и домашних заданий на Linux. Данные автоматически синхронизируются с несколькими телефонами в одной локальной сети.

![Расписание School Day](docs/screenshots/desktop-schedule-1.2.0.png)

<details>
<summary>Ещё скриншоты</summary>

![Просмотр фотографии](docs/screenshots/desktop-photo-1.2.0.png)

</details>

## Установка

**Linux x86-64.** Установите Flatpak и откройте файл установки в центре приложений. [Установка Flatpak](https://flathub.org/en/setup) · [Файл установки «Школьного дня»](https://sqeezy-53.github.io/school-day-flatpak/v2/school-day.flatpakref)

Обновления из подписанного источника появятся в центре приложений. [Скачать файл Flatpak 1.2.0](https://github.com/sqeezy-53/school-day-flatpak/releases/download/v1.2.0/school-day-1.2.0-x86_64.flatpak) · [Выпуски](https://github.com/sqeezy-53/school-day-flatpak/releases/latest)

Если у вас установлен Flatpak 1.0.1, закройте приложение и один раз подключите новый источник. Расписание и ДЗ сохранятся.

```sh
flatpak remote-add --user --if-not-exists school-day-v2 https://sqeezy-53.github.io/school-day-flatpak/v2/school-day.flatpakrepo
flatpak install --user --reinstall school-day-v2 io.github.sqeezy_53.school-day
```

Для установки на весь компьютер используйте `--system` вместо `--user` в обеих командах.

## Участие в проекте

Нашли ошибку? Создайте [Issue](https://github.com/sqeezy-53/school-day/issues) в основном репозитории.

[Сборка и выпуск](docs/release.md)

Проект распространяется по лицензии GPL-3.0-only.

[Политика конфиденциальности](https://github.com/sqeezy-53/school-day/blob/v1.2.0/docs/privacy/PRIVACY.txt)
