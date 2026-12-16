![Cloud Gold — Niri, Hikai, Void Linux](docs/cloud-gold.svg)

**Cloud Gold** — тёмный райс для Niri на Void Linux. В основе — Hikai из [HakuSpace](https://github.com/hakuimaku/hakuspace), с боковой панелью, тёплой палитрой и русскими подписями. В комплекте — темы Kitty, Fastfetch, Rofi, Cava и Swaylock.

Панель управляет Wi-Fi, звуком, яркостью и профилями питания. В меню батареи галочка показывает режим, который подтвердил `power-profiles-daemon`. Аватар и данные сеанса в репозиторий не входят.

## Обои

![Девять фонов из коллекции Niri Gold](docs/wallpapers.jpg)

В комплекте **[9 изображений](home/Pictures/Wallpapers/Niri-Gold) и [видео Cloud Sea](home/Videos/Wallpapers/Niri-Gold/Cloud-Sea-3x.mp4)** (2400 × 1200, 48 секунд, без звука). Вместе около 69 МиБ. Установщик копирует их в `~/Pictures/Wallpapers/Niri-Gold/` и `~/Videos/Wallpapers/Niri-Gold/`.

На первом запуске Hikai выбирает статичный Cloud Sea, если ещё нет сохранённого фона. Для анимации нажмите `Super + Shift + Y`, откройте видео и выберите `Cloud-Sea-3x`. Для статичных обоев нужен `awww`, для видео — FFmpeg и Qt Multimedia.

Cloud Sea — адаптация [работы bas3line](https://ascii.rest/cloud-sea/) ([MIT](docs/Cloud-Sea-LICENSE.txt)). Остальные изображения принадлежат своим авторам; лицензия кода на них не распространяется.

## Перед установкой

Целевая среда — **Niri 26.04**, **Quickshell 0.3.2**, Void Linux с runit и elogind. Нужна сборка Niri с поддержкой `background-effect`. Конфиг рассчитан на обычные пути `~/.config` и `~/.local`.

- Основа: Git, Python 3.10+, Bash, Niri, Quickshell (`qs`), Qt 6 Wayland, D-Bus, elogind, агент Polkit, `jq`, `flock`, `notify-send`, `xdg-utils` и JetBrainsMono Nerd Font.
- Панель: PipeWire, WirePlumber (`wpctl`), `pactl`, `playerctl`, `brightnessctl`, UPower, `power-profiles-daemon`, NetworkManager, `nm-applet`, Python-модули `dbus` и `gi`.
- Сеанс: `swayidle`, `swaylock`, `wl-clipboard`, `cliphist`, Kitty, Rofi. Проверьте блокировку экрана до повседневного использования. Через 10 минут простоя по умолчанию включается сон.
- Дополнительно: Firefox, Fastfetch, Cava, `niri-float-sticky`, Gammastep, `awww`, FFmpeg, ImageMagick, `wl-screenrec` или `wf-recorder`. Для обоев положите свои изображения в `~/Pictures/Wallpapers`, видео — в `~/Videos/Wallpapers`.

Установщик не ставит пакеты, не включает системные службы и не требует `sudo`. В `~/hakucfg/wm/niri-custom.kdl` есть автозапуск PipeWire и PipeWire-Pulse: удалите эти строки, если ими уже управляет менеджер сеанса.

## Установка

```sh
git clone https://github.com/evrytests-maker/niri-gold.git
cd niri-gold
python3 install.py            # только список изменений
python3 install.py --apply    # копирование с резервной копией
niri validate -c "$HOME/.config/niri/hakuspace.kdl"
```

**Проверьте строки `replace` перед применением.** Скрипт копирует содержимое `home/` в домашний каталог, в том числе утилиты в `~/.local/bin`, настройки приложений и файлы Hikai. Заменяемые файлы и ссылки сохраняются в `~/.cloud-gold-backup-…/`, список новых файлов — в `added.txt`. Настройки общие для всех сеансов пользователя. Лучше ставить вне работающей сессии Hikai или на отдельном пользователе.

`~/.config/niri/config.kdl` установщик не меняет. Если этот файл уже указывает на `hakuspace.kdl`, профиль обновится сразу. Для отдельного запуска из свободной TTY:

```sh
export PATH="$HOME/.local/bin:$PATH"
dbus-run-session -- niri --session -c "$HOME/.config/niri/hakuspace.kdl"
```

Проверка оболочки: `qs -c hakuspace ipc call shell ping` должна вернуть `pong`. Лог запуска — `$XDG_RUNTIME_DIR/hikai-gold.log`.

Для отката выйдите из сеанса, просмотрите `added.txt` и удалите только ненужные новые файлы. Верните сохранённые `.config/`, `.local/`, `hakucfg/`, `Pictures/` и `Videos/` из каталога резервной копии в `$HOME`, сохраняя ссылки. Установщик отказывается писать через символьные ссылки на родительские каталоги.

## Горячие клавиши

| Клавиши | Действие |
|---|---|
| `Super + Shift + /` | Поиск по всем сочетаниям |
| `Super + Q` / `Super + Enter` | Kitty |
| `Alt + Space` / `Super + R` | Поиск приложений / главное меню |
| `Super + Space` | EN ↔ RU |
| `Super + Shift + Z` | Настройки Hikai |
| `Super + Y` / `Super + Shift + Y` | Выбор обоев / управление обоями |
| `Super + H` / `Super + N` | Виджеты / уведомления |
| `Super + L` / `Super + Shift + L` | Включить / выключить ночной свет |
| `Super + Shift + Q` | Меню завершения сеанса |

Размеры, модули и тайминги панели — [panel.jsonc](home/hakucfg/hikai/panel.jsonc). Клавиши — [keybinds.kdl](home/.config/niri/hakuspace/keybinds.kdl). Личные переопределения Niri — `~/hakucfg/wm/niri-custom.kdl`.

## Профили питания

Откройте меню батареи и выберите один из поддерживаемых режимов. Для диагностики запустите `powerprofilesctl list` и `powerprofilesctl get`. Если `powerprofilesctl set balanced` возвращает ошибку записи в `policy…/boost`, проверьте, не отключает ли сторонний скрипт глобальный CPU Boost при работе от батареи. На Void проверьте также `/etc/rc.local` и правила udev. Не поручайте управление Boost и EPP двум контроллерам одновременно. Установщик не правит ядро, udev, sudoers или системные скрипты конкретного ноутбука.

### Низкий заряд

[Скрипт Hikai](home/.local/bin/hikai-low-battery) запускается вместе с Niri. При разряде до **10%** он включает `power-saver` и ограничивает яркость встроенного экрана до **25%**. Если экран уже темнее, яркость не повышается. На каждый следующий процент появляется одно актуальное предупреждение. С **5%** оно не исчезает по таймеру. Сам скрипт не отправляет ноутбук в сон и не выключает его.

При подключении питания скрипт закрывает предупреждение, возвращает яркость и выбирает профиль сети из `~/.config/powerdevilrc` (по умолчанию `balanced`). Ручные изменения после срабатывания сохраняются. KDE устанавливать не нужно. Скрипт рассчитан на одну системную батарею; батареи периферии игнорируются.

Пороги задаются константами `LOW`, `CRITICAL` и `DIM_PERCENT` в начале скрипта. Журнал: `$XDG_RUNTIME_DIR/hikai-low-battery.log`. Чтобы отключить автоматику, уберите строку запуска `hikai-low-battery` из `~/hakucfg/wm/niri-custom.kdl` и войдите в сеанс заново.

## Происхождение

Адаптация [HakuSpace, ревизия f8ed7f7](https://github.com/hakuimaku/hakuspace/tree/f8ed7f74fb79ef7b5d496b2422a6cc3f9da56aba). Исходная оболочка и скрипты — Hakuimaku, [MIT](LICENSE). Профиль Cloud Gold для Niri и Void Linux — [evrytests-maker](https://github.com/evrytests-maker).
