# hyper-boom 💥

typing explosions for [Hyper](https://hyper.is). every key you press throws sparks out of the cursor.

- rainbow sparks by default, type `wow` to switch to green (and back)
- type `shake` to turn screen shake on/off (it's off by default)
- no dependencies, works with bash / zsh / fish / powershell / cmd

## install (windows)

open powershell and paste:

```powershell
irm https://raw.githubusercontent.com/aningako/hyper-boom/main/install.ps1 | iex
```

it installs Hyper if you don't have it yet, drops the plugin in and turns it on in your `.hyper.js` (your old one gets saved as `.hyper.js.bak`). then close Hyper completely and open it again.

## install (manual / mac / linux)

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
