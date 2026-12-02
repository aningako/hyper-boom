# hyper-boom 💥

typing explosions for [Hyper](https://hyper.is). every key you press throws sparks out of the cursor.

- rainbow sparks by default, type `wow` to switch to green (and back)
- type `shake` to turn screen shake on/off (it's off by default)
- type `boom` to turn the sparks off when you need some peace (type it again to bring them back)
- no dependencies, works with bash / zsh / fish / powershell / cmd

## install (windows)

open powershell and paste:

```powershell
irm https://github.com/aningako/hyper-boom/releases/latest/download/install.ps1 | iex
```

it installs Hyper if you don't have it yet, drops the plugin in and turns it on in your `.hyper.js` (your old one gets saved as `.hyper.js.bak`). then close Hyper completely and open it again.

## install (linux / mac)

open a terminal and paste:

```bash
curl -fsSL https://github.com/aningako/hyper-boom/releases/latest/download/install.sh | bash
```

same deal: installs Hyper if it's missing (.deb on debian/ubuntu/kali, .rpm on fedora/opensuse, AppImage anywhere else, brew on mac), drops the plugin in and turns it on. config ends up in `~/.hyper.js` (or `$XDG_CONFIG_HOME/hyper/.hyper.js` if you set that).

## install (manual)

1. copy `index.js` and `package.json` into `~/.hyper_plugins/local/hyper-boom/`
   (windows: `%APPDATA%\Hyper\.hyper_plugins\local\hyper-boom\`)
2. in `.hyper.js` add:
   ```js
   localPlugins: ['hyper-boom'],
   ```
3. restart Hyper

if you have `hyperpower` on, remove it or you'll get double sparks.

## tweak it

the numbers at the top of `index.js`: `howMany` (sparks per key), `GRAVITY`, `FADE`, and the `GREEN` / `RAINBOW` colors.

## remove

take `'hyper-boom'` out of `localPlugins`, delete the plugin folder, restart Hyper.

---

made by aning
