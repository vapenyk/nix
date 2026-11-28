# Noctalia на двох ноутбуках з NixOS

[English guide](README.md)

| Профіль | Ноутбук |
| --- | --- |
| `ice-lake` | Intel Core i5-1035G4 |
| `lavender` | ASUS Vivobook S 15 S5506MA, Intel Core Ultra 5 125H |

Спільний стек включає Umbriel, Noctalia Shell і Greeter, Luciole, портал Umbriel для демонстрації екрана, PipeWire з WirePlumber, Flatpak і Distrobox з Podman. Для графіки використовуються штатні драйвери Intel і Mesa, для відео є Intel VA-API. Спільний [конфіг Umbriel](config/umbriel.toml) встановлюється в `/etc/xdg/umbriel/config.toml`. У ньому ввімкнено натискання дотиком і додано **Super+E** для Luciole. Luciole відкриває папки й показує діалоги відкриття та збереження у програмах, які використовують портал. Запасний варіант для діалогів — GTK. Клони репозиторіїв переносити не треба.

## Спочатку встанови на i5

1. Встанови мінімальну NixOS у режимі **UEFI**, зі **systemd-boot** та EFI-розділом у **`/boot`**. Для цієї схеми вимкни Secure Boot. Створи користувача з паролем та увімкни NetworkManager. Перш ніж змінювати розділи, перевір диск і зроби резервну копію файлів. Після першого завантаження перевір інтернет і точку монтування через `findmnt /boot`.
2. Скопіюй усю папку на ноутбук у `~/nix` і виконай команди **на встановленій NixOS**. Для другого запуску на Vivobook заміни `host=ice-lake` на `host=lavender`. Кожному ноутбуку потрібен власний файл обладнання.

   ```sh
   cd ~/nix
   host=ice-lake
   cp /etc/nixos/hardware-configuration.nix "hosts/$host/"
   cp hosts/local.example.nix "hosts/$host/local.nix"
   grep -n 'stateVersion\|users.users' /etc/nixos/configuration.nix
   nano "hosts/$host/local.nix"
   ```

   У `local.nix` заміни `YOUR_USERNAME` своїм логіном і перенеси точне значення `system.stateVersion` зі встановленої системи. Якщо маєш нестандартне шифрування, UID, точки монтування, розкладку або параметри завантаження, перенеси їх зі старого конфігу. Якщо EFI-розділ змонтовано не у `/boot`, спочатку адаптуй параметри завантаження.

3. Спочатку збери конфіг. Якщо збірка успішна, підготуй нове покоління і перезавантажся.

   ```sh
   sudo nixos-rebuild build --flake "path:$PWD#$host"
   sudo nixos-rebuild boot --flake "path:$PWD#$host"
   sudo reboot
   ```

   Якщо система просить увімкнути flakes, додай `--extra-experimental-features 'nix-command flakes'` одразу після `nixos-rebuild` в обох командах. Якщо сесія не стартує, затисни **Space** під час завантаження і вибери попереднє покоління в systemd-boot. **Ctrl+Alt+F3** відкриває текстову консоль.

## Після входу

Вибери **Umbriel** у Noctalia Greeter. **Super+Enter** відкриває Kitty. У терміналі перевір звук і контейнери та додай Flathub:

```sh
systemctl --user status noctalia pipewire wireplumber
wpctl status
podman info
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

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

Для оновлення зміни потрібні ревізії у `flake.nix`, онови `flake.lock` та перевір збірку перед завантаженням нового покоління. Перенось файл блокування разом із конфігом.
