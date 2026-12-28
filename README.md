# NetbookOS (Asus Eee PC / i686)

**[Русский](#русский)** | **[English](#english)**

![NetbookOS Wallpaper](overlay/usr/local/share/backgrounds/netbookos-wallpaper.png)

---

<a id="русский"></a>
## Русский

Лёгкая, быстрая и цельная операционная система в стиле **Linux Mint**, созданная специально для 32-битных нетбуков на базе **Intel Atom / Celeron M (`i686`, 2 ГБ ОЗУ, экран `1024×600`)**.

### Зачем мы это собрали (идея проекта)

Старые нетбуки вроде **Asus Eee PC** всё ещё живы физически — у них удобная клавиатура, компактный корпус, SSD и Wi-Fi, — но в современном мире они оказались «брошены»:
* Большинство современных дистрибутивов Linux прекратили поддержку 32-битной архитектуры `i386/i686`.
* Современные ОС на 1–2 ГБ ОЗУ превращают нетбук в слайд-шоу.
* «Сверхминимальные» сборки часто выглядят как привет из 90-х, не умеют из коробки подключать Wi-Fi, не имеют магазина приложений, офиса и нормального установщика под экран `1024×600`.

**Цель NetbookOS** — дать вторую жизнь 32-битному нетбуку на Intel Atom, сделав его **красивым, отзывчивым и реально полезным рабочим инструментом**: для текстов и таблиц, кода и терминала, веб-сёрфинга, YouTube без тормозов и повседневных задач — в привычном и утончённом стиле Linux Mint.

### Скриншоты и фото с реального Asus Eee PC

| Рабочий стол на реальном Asus Eee PC (Wi-Fi `ath9k` из коробки) | Загрузка на Asus Eee PC |
| :---: | :---: |
| ![Asus Eee PC Desktop](docs/screenshots/eeepc-desktop-wifi.jpg) | ![Asus Eee PC Boot](docs/screenshots/eeepc-boot.jpg) |

**Встроенные фотореалистичные обои `1024×600` (Misty Emerald Aurora):**

![NetbookOS Forest Aurora](overlay/usr/local/share/backgrounds/netbookos-wallpaper.png)

### Что внутри NetbookOS

* **База**: минимальный **Debian 12 Bookworm (`i386`)** с ядром `linux-image-686` (без требования PAE — запускается на любом 32-битном Eee PC и видит 2 ГБ ОЗУ).
* **Единый утончённый стиль GTK3 (`Arc-Dark` + `Papirus-Dark` + мятный `#35b97d`)**:
  * Компактная нижняя панель `28 px` под экран `1024×600`, кнопка «Меню» с фирменным значком NetbookOS (*Whisker Menu*) и быстрый запуск.
  * Штатный нативный индикатор батареи + ползунок яркости (`xfce4-power-manager-plugins` + `brightnessctl` + резервный GTK3-поповер через `xrandr`).
  * Переключение раскладки **EN/RU (`Alt+Shift`)**, Wi-Fi (`NetworkManager`, `isc-dhcp-client`, `non-free-firmware` для Atheros, Ralink, Realtek, Broadcom, Intel).
* **Красивый старт**:
  * Центрированный графический загрузчик **ISOLINUX (`vesamenu.c32`)** и оформленный **GRUB 2**.
  * Анимированная заставка загрузки **Plymouth NetbookOS** вместо чёрного экрана.
* **Собственные нативные GTK3-приложения под `1024×600`**:
  * **Установщик + Режим восстановления (`netbookos-install`)** — чистая установка на SSD/HDD (MBR + `ext4` + GRUB BIOS) и **режим восстановления без потери данных** (чинит ОС, ядро и GRUB, сохраняя `/home`, настройки и Wi-Fi).
  * **Магазин приложений (`netbookos-store`)** + **Synaptic** + **GDebi** (установка `.deb` двойным кликом, как `.exe` в Windows).
  * **YouTube Плеер (`netbookos-youtube`)** — поиск и плавный просмотр в `144p / 240p / 360p / 480p / Звук` через свежий `yt-dlp` + `mpv`.
* **Софт для работы и быстрого веба**: **Lite Браузер (`netsurf-gtk` + локальный упроститель страниц без JS/рекламы, ~20 МБ ОЗУ)**, **Firefox ESR + `uBlock Origin`** (1 процесс, H.264, без веб-шрифтов и WebGL), **системный AdBlock в `/etc/hosts` (86 000+ доменов)**, **LibreOffice** (Writer, Calc, Impress на русском), **Geany**, **Neovim**, **tmux**, **git**, **Python 3**, **mpv**, **Audacious**, **Thunar**, **GParted**.
* **Ускорение под Intel Atom**: `mitigations=off`, **ZRAM 75% (`lz4`)**, `earlyoom`, `fstrim.timer` для SSD, отключены анимации GTK, композитор и тяжёлые фоновые таймеры.

### Сборка образа (Windows + WSL2 Ubuntu)

```powershell
# Первый запуск (установит зависимости в WSL2 и соберёт ISO):
.\build.ps1 -SetupDeps

# Повторная сборка после правок:
.\build.ps1

# Проверка в QEMU (32-bit, 2 ГБ ОЗУ):
.\test-qemu.ps1
```

Готовый гибридный ISO появится в `out/netbookos-0.1-eeepc-i386.iso`. Его можно скопировать на флешку с **Ventoy** или записать через **Rufus (MBR / BIOS)**. Логин/пароль Live-сессии: `netbook` / `netbook` (вход автоматический).

### Режим восстановления без потери данных

Если система перестала загружаться, сломался GRUB или вы хотите обновить установленную NetbookOS до новой сборки **без форматирования диска**:
1. Загрузитесь с флешки и выберите пункт **«4. NetbookOS Recovery (Keep Data)»** (или откройте ярлык *«Установить NetbookOS»* → переключатель **«Восстановление (сохранить данные)»**).
2. Выберите установленный раздел `ext4` (например, `/dev/sda1`) и нажмите **«Восстановить систему»**.
3. Установщик проверит файловую систему (`e2fsck`), переустановит системные файлы, ядро и починит загрузчик **GRUB**, при этом **полностью сохранит** `/home` (все файлы и настройки), учётные записи, `fstab` и сохранённые сети Wi-Fi.

---

<a id="english"></a>
## English

A fast, refined, **Linux Mint-inspired** operating system built specifically for 32-bit **Intel Atom / Celeron M netbooks (`i686`, 2 GB RAM, `1024×600` display)** such as the **Asus Eee PC**.

### Why We Built This

Classic netbooks like the **Asus Eee PC** still have great keyboards, compact form factors, SSDs, and Wi-Fi — yet modern software has left them behind:
* Most mainstream Linux distributions dropped 32-bit `i386/i686` support.
* Modern operating systems crawl on 1–2 GB of RAM and an in-order 1.6 GHz Atom CPU.
* Barebones minimal distros often look dated, lack out-of-the-box Wi-Fi firmware, an app store, an office suite, or a `1024×600`-friendly installer.

**NetbookOS** gives 32-bit Atom netbooks a real second life as a **sleek, responsive, everyday work desk** — for documents, coding, terminal/SSH, web browsing, and smooth YouTube playback — reproducibly built from this repository into a single bootable hybrid Live/Install ISO.

### Key Features

* **Base**: Minimal **Debian 12 Bookworm (`i386`)** with `linux-image-686` (non-PAE kernel for 100% Eee PC compatibility, full 2 GB RAM support).
* **Unified GTK3 Work Desk (`Arc-Dark` + `Papirus-Dark` + `#35b97d` Mint accents)**:
  * Compact `28 px` bottom panel tailored for `1024×600`, custom **NetbookOS** Start menu (*Whisker Menu*) with instant search and quick-launch icons.
  * Native battery & brightness popover (`xfce4-power-manager-plugins` + `brightnessctl` + native GTK3 `xrandr` fallback).
  * Out-of-the-box Wi-Fi (`NetworkManager`, `isc-dhcp-client`, `non-free-firmware` for Atheros, Ralink, Realtek, Broadcom, Intel) and `EN/RU` layout toggle (`Alt+Shift`).
* **Polished Boot Experience**:
  * Centered graphical **ISOLINUX (`vesamenu.c32`)** & themed **GRUB 2** bootloader.
  * Custom animated **Plymouth NetbookOS** boot splash instead of a blank/text screen.
  * 4 custom-generated `1024×600` wallpapers (*Aurora*, *Sunset*, *Emerald Hills*, *Midnight Horizon*).
* **Custom Native GTK3 Apps for `1024×600`**:
  * **Installer & Recovery Mode (`netbookos-install`)** — clean MBR/`ext4`/GRUB BIOS install plus **Data-Preserving Recovery Mode** (repairs OS, kernel, and GRUB without touching `/home`, settings, or saved Wi-Fi networks).
  * **NetbookOS Store (`netbookos-store`)** + **Synaptic** + **GDebi** (double-click `.deb` package installation, just like `.exe` on Windows).
  * **NetbookOS YouTube Player (`netbookos-youtube`)** — built-in search and smooth `144p / 240p / 360p / 480p / Audio` playback via latest `yt-dlp` + `mpv`.
* **Atom Performance & Fast Web Tuning**: `mitigations=off`, **ZRAM 75% (`lz4`)**, `earlyoom`, `fstrim.timer`, **system-wide `/etc/hosts` AdBlock (86k+ domains)**, **Firefox ESR + `uBlock Origin`** (1-process, H.264, no webfonts/WebGL), and **NetbookOS Lite Web (`netsurf-gtk` + local JS/ad-stripping reader proxy, ~20 MB RAM)**.

### Building from Source (Windows + WSL2 Ubuntu)

```powershell
# First build (installs WSL2 build tools and builds the ISO):
.\build.ps1 -SetupDeps

# Rebuild after edits:
.\build.ps1

# Test in QEMU (i386, 2 GB RAM):
.\test-qemu.ps1
```

Copy `out/netbookos-0.1-eeepc-i386.iso` onto a **Ventoy** USB drive or flash with **Rufus (MBR / BIOS)**. Live session auto-logs in as `netbook` (password: `netbook`).

### Data-Preserving Recovery Mode

If your installed system fails to boot, GRUB gets damaged, or you want to refresh NetbookOS to a newer build **without wiping your data**:
1. Boot from the USB drive and select **4. NetbookOS Recovery (Keep Data)** (or launch *Install NetbookOS* and switch to **Recovery (keep data)**).
2. Select your installed `ext4` partition (e.g., `/dev/sda1`) and click **Restore System**.
3. NetbookOS runs `e2fsck`, refreshes system files & kernel, and repairs **GRUB** while **fully preserving** `/home` (all personal files & app settings), user accounts, `fstab`, and saved Wi-Fi networks.

---

## Authors / Авторы

* **TrueImmortal82** — project creator, real-hardware Asus Eee PC (`i686`) testing, UX direction, and feature design.
* **Antigravity (Google DeepMind)** — co-author, build system architecture, native GTK3 apps, Plymouth/bootloader artwork, and Intel Atom performance tuning.
