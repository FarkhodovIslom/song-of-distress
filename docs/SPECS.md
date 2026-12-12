# Song of Distress — Characteristic Specification

- **In-game name:** `Song of Distress`
- **Firmware header (lore):** `Nythera`
- **Slot:** Operating System (OS)
- **Cyberdeck core:** `Militech Canto Mk.6`
- **Status:** implemented features and planned balance changes

## Base Parameters

| Parameter | Value | Note |
| --- | --- | --- |
| Overclock | Yes | Inherited from the core |
| Base RAM | 18 | Excludes implants and perks |
| Script slots | 10 | Excludes the built-in script |
| Built-in script | `Blackwall Gateway` | Blackwall AI |
| RAM scaling from implants | `×2` | Doubles qualifying permanent RAM bonuses from non-OS implants |
| Bonus to implant limit | `×2` of top-tier Berserk / Sandevistan | Planned balance change |

## OS Absorption with Cyberware-EX

- With Song of Distress equipped, the first other installed OS in slot order becomes the donor. It stays installed and counts toward cyberware capacity.
- The donor contributes its passive bonuses and unique effects once. Sandevistan and Berserk retain their native duration, recharge, and activation conditions.
- A donor cyberdeck adds its RAM, buffer, built-in quickhacks, and installed programs. Edit its program slots on the donor. Song of Distress remains the active cyberdeck, and duplicate quickhacks use the higher priority action.
- Removing or replacing the donor updates the inherited effects. Absorption requires Cyberware-EX.

## Passives and Cooldowns

| Mechanism | Trigger Condition | Effect | CD |
| --- | --- | --- | --- |
| Low RAM | Current RAM below 5 | Script send speed `+270%` | None (threshold-based) |
| Blackwall RAM Return | Enemy killed by `Blackwall Gateway` | Returns `90%` of the RAM spent on the cast | None |
| Double Script | Casting a regular script (not `Blackwall Gateway`) | `25%` chance to send a random installed script (except `Blackwall Gateway`); the proc does not trigger another proc | `45 s` |
| Emergency "Synapse Burnout" | An eligible attacker drops V's HP from at least `25%` to below `25%` | Instant auto-cast of "Synapse Burnout" on the attacker | `55 s` |
| `Blackwall Contagion` | Kill via `Blackwall Gateway` | Spreads within a `15 m` radius, up to `5` targets; each jump costs RAM | `120 s` |
| Emergency "Memory Wipe" | V's detection exceeds 50% | Auto-casts "Memory Wipe" on exactly `1` detecting enemy | `125 s` |
| `Dead Man's Switch` | V dies → revived by "Second Heart" | `0.4–0.6 s` delay → Kerenzikov effect (and its normal cooldown) → free `Blackwall Gateway` wave across `75 m` hitting enemies attacking V | `150 s` |

## Hard Requirements for `Dead Man's Switch`

1. "Second Heart" and Kerenzikov of any tier are installed.
2. "Second Heart", Kerenzikov, and the passive itself are not on cooldown.
3. Missing either implant of the pair completely disables the passive.
4. The `150 s` cooldown is consumed at the start of the chain, before the `Blackwall Gateway` wave.
5. Targets are only hostile NPCs fighting V within a `75 m` radius (no civilians or random passersby).

## Edge Cases for the Code

- **Rounding of `90%`:** compute `Floor(spentRam * 0.9)` from a snapshot of the actual spend.
- **Stopping `Blackwall Contagion`:** interrupt the chain on insufficient RAM instead of pushing the resource into a negative value.
- **Slots for the random script:** read installed programs from Song of Distress and the donor cyberdeck, if equipped. Exclude `Blackwall Gateway` before rolling.
- **Kerenzikov without a dash:** apply the time-slow effect forcibly and trigger the implant's regular cooldown separately.
- **Cooldown timers:** bind them to game time so that save/load does not reset the recharge.
