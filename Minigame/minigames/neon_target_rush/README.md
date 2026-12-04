# Neon Target Rush

A mouse-only five-second reaction game. Click all cyan rings; avoid pink X decoys. Clicking a decoy loses immediately, while empty clicks are harmless. The framework handles timeout and progression. At higher difficulty, targets get smaller and move more, and the required hits rise from four to seven. Difficulty is capped at four to preserve playability. Visuals and original audio cues are generated in code, with a local SVG collection icon.

## Manual testing checklist

1. Open Minigame/project.godot in Godot 4.7 and select Neon Target Rush in Minigame Collection.
2. Click all cyan rings to win; in the next round click a pink X to lose.
3. Let five seconds pass without clicking; verify that timeout loses and the manager advances.
4. Check an empty click and a click on an already-cleared ring: neither should count as a hit.
5. Try Play All, repeat the game, and try starting difficulties 1, 2 and 4. Check that targets are separate and remain within the viewport. Restore any temporary settings.
6. Check Godot output for errors and confirm the collection icon is displayed.

The game uses the existing Minigame lifecycle and adds no global settings or framework changes. The implementation was developed with AI assistance. The framework interfaces were reviewed statically; Godot runtime testing has not yet been performed.
