# ShipKit Juice (free) for Godot 4

Game feel in one line: camera shake, hitstop, hit flash, squash & stretch and floating damage numbers.

```gdscript
Juice.hit($Enemy, 42)               # flash + punch + number (+ shake/hitstop if big)
Juice.hit($Boss, 250, true)         # big hit: stronger shake and a short freeze

Juice.shake(6.0)                    # shakes the current Camera2D, then puts it back
Juice.hitstop(0.06)                 # freezes the game for 60 ms of real time
Juice.flash($Sprite2D)              # white flash on any CanvasItem
Juice.punch($Sprite2D)              # squash & stretch, springs back to its scale
Juice.number(global_position, 42, Color.YELLOW, true)   # floating number or text
```

Safe to spam: shakes don't stack into chaos (the strongest wins), hitstops don't nest, and flash/punch always restore the original color and scale, even if called again mid-effect or if the node is freed.

## Settings

```gdscript
Juice.enabled = false        # turn everything off (settings menu)
Juice.shake_scale = 0.0      # "reduce motion": no camera shake
Juice.number_limit = 48      # max floating numbers alive
Juice.shake_max_offset = 14  # pixels at full shake
```

## Install

Copy `addons/shipkit_juice` into your project and enable **ShipKit Juice** under Project Settings → Plugins. That registers the `Juice` autoload. Godot 4.3+ (tested on 4.3 and 4.7 with an automated test suite).

Open this folder in Godot and press F5 for the demo: click targets, Space = hit, B = big hit, 1–5 = each effect, M = reduce motion, J = toggle all.

Notes: shake uses the viewport's current `Camera2D` (`offset` and `rotation`). Hitstop sets `Engine.time_scale` to 0 and restores your value afterwards. On Godot 4.3 a flash or punch that starts during a hitstop finishes right after it; on 4.4+ it keeps animating during the freeze.

## Want more?

ShipKit Juice is free. The rest of ShipKit:
- **ShipKit Survivors**: a complete survivors-like template, 600 enemies, 6 weapons, boss. https://porkchopexpre.itch.io/shipkit-survivors-godot
- **ShipKit RPG Starter**: a complete top-down RPG template. https://porkchopexpre.itch.io/shipkit-rpg-godot
- **ShipKit**: crash-safe saves, settings + key remapping, pause menu. https://porkchopexpre.itch.io/shipkit-godot
- **ShipKit Dialogue**, **Inventory**, **Quests & Achievements**: https://porkchopexpre.itch.io
- **ShipKit Fader** (free): one-line scene transitions. https://porkchopexpre.itch.io/shipkit-fader-godot
