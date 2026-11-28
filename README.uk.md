# Noctalia на двох ноутбуках з NixOS

[English guide](README.md)

| Профіль | Ноутбук |
| --- | --- |
| `ice-lake` | Intel Core i5-1035G4 |
| `lavender` | ASUS Vivobook S 15 S5506MA, Intel Core Ultra 5 125H |

## Швидке встановлення на i5

1. Завантаж [графічний ISO NixOS для 64-бітних Intel/AMD](https://nixos.org/download/). Завантаж ноутбук із флешки в режимі **UEFI** та вибери **No desktop** у майстрі. Створи користувача з паролем, перезавантажся у встановлену NixOS і увійди в текстовій консолі. Перед встановленням переглянь примітки про диск і мережу нижче.
2. На цільовому ноутбуці клонуй репозиторій і підготуй його профіль. Для i5 використовуй `ice-lake`, для Vivobook — `lavender`.

   ```sh
   nix-shell -p git --run 'git clone https://github.com/vapenyk/nix.git ~/nix'
   cd ~/nix
   host=ice-lake
   cp --update=none /etc/nixos/hardware-configuration.nix "hosts/$host/"
   cp --update=none hosts/local.example.nix "hosts/$host/local.nix"
   grep -n 'stateVersion\|users.users' /etc/nixos/configuration.nix
   nano "hosts/$host/local.nix"
   ```

   У `local.nix` заміни `YOUR_USERNAME` своїм логіном і перенеси точне значення `system.stateVersion` з `/etc/nixos/configuration.nix`. Кожному ноутбуку потрібен власний файл обладнання.

3. Збери конфіг і підготуй нове покоління для наступного завантаження. Друга команда виконається лише після успішної збірки.

   ```sh
   sudo env NIX_CONFIG='experimental-features = nix-command flakes' nixos-rebuild build --flake "path:$PWD#$host" &&
   sudo env NIX_CONFIG='experimental-features = nix-command flakes' nixos-rebuild boot --flake "path:$PWD#$host"
   ```

4. Перезавантажся лише після успішного завершення попереднього кроку.

   ```sh
   sudo reboot
   ```

   `nix-shell` тимчасово надає Git для клонування на щойно встановленій системі. Префікс `path:` дає Nix доступ до двох файлів цього ноутбука, які Git ігнорує.

## Після входу

Вибери **Umbriel** у Noctalia Greeter. **Super+Enter** відкриває Kitty. У терміналі перевір звук і контейнери та додай Flathub:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

## Диск, мережа та відновлення

- Зроби резервну копію файлів і перевір цільовий диск перед зміною розділів. Цей конфіг використовує **systemd-boot** з EFI-розділом у `/boot` та вимкненим Secure Boot. Після першого входу перевір точку монтування командою `findmnt /boot`. Якщо EFI-розділ змонтовано деінде, адаптуй параметри завантаження перед збіркою.
- Перед клонуванням і збіркою перевір, чи є інтернет у встановленій системі. Якщо підключаєшся до Wi-Fi через NetworkManager, запусти `nmtui` у текстовій консолі.
- За потреби перенеси з конфігу встановленої системи нестандартні налаштування UID, шифрування, точок монтування, розкладки та завантаження.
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

`wl-copy` і `wl-paste` входять до пакета `wl-clipboard`, який уже є в `environment.systemPackages` у [modules/base.nix](modules/base.nix). Додавай інші пакети з Nixpkgs у цей список для обох ноутбуків або в `environment.systemPackages` у `local.nix` для одного. Застосуй зміну з папки проєкту командою `sudo nixos-rebuild switch --flake "path:$PWD#$host"`, задавши `host` як вище.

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
