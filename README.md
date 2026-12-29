# Transmog Keep Unlocks

A Project Zomboid add-on for [Simple Transmog](https://steamcommunity.com/sharedfiles/filedetails/?id=3781093115) that keeps your unlocked looks and saved outfits when your character dies.

It needs Build 42.23.0 or later and Simple Transmog, which the in-game mod list calls Pioneer - Transmog.

![The Transmog window on a new character, with the looks unlocked by the previous one](docs/images/workshop/next-character.png)

## What carries over

Your next character in the same world gets every look you had unlocked and your five saved outfits. Their clothes keep their normal look until you pick one in the Transmog window or load a saved outfit.

Each player has their own list, and each world or server keeps its own.

## Installation

Subscribe to [Transmog Keep Unlocks](https://steamcommunity.com/sharedfiles/filedetails/?id=3865782313) and Simple Transmog on the Steam Workshop, then enable both in the game's Mods menu.

To install from this repository instead, copy `Contents/mods/TransmogKeepUnlocks` into the `Zomboid/mods` folder in your user folder. Don't keep that copy alongside a Workshop subscription, because the two clash.

On a server, the server and every player need both mods. Add these to the server's `.ini` file:

- `Mods`: `SurvivorTransmog` and `TransmogKeepUnlocks`
- `WorkshopItems`: `3781093115` and `3865782313`

## Adding or removing it mid-save

You can add it to an existing save. It keeps the looks your current character has unlocked, but can't bring back looks from characters who died before you added it.

You can also remove it from a save. Your living character keeps their looks, and a death empties the list again.

## How it works

Simple Transmog stores unlocked looks in the character's mod data. This add-on copies the looks and saved outfits into the world's mod data every in-game minute and when a character dies. It copies them back when you create a new character. In multiplayer, the server holds the copies, one for each username.

It doesn't change any of Simple Transmog's files.

## Building from source

The mod is plain Lua and needs no build step.

To remake the preview and Workshop images, install Python with Pillow, then run this with the path to a [GlobalTemplates](https://github.com/kylosu/GlobalTemplates) checkout:

```
python tools/make-workshop-images.py --templates <GlobalTemplates>
```

The script reads its captures from `docs/images/workshop/source`. The `page-shots` batch in `DevTests` takes new ones.

## Credits

Encóy made Simple Transmog. Please report problems with this add-on here, not to them.

## License

Released under the **GNU General Public License v3.0**. See [`LICENSE`](LICENSE) for the complete terms.

Commercial use is allowed. Distributed modified versions must remain under GPLv3 and make corresponding source available as required by the license.

## Links

Support me on Ko-fi.

[![Support me on Ko-fi](https://img.shields.io/badge/Support_me_on_Ko--fi-72a4f2?style=for-the-badge&logo=kofi&logoColor=white)](https://ko-fi.com/I7L525WMJ6)
[![GitHub Repository](https://img.shields.io/badge/GitHub-Repository-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/kylosu/Transmog-Keep-Unlocks)
