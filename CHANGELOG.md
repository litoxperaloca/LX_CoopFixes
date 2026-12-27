# Changelog

All notable changes to **LX Coop Fixes**.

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
