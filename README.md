# Gem Garden — Godot Match-3

A colorful, original match-three puzzle game built with Godot 4. It uses broad match-three genre conventions only; it is **not** a Royal Match clone and contains none of Royal Match's code, characters, branding, art, animation, or audio.

## Play / build

1. Install Godot 4.2 or newer.
2. Open `project.godot` in Godot (or import this folder from the Project Manager).
3. Press **F6** or **F5** to play. Export builds are available through Godot's **Project → Export** menu after installing the relevant export templates.

The project has no plugin or network dependency. Progress (unlocked levels, stars, language, and palace restoration) is saved locally through Godot's `user://` path. A GitHub Actions workflow performs a headless Godot import check on every push.

## Gameplay

- 8×8 board; swap adjacent gems to match 3 or more. Invalid swaps are returned.
- Matches of 4 create a row-and-column burst; matches of 5+ create a 3×3 burst.
- Cascades, score, ten levels with rising goals, move limits, stars, win/retry screens, and local progress saving.
- Later levels add vines and multi-hit crates. Free shuffle and a single-tile hammer are included.
- Touch and mouse input, Arabic/English UI, a level map, and an illustrated palace-restoration screen.
- Original SVG gem illustrations, animated selection/particle effects, and custom-generated WAV sound effects.

## Assets and licensing

- The GDScript code, six original gem SVGs, original WAV effects, and original game UI/illustrations are dedicated to the public domain under **CC0 1.0**. See `LICENSE`.
- `assets/fonts/NotoSansArabic.ttf` is a bundled Noto Sans Arabic font by The Noto Project Authors (https://github.com/notofonts/arabic), Copyright 2022, under the **SIL Open Font License 1.1**. See the accompanying `assets/fonts/OFL.txt`; the font remains under that license and is not covered by CC0.
- No Royal Match material is included.
- We reviewed the official [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) and [Kenney UI Pack](https://kenney.nl/assets/ui-pack) pages, both marked CC0, as possible sources. **Neither pack is bundled**; custom project assets are used instead.

This is an original genre-inspired project, not an exact reproduction of any commercial game.
