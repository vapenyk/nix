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

### Перейменування вже встановленої системи на i5

Якщо поточна система ще називається `ice-lake`, новий профіль має назву `lavender-mist`. Збережи конфіг обладнання та дані користувача цього ноутбука в `hosts/lavender-mist/`. Якщо твій `local.nix` має старий формат модуля, скористайся [локальним шаблоном](hosts/local.example.nix). Підготуй нове покоління та перезавантажся після успіху.

```sh
bash ~/nix/scripts/nixos.sh boot lavender-mist && sudo reboot
```

## Після входу

Вибери **Umbriel** у Noctalia Greeter та відкрий Kitty через **Super+Enter**. Активуй пакети користувача для цього ноутбука:

```sh
cd ~/nix
just home
```

Якщо Home Manager повідомить про конфлікт, перевір `nix profile list` і видали вказані дублікати перед повторною спробою. Логіни на ноутбуках можуть відрізнятися, а список пакетів у [home.nix](home.nix) спільний. Особистими дотфайлами керуй окремо. Робочий стіл запускає `xdg-user-dirs-update` на початку сеансу.

### Повсякденні команди

Запускай їх із `~/nix`. Профіль визначається за іменем ноутбука. Під час переходу можна вказати його явно, наприклад `just boot lavender-mist`.

| Команда | Дія |
| --- | --- |
| `just` | Показати доступні команди. |
| `just build` | Зібрати системну конфігурацію для перевірки. |
| `just switch` | Застосувати системну конфігурацію. |
| `just boot` | Підготувати систему до наступного завантаження. |
| `just home` | Застосувати пакети користувача без `sudo`. |

У терміналі перевір роботу компонентів робочого столу:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

## Диск, мережа та відновлення

- Зроби резервну копію файлів і перевір цільовий диск перед зміною розділів. Цей конфіг використовує **systemd-boot** з EFI-розділом у `/boot` та вимкненим Secure Boot. Після першого входу перевір точку монтування командою `findmnt /boot`. Якщо EFI-розділ змонтовано деінде, адаптуй параметри завантаження перед збіркою.
- Перед клонуванням і збіркою перевір, чи є інтернет у встановленій системі. Якщо підключаєшся до Wi-Fi через NetworkManager, запусти `nmtui` у текстовій консолі.
- За потреби перенеси з конфігу встановленої системи додаткові групи користувача, налаштування шифрування, точок монтування, розкладки та завантаження.
- Якщо екран входу або робочий стіл не запускається, затисни **Space** під час завантаження та вибери попереднє покоління в systemd-boot. **Ctrl+Alt+F3** відкриває текстову консоль.

## Що встановлюють обидва профілі

Спільний стек включає Umbriel, Noctalia Shell і Greeter, Luciole, портал Umbriel для демонстрації екрана, PipeWire з WirePlumber, Flatpak і Distrobox з Podman. Для графіки використовуються штатні драйвери Intel і Mesa, для відео є Intel VA-API. Спільний [конфіг Umbriel](config/umbriel.toml) встановлюється в `/etc/xdg/umbriel/config.toml`. У ньому ввімкнено натискання дотиком і додано **Super+E** для Luciole. Luciole відкриває папки й показує діалоги відкриття та збереження у програмах, які використовують портал. Запасний варіант для діалогів — GTK. Клони репозиторіїв переносити не треба.

## Браузери та консольні утиліти

Firefox, ripgrep (`rg`) та `jq` встановлюються як системні пакети на обох ноутбуках.

Після додавання Flathub встанови Zen:

```sh
flatpak install --user flathub app.zen_browser.zen
```

Для Helium завантаж x86_64 AppImage з [офіційних релізів Helium для Linux](https://github.com/imputnet/helium-linux/releases). Зроби файл виконуваним командою `chmod +x ./helium-*-x86_64.AppImage` і відкрий його в Luciole. Підтримка AppImage ввімкнена в обох профілях. Щоб оновити Helium, заміни файл новою версією.

`wl-copy` і `wl-paste` входять до пакета `wl-clipboard`, який уже є в `environment.systemPackages` у [modules/base.nix](modules/base.nix). Додавай спільні пакети до [modules/base.nix](modules/base.nix), пакети одного ноутбука до `nixos.environment.systemPackages` у його `local.nix`, а пакети користувача до [home.nix](home.nix). Застосуй зміни через `just switch` або `just home` відповідно.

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

Для оновлення зміни потрібні ревізії у `flake.nix`, онови `flake.lock` та перевір збірку перед завантаженням нового покоління. Перенось файл блокування разом із конфігом.
