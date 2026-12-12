# Song of Distress

[Русская версия](README_RU.md)

Song of Distress is an iconic cyberdeck mod for **Cyberpunk 2077: Phantom Liberty**. Built on a **Militech Canto Mk.6** core, it runs **Nythera** firmware and installs in the Operating System slot as a separate item.

<img src="icon.png" width="420" alt="The Nythera cyberdeck in a black case with red lighting" />

**Status:** PC prototype for Cyberpunk 2077 **2.31**. In-game testing is ongoing.

## Current build

| Feature | Value |
| --- | --- |
| Cyberdeck tier | 5++ |
| Base RAM | 18 |
| Quickhack slots | 10 free slots plus the built-in `Blackwall Gateway` |
| Overclock | Requires the standard Overclock perk |
| Cyberware RAM | Doubles permanent positive bonuses to maximum RAM from equipped implants |
| Low RAM | +270% quickhack upload speed when an upload starts below 5 RAM |
| Blackwall Gateway | A fatal hit refunds 90% of the RAM spent on that upload, rounded down |
| Double Script | 25% chance after a manually uploaded quickhack to apply a random compatible script installed in the deck to the same target. The extra script is free. Cooldown is 45 seconds. |
| Blackwall Contagion | After a Gateway kill, jumps up to five times within 15 m of the last victim. Each jump spends RAM. The 120-second cooldown starts on the first paid jump. |
| Emergency Synapse Burnout | An enemy hit that takes V from at least 25% health to below 25% instantly applies Tier 5 Synapse Burnout to the attacker for free. Cooldown is 55 seconds. |
| Emergency Memory Wipe | When an eligible enemy's detection rises above 50%, instantly applies Tier 4 Memory Wipe to that enemy for free. Cooldown is 125 seconds and starts on a successful cast. |
| Dead Man's Switch | After Second Heart revives V, triggers Kerenzikov and its normal cooldown, then sends a free Blackwall Gateway wave at hostile enemies fighting V within 75 m. Cooldown is 150 seconds and starts when the chain begins. |
| Presentation | Custom inventory icon and the subtitle label `Nythera «Song of Distress»` |

The RAM bonus applies while the deck is equipped. For example, a Tier 5++ Ex-Disk grants **+12 RAM** instead of **+6**. The deck's own 18 RAM, perks, penalties, and temporary effects follow normal game rules.

Each paid Blackwall Gateway jump uses its own RAM cost for the refund. Overclock health costs are excluded. Contagion stops if there is no eligible target or the next jump costs more RAM than is available, even during Overclock.

Blackwall Gateway is excluded from Double Script. An extra script cannot trigger Double Script again. The cooldown starts when the extra script is applied and carries over when you save and reload.

With Cyberware-EX, Song of Distress can absorb one other installed OS. The donor's passive effects apply once and its Sandevistan or Berserk mode keeps its original duration, recharge, and activation rules. A donor cyberdeck contributes its RAM, buffer, built-in quickhacks, and installed programs. Install programs into the slots on either deck to make them available to Song of Distress.

If several other OS implants are installed, the first occupied slot besides Song of Distress is the donor. The donor stays equipped and counts toward cyberware capacity. Removing or replacing it updates the absorbed effects.

## Installation

You need **Cyberpunk 2077 2.31**, **Phantom Liberty**, and versions of [RED4ext](https://github.com/WopsS/RED4ext/releases), [TweakXL](https://github.com/psiberx/cp2077-tweak-xl/releases), [ArchiveXL](https://github.com/psiberx/cp2077-archive-xl/releases), and [redscript](https://github.com/jac3km4/redscript/releases) that support 2.31. Viktor Vektor sells the deck through the normal ripperdoc interface. [Cyber Engine Tweaks (CET)](https://github.com/maximegmd/CyberEngineTweaks/releases) can also grant it through the console.

1. Close the game.
2. Copy the `archive` and `r6` folders into the game directory and merge them with the existing folders.
3. Start the game, load a save, and buy **Song of Distress** from Viktor Vektor. Alternatively, use the CET console:

   ```lua
   Game.AddToInventory("Items.SongOfDistress", 1)
   ```

4. Visit a ripperdoc and install **Song of Distress** in the Operating System slot.

## Source files

- [TweakXL records](r6/tweaks/SongOfDistress) define the deck and its attachment slots.
- [redscript files](r6/scripts/SongOfDistress) handle slots, RAM, and subtitles.
- [WolvenKit assets](assets/wolvenkit) contain the icons, atlas, and localization. The packed archive is in [archive/pc/mod](archive/pc/mod).

WolvenKit is used to edit and build these assets. The packed archive is ready to install.

## Specification

[English](docs/SPECS.md) · [Русский](docs/SPECS_RU.md) · [O‘zbekcha](docs/SPECS_UZ.md)

[Development context](docs/CONTEXT.md) records the latest build and open playtests.

## License

[MIT](LICENSE)
