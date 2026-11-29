# Noctalia на двох ноутбуках з NixOS

[English guide](README.md)

| Профіль | Ноутбук |
| --- | --- |
| `lavender-mist` | Intel Core i5-1035G4 |
| `lavender` | ASUS Vivobook S 15 S5506MA, Intel Core Ultra 5 125H |

## Встановлення на чисту NixOS

1. Завантаж [графічний інсталятор NixOS](https://nixos.org/download/) у режимі **UEFI**. Вибери **No desktop**, створи користувача, перезавантажся та увійди в текстовій консолі.
2. На Vivobook виконай команду нижче. Для i5 заміни останній аргумент на `lavender-mist`.

   ```sh
   nix-shell -p git --run 'git clone https://github.com/vapenyk/nix.git ~/nix && bash ~/nix/scripts/bootstrap.sh lavender'
   ```

   Скрипт копіює конфіг обладнання цього ноутбука, записує дані користувача в `hosts/<host>/local.nix` і готує нове покоління. Якщо не вдається прочитати встановлене значення `system.stateVersion`, скрипт попросить ввести його. Якщо збірка після клонування не вдалася, повтори `bash ~/nix/scripts/bootstrap.sh lavender`. Наявні локальні файли зберігаються.
3. Після успішного завершення скрипту виконай `sudo reboot`.

## Після входу

Після входу в **Umbriel** відкрий Kitty через меню програм або скористайся текстовою консоллю. Виконай команди від свого користувача:

```sh
cd ~/nix
./dotfiles/dots apply
just home
```

Якщо Home Manager повідомить про конфлікт, перевір `nix profile list` і видали вказані дублікати перед повторною спробою. Логіни на ноутбуках можуть відрізнятися, а список пакетів у [home.nix](home.nix) спільний. Робочий стіл запускає `xdg-user-dirs-update` на початку сеансу.

Група `link` створює посилання на конфіг Umbriel у `~/.config`. Група `copy` копіює початкові налаштування дисплеїв Umbriel, mpv, imv і WirePlumber. Щоб переглянути зміни, виконай `./dotfiles/dots check`. Вийди із сеансу й увійди знову, щоб підхопити нові налаштування.

У системі встановлено `rbw`. NixOS вмикає підтримку Flatpak, а Home Manager через `nix-flatpak` керує користувацькими застосунками зі списку в `home.nix`.

Chromium бере прапорці з `commandLineArgs` у `modules/base.nix`. Якщо ти редагував `~/.config/chromium-flags.conf`, перенеси сюди свої прапорці й додай потрібні функції до наявного списку `--enable-features`.

Підказку з комбінаціями клавіш при вході вимкнено.

Налаштування дисплеїв кожного ноутбука зберігаються в `~/.config/umbriel/outputs.toml`. Щоб редагувати їх із Noctalia, додай `home.umbrielDisplays = true;` до `hosts/<host>/default.nix`, виконай `just home`, а потім додай віджет Umbriel Displays на панель або відкрий налаштування командою `noctalia msg panel-toggle prponkshe/umbriel-displays:panel`.

### Повсякденні команди

Запускай їх із `~/nix`. Профіль визначається за іменем ноутбука.

| Команда | Дія |
| --- | --- |
| `just` | Показати доступні команди. |
| `just build` | Зібрати системну конфігурацію для перевірки. |
| `just switch` | Застосувати системну конфігурацію. |
| `just update` | Оновити ревізію Nixpkgs у `flake.lock`. |
| `just boot` | Підготувати систему до наступного завантаження. |
| `just home` | Застосувати пакети користувача без `sudo`. |

У терміналі перевір роботу компонентів робочого столу:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
```

## Диск, мережа та відновлення

- Зроби резервну копію файлів і перевір цільовий диск перед зміною розділів. Цей конфіг використовує **systemd-boot** з EFI-розділом у `/boot` та вимкненим Secure Boot. Після першого входу перевір точку монтування командою `findmnt /boot`. Якщо EFI-розділ змонтовано деінде, адаптуй параметри завантаження перед збіркою.
- Перед клонуванням і збіркою перевір, чи є інтернет у встановленій системі. Якщо підключаєшся до Wi-Fi через NetworkManager, запусти `nmtui` у текстовій консолі.
- За потреби перенеси з конфігу встановленої системи додаткові групи користувача, налаштування шифрування, точок монтування, розкладки та завантаження.
- Якщо екран входу або робочий стіл не запускається, затисни **Space** під час завантаження та вибери попереднє покоління в systemd-boot. **Ctrl+Alt+F3** відкриває текстову консоль.

## Що встановлюють обидва профілі

Спільний стек включає Umbriel, Noctalia Shell і Greeter, Luciole, портал Umbriel для демонстрації екрана, PipeWire з WirePlumber, Flatpak і Distrobox з Podman. Для графіки використовуються штатні драйвери Intel і Mesa, для відео є Intel VA-API. `dots` створює посилання на [конфіг Umbriel](dotfiles/link/.config/umbriel/config.toml) у `~/.config/umbriel/config.toml`. У ньому ввімкнено натискання дотиком і додано **Super+E** для Luciole. Luciole відкриває папки й показує діалоги відкриття та збереження у програмах, які використовують портал. Запасний варіант для діалогів — GTK. Клони репозиторіїв переносити не треба.

## Графіка та Ollama на Vivobook

Профіль `lavender` вибирає драйвер `xe` для графіки Intel з PCI ID `7d55`. Він також запускає `ollama-vulkan` під час завантаження на `127.0.0.1:11434` з підтримкою інтегрованої графіки та довжиною контексту 32560 токенів за замовчуванням. Моделі завантажуй окремо командою `ollama pull <model>`. [Профіль Vivobook](hosts/lavender/default.nix) підключає [модуль Ollama](modules/ai.nix).

## Ігри та віртуальні машини

Профіль `lavender` підключає [ігровий модуль](modules/gaming.nix) зі Steam, Gamescope і MangoHud та [модуль віртуалізації](modules/virtualization.nix) із vm-curator і QEMU. У майстрі віртуальної машини вибери User/SLIRP або Passt. Профіль Windows 11 вмикає UEFI та використовує swtpm для TPM 2.0. Для режиму SPICE-app використовується virt-viewer.

## Браузери та консольні утиліти

Firefox, ripgrep (`rg`) та `jq` встановлюються як системні пакети на обох ноутбуках.

`just home` додає Flathub для твого користувача та встановлює Zen, Vesktop, Bazaar, Gear Lever, Telegram Desktop і Warehouse.

Для Helium завантаж x86_64 AppImage з [офіційних релізів Helium для Linux](https://github.com/imputnet/helium-linux/releases). Зроби файл виконуваним командою `chmod +x ./helium-*-x86_64.AppImage` і відкрий його в Luciole. Підтримка AppImage ввімкнена в обох профілях. Щоб оновити Helium, заміни файл новою версією.

`wl-copy` і `wl-paste` входять до пакета `wl-clipboard`, який уже є в `environment.systemPackages` у [modules/base.nix](modules/base.nix). Додавай спільні пакети до [modules/base.nix](modules/base.nix), пакети одного ноутбука до `nixos.environment.systemPackages` у його `default.nix`, а пакети користувача до [home.nix](home.nix). Застосуй зміни через `just switch` або `just home` відповідно.

## Homebrew

Brew працює в Ubuntu через Distrobox зі стандартним шляхом Linuxbrew. Виконай один раз від свого користувача:

```sh
distrobox create --name brewbox --image docker.io/library/ubuntu:24.04
distrobox enter brewbox
sudo apt-get update
sudo apt-get install -y build-essential procps curl file git ca-certificates
curl -fsSLo /tmp/homebrew-install.sh https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
bash /tmp/homebrew-install.sh
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
brew --version
exit
```

Для запуску з NixOS використовуй `distrobox enter brewbox -- /home/linuxbrew/.linuxbrew/bin/brew list`. Для роботи з установленими командами увійди через `distrobox enter brewbox` і знову виконай `eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"`. [Документація Homebrew для Linux](https://docs.brew.sh/Homebrew-on-Linux).

## Оновлення

Noctalia, Umbriel і Luciole відстежують свої гілки `cachix`. Точні ревізії зафіксовані у `flake.lock`. Щоб оновити лише ці три компоненти, виконай `nix flake update noctalia umbriel luciole` і перевір збірку перед підготовкою нового покоління. Greeter береться із зафіксованого Nixpkgs. Перенось файл блокування разом із конфігом.

Виконай `just update && just switch`, щоб оновити Nixpkgs із `nixos-26.11` і відразу застосувати нове покоління системи. Команда `just update && just boot` підготує його до наступного перезавантаження. `just home` оновить пакети Home Manager із тієї ж ревізії. Для оновлення другого ноутбука до цієї ревізії закоміть і відправ `flake.lock`, потім завантаж зміни на другому ноутбуці й виконай `just switch`.

### Зміна URL або ключа підпису Cachix

Звичайні збірки використовують URL кешу й публічний ключ зі встановленої системи. Якщо Noctalia змінить URL Cachix або ключ підпису, онови відповідні значення у [modules/nix-settings.nix](modules/nix-settings.nix). Потім виконай на кожному ноутбуці один раз:

```sh
NIX_BOOTSTRAP_CACHE=1 just switch
```

Для цієї збірки будуть використані оновлені налаштування кешу під час збірки від root. Після перемикання демон Nix використовуватиме оновлені системні налаштування, і можна знову запускати звичайний `just switch`.
