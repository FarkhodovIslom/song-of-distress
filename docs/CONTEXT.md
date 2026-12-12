# Song of Distress development context

The mod targets Cyberpunk 2077 2.31 on PC with Phantom Liberty. Its item record is `Items.SongOfDistress`. The current build is a prototype awaiting gameplay checks before publication on Nexus Mods. See the [English specification](SPECS.md), [Russian specification](SPECS_RU.md), and [Uzbek specification](SPECS_UZ.md) for gameplay values.

## Current build

- The deck provides 18 base RAM before bonuses. `d0312e4` removes the redundant Second Heart readiness check after the game has entered the resurrection state. Dead Man’s Switch still requires in-game verification.
- `f180806` fixes the packed resource paths and restores the 1080p icon texture. The archive includes both `en-us` and `ru-ru` descriptions, the atlas, and both icon textures under `song_of_distress/`. ArchiveXL resolves the localized item description through `SongOfDistress_Description`.

## Files to start with

- [Deck records](../r6/tweaks/SongOfDistress/Deck.yaml) define the item and its base RAM. Other records in that folder define slots and cooldowns.
- [WolvenKit sources](../assets/wolvenkit) contain the description text, textures, and atlas. Pack from the directory above `song_of_distress` so the archive preserves the resource paths in the [ArchiveXL configuration](../archive/pc/mod/SongOfDistress.archive.xl).

## Validation and release

- Viktor Vektor sells the deck via his normal cyberware stock using the inherited vendor pricing. The vendor script also populates already visited shops. Verify appearance, price, and purchase in game.
- The user confirmed the original 2× RAM bonus from qualifying implants in game.
- The OS absorption experiment was withdrawn after repeated save-load crashes. The previously failing autosave loaded with the absorption hooks and active deck override disabled.
- Gameplay checks still open include the updated tooltip and icon. Dead Man’s Switch still needs a recorded in-game check of the Second Heart → Kerenzikov → Gateway sequence, the 75 m radius, and the 150 s cooldown.
- The separate bonus to cyberware capacity listed in the specifications is a planned balance change. The current build has no custom capacity bonus for Song of Distress.
