#!/usr/bin/env bash

# Основные параметры скриптов HakuSpace.
# Не меняй SETTING_VERSION: update.sh проверяет по нему версию настроек.
SETTING_VERSION="26.12-1"

if [[ "$1" == "--version" || "$1" == "-v" ]]; then
    echo "$SETTING_VERSION"
    exit 0
fi

# ====== Общие настройки ======
# Приветствие при входе для скриптов, которые учитывают эту переменную.
WELCOME_MSG=true

# Температура ночного света в кельвинах. У Win+L отдельное значение в keybinds.kdl.
NIGHT_LIGHT_TEMPERATURE=4000
SCREENSHOT_DIR="$HOME/Pictures/Screenshots"

# Встроенные снимки Niri не используют SCREENSHOT_DIR. Путь задаётся параметром
# screenshot-path в ~/.config/niri/hakuspace/config.kdl.



# ====== Обои ======
WALL_DIR="$HOME/Pictures/Wallpapers"
WALL_MPV_DIR="$HOME/Videos/Wallpapers" # Папка с видеообоями.
WALL_INTERVAL=300 # Интервал случайной смены обоев, в секундах.
ACCENT_COLOR_BASED_ON_WALLPAPER=true
AWWW_OPTS="--transition-type random --transition-step 90 --transition-fps 60" # Эффект перехода между обоями в awww.

# Как выбирать цвет акцента из обоев:
# vivid — самый выразительный;
# dominant — преобладающий;
# brightest — самый светлый;
# saturated — наиболее насыщенный.
ACCENT_COLOR_MODE="vivid"



# ====== Запись экрана ======
SCREENREC_SAVE_DIR="$HOME/Videos"

# Программа записи должна быть доступна через PATH.
REC_COMMAND="gpu-screen-recorder"

REC_OPTS="-f 60" # Параметры записи, например -f 60 задаёт 60 кадров в секунду.



# ====== Кэш миниатюр обоев ======
# Если в Rofi повторяются миниатюры или у них низкое разрешение,
# можно изменить параметры ImageMagick, которые создают эти изображения.
# Текущая обрезка подходит для изображений с главным объектом по центру.
# Чтобы изменить параметры, убери # перед нужной переменной.
# Кэш: ${XDG_CACHE_HOME:-$HOME/.cache}/hakuspace/wallpaper/. Для обновления смени обои.

# GEN_WIDE_OPTS=${GEN_WIDE_OPTS:-"-resize 800x250^ -gravity Center -crop 800x250+0+0 +repage"}
# GEN_BOX_OPTS=${GEN_BOX_OPTS:-"-resize 1653x852^ -gravity Center -extent 1653x852 -gravity NorthWest -crop 1212x852+400+0 +repage"}



# ====== Размеры шрифтов в режиме ожидания HakuSpace (haku.sh) ======
HAKU_CLOCK_FONT_SIZE=10
HAKU_GENERAL_FONT_SIZE=11
HAKU_TERMINAL_FONT_SIZE=14



# ====== Выход из сеанса (exit.sh) ======
# Порог предупреждения об использовании памяти, в мегабайтах.
RAM_THRESHOLD_MB=300
# Приложения для обычного, а затем принудительного закрытия при выходе.
# Пример: EXIT_APP_LIST_USER=("discord" "firefox" "code")
EXIT_APP_LIST_USER=()
