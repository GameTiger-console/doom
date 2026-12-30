# Doom for GameTiger

This is [rp2040-doom](https://github.com/kilograham/rp2040-doom) by Graham Sanderson, changed for the display, the sound and the keys of GameTiger. It is a program of its own: the firmware copies it from the microSD card to the flash and starts it.

## Playing

Copy `doom.tiger` from the [latest release](https://github.com/GameTiger-console/doom/releases/latest) to the folder `apps` on the microSD card, and choose *Doom* on the home screen, where it appears with its icon. It needs a firmware newer than GameTiger v0.8.0. The first start takes a while, as the console copies the file. It stays in the flash until you play a Game Boy, NES or other game from the card.

| Key | In the game | In menus |
|---|---|---|
| Arrows | Walk and turn | Move |
| A | Shoot | Choose, yes |
| B | Open doors and use switches | Back, no |
| B + arrows | Run and step aside | |
| Select | Next weapon | |
| Select + Left / Right | Previous or next weapon | |
| Select + B | Map | |
| Start | Menu | Close the menu |
| Hold Select | Back to the GameTiger menu | |

Saved games stay in the flash of the console, in a part that nothing else uses. They get their name from the level and your health.

## Building

Doom uses the [GameTiger SDK](https://github.com/GameTiger-console/sdk), in the submodule `sdk`: the board, the pins and `applink.h`, the linker script for the slot of the program, and `tools/pack.py`, which makes `doom.tiger` with the entry for the home screen in `app.json`: the name, the keys and the icons in `assets`. The firmware has nothing of Doom. It needs what the firmware of [GameTiger](https://github.com/codetiger/GameTiger) needs, see its [Developer Guide](https://github.com/codetiger/GameTiger/blob/main/docs/dev_guide.md).

```sh
git clone --recurse-submodules https://github.com/GameTiger-console/doom   # Or in a clone: git submodule update --init sdk
export PICO_SDK_PATH=/path/to/pico-sdk
doom/build.sh
```

The result is `build/doom.tiger`. GameTiger also has this repository as its submodule `apps/doom`, where `git submodule update --init --recursive apps/doom` and `apps/doom/build.sh` do the same. GitHub Actions checks that Doom builds, for every push to `main` and every pull request. Pushing a tag such as `v1.0.0` also publishes a release with `doom.tiger`, and all of its source in `doom-source.tar.gz`. The script downloads the versions of rp2040-doom and pico-extras that belong to this port, and applies `rp2040-doom.patch`. The code for the console is in the folder `gametiger`:

- `gt_lcd.c` sends the picture. Doom has 200 lines, so every fifth one is shown twice.
- `gt_audio.c` plays the sound with the PWM, in the same way as the firmware.
- `gt_input.c` translates the keys, sets the clock and returns to the firmware.

To change more of rp2040-doom, edit `build/rp2040-doom`, and write the result of `git diff` there to `rp2040-doom.patch`. Building again starts from the patch.

How the firmware starts such a program is described in the [Developer Guide of GameTiger](https://github.com/codetiger/GameTiger/blob/main/docs/dev_guide.md#separate-programs).

## License

Everything in this repository is under the GNU General Public License, version 2, see [COPYING.md](COPYING.md), except the submodule `sdk`, which is MIT and has its own list of licenses. It is not part of the firmware, which has another license. Who passes on `doom.tiger` also has to offer the source code: this repository and the versions that `build.sh` downloads.

`doom.tiger` contains the levels, pictures and sounds of the shareware version of Doom, © 1993 id Software, in the form that comes with rp2040-doom. They are not under the GPL, but under the terms of that shareware version.
