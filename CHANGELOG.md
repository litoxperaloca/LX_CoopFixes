# Changelog

All notable changes to **LX Coop Fixes**.

## v1.6.0

### Fixed

- Stutter near mannequins. The game redraws a patch of map at almost every step while you walk between furniture, and each time it dressed every mannequin in it from scratch: new models and all their textures composed again on the graphics card. A mannequin that still looks the same is now only drawn.
- Split-screen: the textures of mannequins and corpses were never released. Their drawing jobs were queued once per player in the same frame, and the second time left them marked as in use for good, so video memory kept filling up.

### Added

- Options → MODS → LX Coop Fixes: a switch for the two fixes above.
- A few lines per session in `console.txt` (`maniquies: …`) with how many times it avoided dressing a mannequin again.

## v1.5.0

### Added

- Melee target outline for players 2 to 4: the same one the game draws only for player 1, on each player's half and in the game's colour. It replaces Coop Melee Outline, which is left out if you have it on.
- Options → MODS → LX Coop Fixes: one switch per fix, all on.
- A notice on screen when ZombieBuddy did not load the Java part, or when one of the mods this one patches changed.

### Fixed

- Long dialogs did not stay on player 2's half. The fix from 1.3.0 failed on every frame, in silence, and the game's own behaviour was left.
- While updating player 2, this mod made other mods see player 2 as the current player earlier than the game does. That swap now lasts only during the aim calculation, where no other mod runs.

### Changed

- After updating everyone, player 1 is the current player again, now on purpose and with its own switch. Without it, mods made for one player work on the last one.
- An open context menu no longer walks all its options on every frame, and nothing runs for whoever plays alone.

## v1.4.0

### Changed in this version

- Coop Melee Outline, if you use it: it walked every zombie in the cell on every frame. It now looks for targets 15 times per second and checks distance first; with 300 zombies that is 123 engine calls per frame instead of 910.
- That mod's outline now shows only on player 2's half, and no longer erases the outline the game draws for player 1.
- Gamepad: the first D-pad press in the inventory no longer fails when the panel has not redrawn yet (a game error, "__sub not defined for operands").
- Lifestyle, if you use it: the context menu no longer breaks for the second player ("attempted index: BladderNeed of non-table"). Lifestyle prepared player 1's data again when player 2 joined.

## v1.3.0

Update to an already published mod. Earlier versions are on the Workshop page.

### Changed in this version

- Context menus now measure, fold and clamp against the viewport of the player who opened them, instead of the whole window (ISContextMenu has no viewport awareness at all).
- Long scrolling dialogs (ISModalRichText) grow and anchor inside their own half instead of jumping to the top of the window.
- Both fixes wrap the game's functions rather than replacing them, and fall back to the original behaviour on any error.
- Verified against a split-screen simulator: 18 checks covering single player, horizontal and vertical splits. Single-player behaviour is identical to vanilla.

### Included

- Vehicle crash while driving
- Player 2 could not aim
- Player 2+ had no reticle at all
- Stutter with the map or minimap open
- Error spam in the log
- Lost Lock Picking XP
- Menus and dialogs stayed on the other player's half
