.pragma library

// HakuMenu

// Shared Task Manager category and action glyphs.
var taskManagerIcons = { menu: "", overview: "", cpu: "", memory: "", gpu: "󰢮", disk: "󰋊", network: "󰖩", pin: "󰐃", open: "󰏌", recall: "󰕌", trash: "󰆴" }

// Static hakuMenuModes presentation entries.
var hakuMenuModes = [
    { key: "general", icon: "", label: "Главное" },
    { key: "drun", icon: "", label: "Программы" },
    { key: "theme", icon: "", label: "Тема" }
]

// Hikai-only shell controls remain separate from editable custom actions.
var hakuMenuGeneralItems = [
    { id: "static-wifi", label: "Wi-Fi", icon: "󰖩", command: ["nm-connection-editor"] },
    { id: "static-bluetooth", label: "Bluetooth", icon: "󰂯", command: ["blueman-manager"] },
    { id: "static-disk-manager", label: "Диски", icon: "󰋊", command: ["gparted"] },
    { id: "static-storage-manager", label: "Место на диске", icon: "󰃢", command: ["kitty", "--class", "ncdu", "-e", "sudo", "ncdu", "/"] },
    { id: "static-audio-control", label: "Звук", icon: "", command: ["pavucontrol"] },
    { id: "static-shell-switcher", label: "Сменить оболочку", icon: "", action: "shellSwitcher", command: ["shell_switcher.sh", "--global"] },
    { id: "static-task-manager", label: "Диспетчер задач", icon: "", action: "taskManager" },
    { id: "static-settings", label: "Настройки", icon: "", action: "settings" }
]

// Shared explicit status-edge targets use the existing layout transaction.
var statusBarLayouts = [{value: "topbar", label: "Сверху"}, {value: "leftbar", label: "Справа"}, {value: "taskbar", label: "Снизу"}]

// Static hakuMenuThemeItems presentation entries.
var hakuMenuThemeItems = [
    { label: "Сменить тему", icon: "", action: "Change Theme", toggle: false, showState: false, statePath: "", stateKind: "bool" },
    { label: "Сменить обои", icon: "󰏜", action: "Change Wallpaper", toggle: false, showState: false, statePath: "", stateKind: "bool" },
    { label: "Визуализатор", icon: "󰝚", action: "Cava Underbar", toggle: true, showState: true, stateKey: "stateCavaEnabled", stateKind: "bool" },
    { label: "Автопозиция Cava", icon: "󰝚", action: "Cava Dynamic Position", toggle: true, showState: true, stateKey: "stateCavaDynamicPosition", stateKind: "bool" },
    { label: "Цвет Cava", icon: "󰝚", action: "Cava Color Mode", toggle: true, showState: true, stateKey: "stateCavaColorMode", stateKind: "cavaColor" },
    { label: "Значки", icon: "", action: "Desktop Icons", toggle: true, showState: true, stateKey: "stateDesktopIconsEnabled", stateKind: "bool" },
    { label: "Док", icon: "󰧨", action: "Dockbar", toggle: true, showState: true, chromeKey: "dockbar" },
    { label: "Случайные обои", icon: "", action: "Auto Random Wallpaper", toggle: true, showState: true, stateKey: "randomWallpaper", stateKind: "bool" },
    { label: "Светлая / тёмная", icon: "󰔎", action: "colorMode", toggle: true, showState: true, stateKind: "colorMode" },
    { label: "Панель", icon: "󰍜", action: "layout", shellLayoutSwitch: true },
    { label: "Положение Cava", icon: "󰝚", action: "cavaPosition", cavaPositionSwitch: true },
    { label: "Оболочка", icon: "󰆧", action: "Shell Backend", toggle: false, showState: false, stateKey: "stateShellBackend", stateKind: "backend", backendSwitch: true }
]

// Action Menu

// Static actionMenuThemeItems presentation entries.
var actionMenuThemeItems = [
    {
        id: "font",
        icon: "",
        label: "Шрифт",
        secondaryKey: "fontFamily",
        page: "pages/ThemeFontPage.qml"
    },
    {
        id: "size",
        icon: "",
        label: "Размер шрифта",
        secondaryKey: "fontSize", secondarySuffix: " px",
        page: "pages/ThemeFontSizePage.qml"
    },
    {
        id: "accent",
        icon: "",
        label: "Цвет акцента",
        secondaryKey: "accent",
        page: "pages/ThemeAccentPage.qml"
    },
    {
        id: "niriAnimation",
        icon: "󰤕",
        label: "Анимации Niri",
        secondary: "Window transitions",
        page: "pages/NiriAnimationPage.qml"
    }
]

