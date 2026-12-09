# Wild Card Technical Code Review & Style Audit

**Author:** chiamin yeh  
**Course:** ECS 179 — Gameplay Programming  
**Reviewed Base Commit:** `0d56ac2` (`origin/main`, covering PR #55, PR #56, and PR #57)  
**Standard Referenced:** Official Godot 4 GDScript Style Guide & ECS 179 defensive engineering / coupling standards

---

## Summary of Findings & Fixes Applied on `code-review-fixes`

### 1. Type Mismatch Between `CardDisplay` and `Card` (`scripts/ui/card_display.gd:27`, `scripts/ui/card.gd:20, 113`)
- **Defect:** `Card` declared `var externScale = 1` (untyped scalar), while `CardDisplay.adjustCardPositions()` assigned `cards[i].externScale = getScale() * Vector2.ONE` (`Vector2`). `Card._process()` then multiplied `hoverScale * externScale * Vector2.ONE`, working only by accident because `externScale` lacked a static type annotation.
- **Fix:** Typed `hoverScale: float` and `externScale: float = 1.0` in `scripts/ui/card.gd` and assigned scalar `cards[i].externScale = card_scale` in `scripts/ui/card_display.gd` (also caching `getScale()` once instead of calling it `2 * cards.size()` times per layout pass).

### 2. Defensive Null/Zero-Division Safety & Per-Frame Reset Bug (`scripts/fx/time_slow_effect.gd`)
- **Defects:**
  - Hard-coded sibling lookup `get_parent().get_node("Player")` (`:11`) crashes if instanced outside `world.tscn` or before `Player` exists.
  - Unguarded division `player.slowCount / Engine.time_scale` (`:44`) divides by zero if pause/cutscene sets `Engine.time_scale = 0.0`, and `_update_center()` (`:59-60`) divides by `screen_size` without checking for zero viewport size.
  - Magic number `1.31` (`:47`) for expiration audio lead time.
  - While `player.dying`, `player._dead`, or `player.in_cutscene` is true (`:28-30`), `_reset_effect()` ran every frame (calling `set_shader_parameter`, `overlay.hide()`, and `sound.stop()` 60 times/sec) and failed to reset `_ending_started` and `_resume_sound_played`.
- **Fix:** Exposed `@export var player: Player` with safe `get_node_or_null("Player")` fallback, exposed `@export var expiration_sound_lead_time := 1.31`, guarded `maxf(Engine.time_scale, 0.001)` and `screen_size` > 0, gated `_reset_effect()` so it runs only when active/visible/tweening, and reset `_ending_started` and `_resume_sound_played` inside `_reset_effect()`.

### 3. Stale Doc Comment, Overlapping Tweens, and Untyped Parent Access (`scripts/ui/card.gd`)
- **Defects:**
  - Comment `# Return true if the card has been used up` (`:43`) contradicted `func decrement() -> void:` (`:44`).
  - `shake()` (`:72-75`) created a new `Tween` on every invalid click without killing any active shake tween, allowing conflicting tweens to fight over `$Front.position:x`.
  - `get_parent().canUse(animal)` (`:58-59`) assumed parent type without checking `as CardDisplay`.
- **Fix:** Updated the comment, tracked `_shake_tween: Tween` and killed any valid prior tween before starting a new shake, and safely cast `var display := get_parent() as CardDisplay`.

### 4. Replacing Frame Polling with Signals (`scripts/ui/back_button.gd`)
- **Defect:** Polled `is_pressed() && is_hovered()` every frame in `_process(delta : float)` (also leaving unused `delta` without leading `_` and using magic offset `8`).
- **Fix:** Replaced `_process` with Godot's built-in `BaseButton` signals (`button_down`, `button_up`, `mouse_entered`, `mouse_exited`) and named `const PRESSED_LABEL_OFFSET_Y := 8.0`.

### 5. Repository Hygiene (`world.tscn2559840127.tmp`)
- **Defect:** An untracked Godot temporary file `world.tscn2559840127.tmp` was committed at the repository root on `main`.
- **Fix:** Removed `world.tscn2559840127.tmp` via `git rm`.
