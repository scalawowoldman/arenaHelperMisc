# ArenaHelper Changelog

## 0.8.5 (2027-01-02)
- Removed the experimental enemy hardcast CC callout. Use Shackled for cast callouts.

## 0.8.4 (2027-01-01)
- New: "interrupt success" voice when our team kicks an enemy cast.
- New: interrupt lockout timer next to the enemy's CC icons on nameplates (exact for your own kick, estimated by class for teammates).

## 0.8.3 (2027-01-01)
- Cast callout: listens to nameplate cast events too, reads spell IDs from cast info, faster number-to-spell gap (0.15s, adjustable), optional "spell first, then number".

## 0.8.0 (2027-01-01)
- New (experimental): enemy hardcast CC callout with arena number, e.g. "2 Sleep Walk", "3 Polymorph", using the Xia Yike voice pack. Covers Cyclone, Roots, Hibernate, Polymorph, Ring of Frost, Hex, Lightning Lasso, Fear, Seduction, Banish, Shadowfury, Mind Control, Shackle Undead, Sleep Walk, Repentance, Turn Evil, Scare Beast. Includes a self-test button.
- Default voice pack is now Xia Yike 1.5x.

## 0.7.7 (2027-01-01)
- Removed the experimental enemy hardcast CC callout: Blizzard blocks addons from checking whether an enemy cast is CC.
- Less debug log spam.

## 0.7.6 (2027-01-01)
- Added a language option (Auto / 中文 / English) on the main settings page. Requires `/reload`.

## 0.7.5 (2027-01-01)
- Arena numbers on nameplates, cast bars and voice callouts always use the arena index (arena1/2/3), matching `@arena1-3` macros.

## 0.7.3 (2027-01-01)
- New: enemy hardcast CC callout via text-to-speech, e.g. "2 Sleep Walk", "3 Polymorph". Choose voice, volume and speed, with a test button. Experimental.

## 0.7.2 (2027-01-01)
- New (contributed by RengarAndKhz): enemy target markers on group frames. Class-colored dots show which enemies are targeting each teammate, pulsing when all three are on one target.
- Fixed the enemy magic buff row (Lifebloom etc.) not showing.

## 0.7.1 (2026-12-31)
- Enemy magic buff row no longer repeats buffs already shown as big icons.

## 0.7.0 (2026-12-31)
- Enemy buff row now shows magic buffs under 60s regardless of whether your class can purge.

## 0.6.9 (2026-12-31)
- Enemy Resto Druid / Priest checks no longer fail when enemy classes are unreadable.

## 0.6.8 (2026-12-31)
- Psyfiend voice now triggers from the Psyflay debuff on your team (no false alarms from Monk statues).

## 0.6.7 (2026-12-30)
- Enemy cast bars show "arena number, spell name, time left", e.g. `2  Cyclone  1.1s`.

## 0.6.6 (2026-12-30)
- Arena number shown on the enemy cast bar spell icon.

## 0.6.5 (2026-12-30)
- Group frame debuff rows: CC first, then debuffs you can dispel, with important debuffs on the upper row. Removed the separate center CC icon.

## 0.6.3 (2026-12-30)
- Layering: friendly class icons on top, then enemy big icons, then DR and minor rows.

## 0.6.2 (2026-12-30)
- Voice alerts grouped by class with a toggle per group.

## 0.6.1 (2026-12-30)
- New voice alerts: PvP trinket, Shadowmeld, Stoneform, Fireblood, Will of the Forsaken, Every Man for Himself, Blessing of Sanctuary, Feral Frenzy, Nature's Swiftness, Havoc.

## 0.6.0 (2026-12-30)
- New voice alert: Devastating Wind.

## 0.5.9 (2026-12-29)
- New voice alert: Dark Transformation.
- Custom alerts: enter spell IDs for enemy or friendly auras and pick a sound.

## 0.5.8 (2026-12-29)
- Group frame HoTs use a whitelist again, plus a box for your own extra spell IDs.

## 0.5.5 (2026-12-29)
- Fixed wrong class colors on recycled nameplates.
- Group frame upper debuff row shows only important debuffs by default (no bleeds or filler DoTs).

## 0.5.4 (2026-12-29)
- Enemy Resto Druid detection uses FrameSort's enemy roles when available.

## 0.5.3 (2026-12-29)
- Enemy magic buff row moved above the nameplate with its own position and size, auto-enabled when the enemy has a Resto Druid.

## 0.5.2 (2026-12-28)
- Tuned default layout.

## 0.5.1 (2026-12-28)
- Fixed the missing class buff reminder never showing.

## 0.5.0 (2026-12-28)
- Removed enemy offensive icons next to arena frames.

## 0.4.9 (2026-12-28)
- Arena matching ignores names that are not loaded yet ("Unknown").

## 0.4.8 (2026-12-28)
- Added `/ah help` and `/ah clear`.

## 0.4.7 (2026-12-28)
- Group frame debuffs shown in two rows of up to three.

## 0.4.5 (2026-12-28)
- Group frame modules no longer attach to pet or arena frames.

## 0.4.3 (2026-12-28)
- Own group frame debuff row replaces Blizzard's to avoid double CC icons.

## 0.4.0 (2026-12-28)
- English / Chinese localization.
- New voice alerts: Grounding Totem, Psyfiend.

## 0.3.x (2026-12-28)
- Test mode (`/ah test`) with placeholder icons for layout.
- Teammate PvP trinket cooldown on group frames.
- Grounding and other important totems highlighted in magenta.
- Adjustable positions for DR, healer-in-CC, nameplate icons, group frame icons.
- Categorized settings pages.

## 0.2.x (2026-12-28)
- Group frame CC icons, own HoTs with countdown numbers, missing class buff reminder.
- Portrait CC / defensive icons, personal buff icons (Precognition, Nullifying Shroud, Power Infusion).
- Nameplate DR including silence.
- Healer-in-CC icon and voice; voice alerts for Kingsbane, Colossus Smash, Feint, Alter Time ending.

## 0.1.0 (2026-12-28)
- First release: enemy nameplate CC / defensive / offensive icons, arena numbers and specs, class icons, totem and Psyfiend highlights, hidden guardians and non-hunter pets, friendly name-only plates with class icons.