// Static accentPresets presentation entries.
var accentPresets = [
    { isPicker: true, label: "Pick Color", secondary: "[Press Enter]", icon: "󰈊", hex: "" },
    { isPicker: false, label: "Slate Blue", secondary: "#7288AE", icon: "", hex: "#7288AE" },
    { isPicker: false, label: "Green", secondary: "#A2CB8B", icon: "", hex: "#A2CB8B" },
    { isPicker: false, label: "Peach", secondary: "#FFB399", icon: "", hex: "#FFB399" },
    { isPicker: false, label: "Yellow", secondary: "#EFBF04", icon: "", hex: "#EFBF04" },
    { isPicker: false, label: "Pink", secondary: "#F9B2D7", icon: "", hex: "#F9B2D7" },
    { isPicker: false, label: "White", secondary: "#FFFFFF", icon: "", hex: "#FFFFFF" },
    { isPicker: false, label: "Grey", secondary: "#BFC9D1", icon: "", hex: "#BFC9D1" }
]

// Offered font sizes in their visual order.
var fontSizePresets = [10, 12, 14, 16, 18]

// Power menu actions in their display order.
var actionMenuPowerActions = [
    { id: "suspend", icon: "󰒲", label: "Сон", danger: false },
    { id: "reboot", icon: "", label: "Перезагрузка", danger: true },
    { id: "poweroff", icon: "⏻", label: "Выключение", danger: true },
    { id: "hibernate", icon: "󰤄", label: "Гибернация", danger: false },
    { id: "lock", icon: "󱅞", label: "Блокировка", danger: false },
    { id: "logout", icon: "󰗽", label: "Выйти", danger: false }
]

// Recording modes resolved by the existing recording handlers.
var actionMenuRecordModes = [
    {
        id: "system-audio",
        icon: "󰕧",
        label: "Only Sound",
        secondary: "Screen + System Audio",
        isSubmenu: false
    },
    {
        id: "mic-system",
        icon: "󰍬",
        label: "Micro and Sound",
        secondary: "Screen + Mic + System",
        isSubmenu: true
    },
    {
        id: "no-audio",
        icon: "󰕭",
        label: "No Sound",
        secondary: "Video Only",
        isSubmenu: false
    }
]

// Shell backends in their display order.
var actionMenuShellBackends = [
    {
        id: "classic",
        icon: "󰍹",
        label: "Classic",
        secondary: "Waybar · Rofi · SwayNC"
    },
    {
        id: "hikai",
        icon: "󰆧",
        label: "Hikai",
        secondary: "Quickshell"
    }
]

// Sidebar

// Utility rail tools in their display order.
var sidebarTools = [
    { key: "controlCenter", icon: "󰀻", label: "Управление" },
    { key: "clipboard", icon: "󰅌", label: "Буфер обмена" },
    { key: "tempNote", icon: "󰏫", label: "Блокнот" },
    { key: "taskManager", icon: "", label: "Диспетчер задач" }
]

// Control Center top-grid actions; availability and state remain runtime-owned.
var sidebarControlCenterActions = [
    { key: "wifi", icon: "󰤨", label: "Wi-Fi", toggle: true },
    { key: "bluetooth", icon: "󰂯", label: "Bluetooth", toggle: true },
    { key: "idleInhibit", icon: "󰈈", label: "Без сна", toggle: true },
    { key: "nightLight", icon: "󰖔", label: "Ночной свет", toggle: true },
    { key: "dockbar", icon: "󰐃", label: "Док", toggle: true },
    { key: "desktopIcons", icon: "󰀻", label: "Значки", toggle: true },
    { key: "cava", icon: "󰝚", label: "Визуализатор", toggle: true },
    { key: "wallpaper", icon: "", label: "Обои", toggle: false }
]

// Dashboard

// Widget identity and titles; QML retains implementation components.
var dashboardWidgets = [
    {
        key: "calendar",
        title: "Календарь"
    },
    {
        key: "devices",
        title: "Микшер"
    },
    {
        key: "bio",
        title: "О себе"
    }
]

// Wallpaper

// Wallpaper media kinds in their tab order.
var wallpaperKinds = [
    {id: "static", name: "Images"},
    {id: "video", name: "Lively"}
]

// Video quality labels and preset identifiers.
var wallpaperVideoProfiles = [
    {label: "720p", shortLabel: "720p", description: "Save memory: 720p / 24 fps", value: "low-memory"},
    {label: "Screen", shortLabel: "Fit", description: "Match screen quality", value: "screen"},
    {label: "Original", shortLabel: "Full", description: "Original video quality", value: "original"}
]
