# Asterhall Circuits

**English** | [Français](README.fr.md)

Compact logic gates, sensors, a timer button and an infinite generator for your No Man's Sky bases. Wire them like the game's own switches.

![The blocks](docs/blocks.webp)

## The blocks

They are with the electrical parts in the build menu, named in your game's language.

| Block | What it does |
| --- | --- |
| AND Block (2, 3 or 4 inputs) | Power flows only when every control is powered. |
| NOR Block (2 or 4 inputs) | Power flows only when no control is powered. |
| A WITHOUT B Block | Power flows only when A is powered and B is not. |
| Presence Sensor | Power flows when a player on foot is within 15 metres. |
| Automatic Door Sensor | Cuts the power, so the door opens, when a player on foot is within 3 metres. |
| Daylight Sensor | Gives a weak current during the day. Connect it to a control. |
| Storm Sensor | Power flows during storms. |
| Blinker | One second on, one second off. |
| Timer Button | One press lets the power flow for 30 seconds. |
| Infinite Generator | Powers the whole base, with no fuel and no sunlight. |

**Keep the mod as long as your bases use its blocks.** Without it, they may disappear.

## Installation

**[Download the latest version](https://github.com/asterhall-nms/asterhall-circuits/releases/latest)**, then choose **one** method:

- **With Vortex:** drag `Asterhall-Circuits.zip` into the Mods page, then install, enable and deploy.
- **By hand:** open the zip and copy the `Asterhall Circuits` folder into `No Man's Sky\GAMEDATA\MODS`. Create the `MODS` folder if it does not exist.

Close the game first, and keep a copy of your save.

## Load it first

If you also use a mod that adds a lot of building parts, the game can run out of room for wire sockets: the blocks then appear without sockets. Loading Asterhall Circuits first fixes this. Pick one way:

- **With [Startuner](https://github.com/clement669/nms-mod-config-menu)** (free, optional): install the mod, start the game once up to the menu, close it, then open Startuner. It puts the mod first by itself, and lets you change the ranges and delays.
- **With `Asterhall-Circuits-Load-first.zip`**, from the same download page: extract it, close the game and double-click the .bat file. It makes a backup and can undo its change.

If you only use small mods, you probably have nothing to do.

## Good to know

- Confirmed in game: the AND and NOR blocks, their sockets, and the Automatic Door Sensor. Not fully confirmed yet: the other blocks, the settings, the translated names, and multiplayer.
- A game update may require a new version of the mod.
- Next to a very large building mod, a few of that mod's parts may lose their snapping points.
- The translations have not been checked by native speakers, except French. Corrections are welcome in the Issues page.

## Check your download (optional)

Each version carries a GitHub attestation: a proof that the file was made by GitHub from this page, and not changed since. It says where the file comes from, not that it is free of flaws. With [GitHub CLI](https://cli.github.com) installed:

```
gh attestation verify Asterhall-Circuits.zip --repo asterhall-nms/asterhall-circuits
```

## License

By Clément Gagnot. Free to use, change and share for any noncommercial purpose, under the [PolyForm Noncommercial 1.0.0](LICENSE.md) license. Many files are adapted from the game: those models and data belong to Hello Games. No Man's Sky belongs to Hello Games, which is not affiliated with this mod.
