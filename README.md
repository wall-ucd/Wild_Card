# Wild Card #

## Summary ##

Wild Card is a 2D pixel-art puzzle platformer where your powers come from a hand of cards. A wizard summons you through a portal into a world of seasonal levels, and the only way forward is to borrow the abilities of animals. Each level hides animal cards, and playing one turns you into that animal for a moment: leap high as a frog, double jump as a bunny, glide as a bat, dash as a hedgehog, cling to walls as a spider, shrink as a mouse, sprint as a cat, or slow time as a snail. Every card is used up when you play it, so each level becomes a small puzzle about which cards to spend, and in what order, to get past spikes, saws and arrow traps and reach the exit portal.

## Project Resources

[Web-playable version of the game](https://needaname132.itch.io/wild-card)  
[Trailer](TODO)  
[Press Kit](https://m-metz-01.github.io/ECS-179-Presskit/)  
[Proposal](https://docs.google.com/document/d/1dqBrB4QJ2v_ioggGK_BymO60mUN70iB53w4pWliab7k/edit?usp=sharing)  

## Gameplay Explanation ##

Each level is a single screen. Collect the animal cards scattered around it and use them to reach the exit portal (or, in some levels, bring the rune keys to the rune door to open it). Each card is used up when you play it, so plan which cards to use and in what order. Touching a trap or falling off the level sends you back to the start with an empty hand. The intro level has the wizard explain each card as you find it.

### Controls

| Action | Keys |
|---|---|
| Move | A / D or Left / Right arrows |
| Jump | W, Space or Up arrow |
| Use a card | Click it in your hand (bottom left), or use its hotkey (below) |
| Retry the level | R (or the retry button, top right) |
| Next line of dialogue | Enter (Enter while text is typing shows the whole page) |
| Skip the intro cutscene / tutorial | Esc |
| Turn hotkeys on or off | H |
| Settings | Gear icon, top right (pauses the game) |

### The cards

A card can only be used if it is in your hand. Picking up a second card of the same animal stacks it (the number on the card goes up). A card that can't be used right now turns red and wiggles if you click it.

| Card | Hotkey | What it does | Notes |
|---|---|---|---|
| **Frog** | Hold S (or Down) + Jump | Super leap: an immediate jump with 1.5x jump height | Ground only |
| **Bunny** | Jump while in the air | Double jump | Air only |
| **Bat** | Hold Space while in the air | Glide: gravity drops to a fraction of normal for about 2 seconds or until you land | Air only. A quick Space tap in the air is the bunny; holding it is the bat |
| **Hedgehog** | Shift | Fast horizontal dash in the direction you face, ignoring gravity | Usable in the air |
| **Cat** | 1 | 2x movement speed for 2 seconds | Lasts even if you transform into another animal |
| **Snail** | 2 | Slows down time for the whole world (traps, platforms and you) for a short time | Lasts even if you transform into another animal |
| **Spider** | 3 | Spider form for 3 seconds: slide slowly down walls and press Jump to wall jump off them | |
| **Mouse** | 4 | Shrink to half size for 2 seconds to fit through tight gaps | If you are still inside a gap too small for the owlet when it ends, you die |

The cat, snail and mouse effects stack with other cards, so starting one of them before a jump can get you further. Chaining cards in the air, like a bunny double jump into a hedgehog dash, is the key to most levels.

## Additional Work

<!-- TODO: work that doesn't fit into anyone's roles, with links. Delete this section if there is none. -->

# External Code, Ideas, and Structure #

### Art assets

All asset credits are also kept in [docs/credits.txt](docs/credits.txt), and license files are stored next to the assets they cover.

| Asset | Author | License / terms | Used for | Notes |
|---|---|---|---|---|
| [Free Swamp 2D Tileset Pixel Art](https://free-game-assets.itch.io/free-swamp-2d-tileset-pixel-art) | CraftPix | [CraftPix license](https://craftpix.net/file-licenses/) ([copy](assets/environments/swamp/LICENSE.txt)): free for personal and commercial use, modification allowed, no attribution required, no resale or redistribution of the files | Swamp tiles and props |  |
| [Seasonal Tilesets](https://grafxkid.itch.io/seasonal-tilesets) | GrafxKid | CC0 1.0 ([copy](assets/environments/seasonal/LICENSE.txt)): public domain, credit optional | Grassland, autumn, winter and tropics tiles and backgrounds |  |
| [Spikes](https://omniclause.itch.io/spikes) | Omniclause | No formal license. Creator's terms: use in any project as is or modified, no credit needed | Spike tiles |  |
| [Free Trap Platformer](https://bdragon1727.itch.io/free-trap-platformer) | BDragon1727 | Creator's terms: free for non-commercial use, modification allowed, no resale or redistribution | Trap sprites |  |
| [Free Smoke FX Pixel 2](https://bdragon1727.itch.io/free-smoke-fx-pixel-2) | BDragon1727 | Creator's terms: free for non-commercial use, modification allowed, no resale or redistribution | Transformation smoke |  |
| [Frogs Pixel Asset Pack](https://pop-shop-packs.itch.io/frogs-pixel-asset-pack) | Pop Shop Packs | Creator's terms: personal and commercial use, modification allowed, credit appreciated but not required, no redistribution as a standalone asset, no NFTs or generative AI | Frog sprite |  |
| [Cave Bat Pixel Asset Pack](https://pop-shop-packs.itch.io/cave-bat-pixel-asset-pack) | Pop Shop Packs | Creator's terms: personal and commercial use, modification allowed, credit appreciated but not required, no redistribution as a standalone asset, no NFTs or generative AI | Bat sprite |  |
| [Tiny Cat Pixel Asset Pack](https://pop-shop-packs.itch.io/tiny-cat-pixel-asset-pack) | Pop Shop Packs | Creator's terms: personal and commercial use, modification allowed, credit appreciated but not required, no redistribution as a standalone asset, no NFTs or generative AI | Cat sprite | Idle frames moved down 1 pixel so the cat stands on the ground |
| [Tiny Axolotl](https://pop-shop-packs.itch.io/tiny-axolotl) | Pop Shop Packs | Creator's terms: personal and commercial use, modification allowed, credit appreciated but not required, no redistribution as a standalone asset, no NFTs or generative AI | Axolotl sprite (test level only) | Swimming frames realigned so it doesn't float while it moves |
| [Rodents (Rat Rework)](https://opengameart.org/content/rodents-rat-rework) | Tuomo Untinen (Reemax) & Jordan Irwin (AntumDeluge) | CC BY 3.0 / CC BY-SA 3.0 ([copies](assets/animals/rodent/)): attribution required | Mouse sprite | Idle frames moved down 1 pixel so the mouse stands on the ground |
| [Pixel Art Hedgehog](https://dustdfg.itch.io/pixel-art-hedgehog) | dustdfg | CC BY-SA 4.0 ([copy](assets/animals/hedgehog/CC-BY-SA-4.0.txt)): attribution required, modified versions must use the same license | Hedgehog sprite | Added a ball-dash sheet (`hedgehog_dash.png`: curl, roll, uncurl) drawn from the original frames and colours. It stays under CC BY-SA 4.0 |
| [Animated Pixel Rabbits 32x32](https://last-tick.itch.io/32x32-pixel-bunnies-animated-npc) | Last tick | Creator's terms: free for commercial and non-commercial use, no redistribution or resale as standalone content | Bunny sprite | Some walk and landing frames realigned so the bunny doesn't sink into the ground |
| [Snail Pack](https://jitsukoan.itch.io/snail-pack) | Jitsu Koan | Creator's terms ([copy](assets/animals/snail/Credits.txt)): free to use and edit, commercial allowed, **credit required to TheRealFusion** | Snail sprite |  |
| [Free Tiny Hero Sprites (Owlet Monster)](https://free-game-assets.itch.io/free-tiny-hero-sprites-pixel-art) | CraftPix | [CraftPix license](https://craftpix.net/file-licenses/) ([copy](assets/characters/LICENSE.txt)): free for personal and commercial use, modification allowed, no attribution required, no resale or redistribution of the files | Player character |  |
| [2D Pixel Art Spider Sprites](https://elthen.itch.io/2d-pixel-art-spider-sprites) | Elthen's Pixel Art Shop | Creator's terms: free for commercial and non-commercial projects, credit not required (full terms are in a licensing post on the creator's Patreon) | Spider sprite | Added wall-cling and wall-jump rows made by rotating the original frames; back leg extended 1 pixel in the idle frames; walk frames moved down 1 pixel |
| [Clock Pixel Art](https://bontt.itch.io/clock-pixel-art) | Bont | Creator's terms: use for anything, **credit required** | Snail time-slow and duration boost clocks | Original hands removed and redrawn as a 12-frame sheet where the hand makes a full loop (`snail_clock_32x32_sheet.png`, `boost_clock_32x32_sheet.png`) |
| [Wizard Animated](https://tnypixels.itch.io/wizard-animated) | Tnypixels | No license or terms stated on the page | Wizard NPC |  |
| [Free FX - Pixel Art Effect - FX062](https://nyknck.itch.io/fx062) | NYKNCK | No formal license. In the page comments the creator says it can be used with a link credit | Effects |  |
| [Free Pixel Portals & Runes](https://miraforge.itch.io/free-pixel-portals-and-runes) | Mira Forge | Mira Forge license ([copy](assets/fx/portals/LICENSE_mira_forge_portals.txt)): personal and commercial use, modification allowed, credit appreciated but not required, no re-sharing as an asset pack | Portals, rune door, rune keys, intro effects | Removed the pink plinth under the arcane portal |
| [Free Pixel Status Auras & Buffs](https://miraforge.itch.io/free-pixel-status-auras-and-buffs) | Mira Forge | Mira Forge license ([copy](assets/fx/buffs/LICENSE.txt)): personal and commercial use, modification allowed, credit appreciated but not required, no re-sharing as an asset pack | Buff auras |  |
| [Sprout Lands UI Pack (Basic)](https://cupnooble.itch.io/sprout-lands-ui-pack) | Cup Nooble | Free Basic Pack license ([copy](assets/ui/sprout_lands/read_me.txt)): non-commercial use only, modification allowed, no redistribution or resale even if modified, no NFTs. | Dialogue box, pixel font, buttons, settings menu | Modified `pixel_letters_font.png`, `ui_big_levels_button.png`, `ui_big_back_button.png`, `ui_square_button.png` and `ui_icon_buttons.png`. The retry icon is new, drawn in the pack's style |
| [Card Game Layout Template](https://guawoo.itch.io/card-game-layout-template) | guawoo | Creator's Terms: You can use these assets in any way except for redistributing, reselling, or claiming them as your own. | Card base | Card fronts recoloured per animal with a unique pattern background for each; full-art level cards (`card_*_full.png`); card backs recoloured to match each card |
| [Tiger Stripes](https://flickr.com/photos/91501748@N07/29808869755) | Mathias Appel | CC0 1.0 | Game Logo |

### Audio

| Asset | Source | Used for |
|---|---|---|
| Game Ball Tap | Mixkit <!-- TODO: link --> | Card hover |
| Taking Playing Card 3 | oxidvideos <!-- TODO: link --> | Card click, cards flying in the intro |
| 8-bit lose life | chisper <!-- TODO: link --> | Player death |
| `za_warudo_time_stop.mp3`, `time_resumes.mp3` | <!-- TODO: source --> | Snail time slow |
| Background music (`audio/music/idkwbifn/`) | <!-- TODO: artist, album, link, license --> | Level and menu music |
| Intro sounds (`audio/level/intro/`), dialogue blip | Made by team | Intro cutscene and wizard voice |

# Team Member Contributions

## Team Member 1: Michael Metz ([@M-Metz-01](https://github.com/M-Metz-01))

### Main Role: Animations and Visuals

I was responsible for how the game looks and moves: character animation, visual effects, card art and the title screen.

- **Art direction and assets:** found and chose every visual asset in the game, and picked packs that share a similar pixel-art style and palette so the game looks cohesive (see the [art assets table](#art-assets)).
- **Character animations:** set up the player and all eight animals with Sprite2D + AnimationPlayer + AnimationTree (idle, walk, jump, land, death), and wrote [animal_animator.gd](scripts/animals/animal_animator.gd) so each animal plays the right animation from its movement.
- **Sprite work:** made new frames from existing assets, such as the hedgehog's ball dash, the spider's wall cling and wall jump, and the 12-frame snail clock. Also lined up animal sprites so they stand on the ground.
- **Transformation visuals:** the smoke puff when transforming, buff auras and timer clocks ([scripts/fx/](scripts/fx/)).
- **Card art:** designed the animal cards (unique backgrounds per animal, recoloured card backs, full-art level cards) and their float, spin and pickup animations.
- **Levels and menus:** layered parallax backgrounds ([level_background.gd](scripts/level/level_background.gd)), the portal spawn and exit sequences, and the title screen of four season strips showing one scrolling world ([title_show.gd](scripts/ui/title_show.gd), [title_strip.gd](scripts/ui/title_strip.gd)).
- **Tools:** an [animation tester](tests/animation_tester/) scene so I and the rest of the team could test and preview any asset's animations.

### Sub-Role: Narrative Design

I gave the game its story and used it to teach the player the mechanics.

- **Story:** a wizard summons the player through a portal and gives them animal cards to find their way through the seasonal levels.
- **Intro cutscene:** the wizard teleports in, opens the portal, summons the player and introduces the rune door, keys and cards ([intro.gd](scripts/intro/intro.gd)).
- **Dialogue system:** a typewriter dialogue box with a speaker portrait and a voice blip, reusable for any character ([dialogue_box.gd](scripts/ui/dialogue_box.gd), [dialogue_speaker.gd](scripts/ui/dialogue_speaker.gd)).
- **Wizard triggers:** an area level designers can drop into a level so the wizard appears and explains something ([wizard_trigger.gd](scripts/level/wizard_trigger.gd)). The intro level uses one per animal card as an in-story tutorial.

### Contributions outside of roles

- **Animal transformations:** using a card turns the player into that animal with a smoke puff and back again when the ability ends ([transformation.gd](scripts/player/transformation.gd)).
- **Ability hotkeys:** a keyboard shortcut for each animal card, toggled with H, as an alternative to clicking cards (`_handle_hotkeys()` in [player.gd](scripts/player/player.gd)).
- **Level exits:** replaced the end-of-level coins with exit portals ([portal.gd](scripts/level/portal.gd)), and added the rune keys and rune door as a second kind of exit ([rune_key.gd](scripts/level/rune_key.gd), [rune_key_trail.gd](scripts/level/rune_key_trail.gd), [rune_door.gd](scripts/level/rune_door.gd)).
- **Traps:** arrow shooter, spear, pop-up spike, shuriken, moving shuriken and spike runner traps that level designers can drop into levels ([scripts/level/traps/](scripts/level/traps/)).
- **Duration boost pickup:** makes the next cat, mouse, snail or spider card last longer ([duration_boost.gd](scripts/level/duration_boost.gd)).
- **Settings menu and in-game UI:** the settings menu with cheats, hotkeys, mute, fullscreen and a controls list ([settings_overlay.gd](scripts/ui/settings_overlay.gd)), plus the retry and home buttons in levels.
- **Sound effects:** the intro cutscene sounds and the wizard's voice blip.
- **Levels:** made level 1, the intro level ([intro_level.tscn](scenes/levels/intro_level.tscn)), level 12 ([MichaelLevel1.tscn](scenes/levels/MichaelLevel1.tscn)) and level 14 ([MichaelLevel2.tscn](scenes/levels/MichaelLevel2.tscn)).
- **Main menu background:** the title screen background of four season strips showing one scrolling world, with the animals acting out their abilities ([title_background_strips.tscn](scenes/ui/title_background_strips.tscn), [title_show.gd](scripts/ui/title_show.gd), [title_strip.gd](scripts/ui/title_strip.gd)).
- **Testing:** wrote automated tests for the game's systems. They were removed from main to save space, so the links below point to [the commit that has them](https://github.com/wall-ucd/Wild_Card/tree/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests):
  - [Level transitions](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/levels/level_transition_test.gd)
  - [Transformations](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/player/transformation_test.gd)
  - [Card UI](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/ui/card_ui_test.gd)
  - [Traps](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/levels/traps_test.gd)
  - [Rune door](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/levels/rune_door_test.gd)
  - [Duration boost](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/levels/duration_boost_test.gd)
  - [Hotkeys](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/player/hotkey_test.gd)
  - [Intro](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/intro/intro_test.gd)
  - [Intro skip](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/intro/intro_skip_test.gd)
  - [Wizard triggers](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/levels/wizard_trigger_test.gd)
  - [Dialogue](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/ui/dialogue_test.gd)
  - [Settings](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/ui/settings_test.gd)
  - The [animation tester](https://github.com/wall-ucd/Wild_Card/tree/main/tests/animation_tester) is still in the final version for previewing animations.
- Made Presskit
- Wrote readme

### Joint contributions

- **UI and cards:** SM-GameDev built the in-game UI and the card hand: the [card scene with hover and click effects](https://github.com/wall-ucd/Wild_Card/commit/a475a42893dd967a84d0c8ec84435314219f65cc), [adding](https://github.com/wall-ucd/Wild_Card/commit/69415452549bd32fb4e76ea33062a804e344d34c) and [removing](https://github.com/wall-ucd/Wild_Card/commit/76ba151a5cde23f27e42a7e25bb7209d6cbc58f7) cards, the [effect duration indicators](https://github.com/wall-ucd/Wild_Card/commit/0a3d0a3252a8660de4acb954f844912e239d151c), and the [main menu and level select](https://github.com/wall-ucd/Wild_Card/commit/83f6d5805f6bab8c803510f253ca1dbddcba61f1). I added the art and animations to their cards ([card anims](https://github.com/wall-ucd/Wild_Card/commit/9430f317f732855faa8bd1414d7e9f73df69e76b)).
- **Abilities and animations:** C28423 made the [player](https://github.com/wall-ucd/Wild_Card/commit/16e853e2030f55b5a5746a510d492b07f25e99db) and the abilities ([3 abilities](https://github.com/wall-ucd/Wild_Card/commit/93d28739d263e90a6f04b5a87ca4a2a2a09c5d7c), [4 abilities](https://github.com/wall-ucd/Wild_Card/commit/9405484564d721834e3ed87baab01f44766f04bb), [shrink](https://github.com/wall-ucd/Wild_Card/commit/d87d4bfa78475ea19a1570c51266f4625ed139da)), and wall-ucd [reworked the dash and glide](https://github.com/wall-ucd/Wild_Card/commit/432121e235286409234f66155d6fa6ce2f4044ed). I made the [animal animations](https://github.com/wall-ucd/Wild_Card/commit/57afd07631dda4cdd859bfcee0491d95dbb2ca63) work with those abilities, timed to each ability's length, and wall-ucd [mapped each animal to its ability](https://github.com/wall-ucd/Wild_Card/commit/2951ef7618b79dcec62b6d592b74c37e04c03e5f) following my design.
- **Snail slow time:** Matthew Coyle [wrote the slow-time ability](https://github.com/wall-ucd/Wild_Card/commit/cd378774d226e805582bb5252997da031a6400b1), I added the clock that shows how much time is left, and wall-ucd [added its sound effect](https://github.com/wall-ucd/Wild_Card/commit/fd2adb8a36aa524bfa67cff8eac47f56ac06fd23).
- **Levels and traps:** Chiamin Yeh [built the puzzle campaign levels](https://github.com/wall-ucd/Wild_Card/commit/99ebf0bc242d2adc2bf6255b3ee1bf2bbf8f97bc) and SM-GameDev [made their own levels](https://github.com/wall-ucd/Wild_Card/commit/ba3baadab9ac284b07dc1f3650bb6e2c1ed9fa83). I [found the trap assets](https://github.com/wall-ucd/Wild_Card/commit/9307e95029b3fc928889160506ea8c299968216b) and [made the traps](https://github.com/wall-ucd/Wild_Card/commit/2e7d7c09d79e99c61e21b62bf55c64fe9fbdd505) for them to use, and Chiamin Yeh used them in [the later campaign levels](https://github.com/wall-ucd/Wild_Card/commit/eb8745fe86cdc3cfd53f929ccb491778c504021d).

### Competency Claims

#### Claim 1: Evaluation and Iteration - Mastered

**GitHub Username:** M-Metz-01  
**Relevant Game System(s):** Animal cards (level pickups and the hand)

##### Claim

I am claiming Mastered in Evaluation and Iteration for the animal card art. The cards are the player's main source of information: which ability they're picking up and which ones they have. I redesigned them twice, each time in response to a specific problem with how players read them.

##### Technical Approach

A card has to answer one question at a glance: "which animal is this?" That has to work in two places: floating and spinning in the level at half size, and in the hand at the bottom of the screen. Each animal's card is a scene that inherits from a shared base ([level_card_base.tscn](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scenes/cards/level_card_base.tscn), [ui_card_base.tscn](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scenes/cards/ui_card_base.tscn)), so a change to the frame, float or spin applies to every card, and a change to one animal's art stays local to its scene.

##### Development and Iteration

- **Version 1 ([commit](https://github.com/wall-ucd/Wild_Card/commit/9430f317f732855faa8bd1414d7e9f73df69e76b)):** each card showed the animal on a slice of its habitat's level background. Animals from the same season shared a background, so the hedgehog, mouse and bat all had the autumn background, and the cat and snail both had grassland.

  <img width="2428" height="1122" alt="cardsIteration1" src="https://github.com/user-attachments/assets/b07555e7-48fe-40fa-8ad1-291a13df9ec9" />

- **Version 2 ([commit](https://github.com/wall-ucd/Wild_Card/commit/57afd07631dda4cdd859bfcee0491d95dbb2ca63)):** every animal got its own colour and a pattern that hints at its ability, like a clock for the snail and speed lines for the cat ([example](https://github.com/wall-ucd/Wild_Card/blob/57afd07631dda4cdd859bfcee0491d95dbb2ca63/assets/ui/cards/animal_cards/card_snail.png)), plus the ability name in the game's pixel font. Because level cards spin, their backs showed a single colour that didn't match the fronts, so I recoloured each back to match its card.

  <img width="3000" height="1170" alt="cardIteration2" src="https://github.com/user-attachments/assets/1f6e92f2-df01-48b4-a87f-6a905d5c60ab" />

- **Version 3 ([commit](https://github.com/wall-ucd/Wild_Card/commit/2e7d7c09d79e99c61e21b62bf55c64fe9fbdd505)):** level cards became full art: no text, the pattern fills the card and the animal is about 1.5-2× bigger ([example](https://github.com/wall-ucd/Wild_Card/blob/2e7d7c09d79e99c61e21b62bf55c64fe9fbdd505/assets/ui/cards/animal_cards/card_snail_full.png)). The hand cards kept their text, since they're shown larger.

  <img width="2144" height="846" alt="cardIteration3" src="https://github.com/user-attachments/assets/2f83f396-0cf3-4862-a8b9-680966ad7a17" />

##### Testing and Evaluation

These changes came about through my teammates testing and observations. The first iteration was through just my own, but as my teammates tried the abilities they noticed how it was difficult to tell the animals apart and that it was not exactly clear what each card did. From there I created the second version using their comments with unique colors, backgrounds, and text which helped differentiate between them. Then from the same style of testing we noticed that on lower resolutions (also on higher ones but it was much worse on lower ones) the text on the cards was practically unreadable for the ones placed in the level. So from there I removed the text from the level versions and increased the size of the animals in order to make it more apparent what each card was.

One limitation: colour is still a large part of how cards are told apart, so colour-blind players rely mostly on the pattern and the animal's shape.

##### Your Contribution

I made every contribution to this aspect of the project. The cards were done entirely by me (with the exception of the sprites of the animals on them) so I made the choices on the color, positions, and designs for each version.

##### Supporting Evidence

- [Version 1 commit](https://github.com/wall-ucd/Wild_Card/commit/9430f317f732855faa8bd1414d7e9f73df69e76b) - Cards with shared habitat backgrounds.
- [Version 2 commit](https://github.com/wall-ucd/Wild_Card/commit/57afd07631dda4cdd859bfcee0491d95dbb2ca63) - Unique colour-coded backgrounds and matching card backs.
- [Version 3 commit](https://github.com/wall-ucd/Wild_Card/commit/2e7d7c09d79e99c61e21b62bf55c64fe9fbdd505) - Full-art level cards.

#### Claim 2: Debugging and Testing - Mastered

**GitHub Username:** M-Metz-01  
**Relevant Game System(s):** Animations, transformations, level systems

##### Claim

I am claiming Mastered in Debugging and Testing for the animation tester and the automated tests I wrote for the game's systems. Both give repeatable evidence about how something behaves, without having to play through a level to reach it.

##### Technical Approach

- **Animation tester ([tests/animation_tester](https://github.com/wall-ucd/Wild_Card/tree/main/tests/animation_tester)):** a standalone scene where you pick any of the game's assets (the player, each animal and the effects) and any of its animations, and watch it loop. The asset's scripts are switched off, so the player and level code can't affect what you see, and a problem shows up the same way every time.
- **Automated tests ([in this commit](https://github.com/wall-ucd/Wild_Card/tree/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests)):** scripts that run the real game headless and check the result, for example that a card is used up, that dying resets the rune keys, or that the duration boost only applies to the right animals. There are 12 test files covering transformations, the card UI, traps, the rune door, the duration boost, hotkeys, level transitions, the intro, dialogue and settings.

##### Development and Iteration

- **Sprites floating or sinking:** in the tester, several animals didn't stand on the ground. I watched each animation loop and found the problem was in the sprite sheets (frames drawn a pixel too high or too low), not the code, then fixed those frames.
- **The bat couldn't glide:** after C28423 [added lower gravity at the top of a jump](https://github.com/wall-ucd/Wild_Card/commit/7f38717cdfadaf5a87bfa6635b1a9e2da41e36f3), the bat's glide stopped working. The new code reset gravity every frame, which overwrote the glide's lower gravity. I traced it to [`_apply_gravity()`](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd#L603) and made the jump gravity skip while gliding.

##### Testing and Evaluation

The tests were reliable enough to catch real regressions: after the jump changes in main, the [transformation test](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/player/transformation_test.gd) (bunny during a bat glide) and the [rune door test](https://github.com/wall-ucd/Wild_Card/blob/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests/levels/rune_door_test.gd) started failing, which I recorded in the [changelog](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/docs/changelog.txt). The tests were removed from main to save space, so they don't run on the final version.

##### Your Contribution

I did most of the coding myself here and found all the bugs through my own testing, but the very first versions of the animation tester and some of the tests were created with the assistance of AI. I went back and remade the tests and tester myself at a later date to better suit my needs but the original version was a quick showcase to let my teammates see the assets I was going to use and as such some of the code from the first version remains which was made with the help of AI.

##### Supporting Evidence

- [Animation tester](https://github.com/wall-ucd/Wild_Card/tree/main/tests/animation_tester) - Preview any asset's animations in isolation.
- [Automated tests](https://github.com/wall-ucd/Wild_Card/tree/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests) - The 12 test files.

#### Claim 3: System Interrelations - Mastered

**GitHub Username:** M-Metz-01  
**Relevant Game System(s):** Cards, transformations, abilities, buffs, duration boost, death and respawn

##### Claim

I am claiming Mastered in System Interrelations for connecting the card, transformation and ability systems, which were built by different people, and handling what happens when they act on each other.

##### Technical Approach

A card goes through several systems: the hand UI (SM-GameDev), my transformation system, the abilities (C28423, Matthew Coyle, wall-ucd) and the buffs. I made the dependencies explicit:

- **One check for "can this card be used now?":** [`can_use_ability()`](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd#L172) is used by both clicking and hotkeys. For example, the frog only works on the ground, the bat only in the air, and a buff can't be restarted while it's running.
- **Buffs that stack:** abilities used to set speed and jump height directly, so ending one buff could cancel another. [`apply_buff_speeds()`](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd#L187) now recalculates speed and jump from every active buff, so the cat, frog and snail can run at the same time.
- **Duration boost:** [`take_duration_boost()`](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd#L292) only applies to the animals with lasting effects (cat, mouse, snail, spider), so it isn't wasted on an instant ability.

##### Development and Iteration

- **Gravity and the glide:** a teammate's lower gravity at the top of a jump reset the bat's glide gravity every frame. I fixed it by having jump gravity skip while gliding ([`_apply_gravity()`](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd#L603)).
- **Death while transformed:** the death animation only exists for the owl, so the player now turns back first and then dies ([`_play_death()`](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd#L554)).
- **Shared keys:** the bunny and bat both use Space in the air, so a quick tap is the bunny and holding it is the bat ([`_handle_hotkeys()`](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd#L509)).

##### Testing and Evaluation

The automated tests checked these interactions directly, such as a bunny double jump during a bat glide, and the duration boost on different animals ([tests](https://github.com/wall-ucd/Wild_Card/tree/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests)). One known limit: transforming into a new animal while a buff is running keeps the old buff going until its own timer ends, which players may not expect.

##### Your Contribution

Most of the code was done by me with some assistance from AI for checking logic, correctness, and ensuring no changes I made had unintended consequences. If something major was broken or changed, I used AI to help isolate what caused it so I could fix it myself.

##### Supporting Evidence

- [transformation.gd](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/transformation.gd) - The transformation system.
- [player.gd](https://github.com/wall-ucd/Wild_Card/blob/0d56ac22cfdeca38ca538ffa853e250beb74737b/scripts/player/player.gd) - The checks, buffs, boost and reset.
- [Jump gravity commit](https://github.com/wall-ucd/Wild_Card/commit/7f38717cdfadaf5a87bfa6635b1a9e2da41e36f3) - The change that broke the glide and the fix.

#### Claim 4: Versioning and Team Development - Mastered

**GitHub Username:** M-Metz-01  
**Relevant Game System(s):** Animations, assets, cards and transformations (my branches and pull requests)

##### Claim

I am claiming Mastered in Versioning and Team Development for how I used Git and our team's pull request process to add a large share of the game's content (assets, animations, cards, transformations, traps and the intro) to a project six people were changing at the same time, without breaking other people's work.

##### Technical Approach

Our team's process was:

- **Communication:** we coordinated on Discord.
- **Feature branches and pull requests:** nobody committed straight to main. When a piece of work was finished, the person opened a pull request and told our team manager, Ryan Wu, on Discord. He reviewed it and merged it.

I followed this for all of my work. I never committed to main, and opened 10 pull requests from my branches: [#6](https://github.com/wall-ucd/Wild_Card/pull/6) (asset showcase), [#17](https://github.com/wall-ucd/Wild_Card/pull/17) (animation tester and asset reorganisation), [#21](https://github.com/wall-ucd/Wild_Card/pull/21) (animal animations), [#27](https://github.com/wall-ucd/Wild_Card/pull/27) (card animations), and [#37](https://github.com/wall-ucd/Wild_Card/pull/37), [#45](https://github.com/wall-ucd/Wild_Card/pull/45), [#46](https://github.com/wall-ucd/Wild_Card/pull/46), [#52](https://github.com/wall-ucd/Wild_Card/pull/52), [#54](https://github.com/wall-ucd/Wild_Card/pull/54) and [#57](https://github.com/wall-ucd/Wild_Card/pull/57) from my main working branch, `animations-and-assets-3`.

Because my work touched files other people were also changing (the player, the card UI and the levels), I kept a versioned [changelog](https://github.com/wall-ucd/Wild_Card/blob/main/docs/changelog.txt) describing what each version added, where it is, and how to use it, so teammates could pick up new systems like the traps or the wizard triggers without asking me.

##### Development and Iteration

My first large pull request, [#17](https://github.com/wall-ucd/Wild_Card/pull/17), reorganised the assets folder and changed 692 files. Merging it alongside other branches caused conflicts, and Ryan Wu had to [revert a merge](https://github.com/wall-ucd/Wild_Card/commit/9d03b29db89167cec7565590a1733737da99fb48) and [fix the frog, bunny and card pickup scenes](https://github.com/wall-ucd/Wild_Card/commit/a7bc26c37d3d17bb113bde7075eb827815da842a). For my later pull requests, I merged main into my branch before opening them ([770ec00](https://github.com/wall-ucd/Wild_Card/commit/770ec00c130a74a9ac389d6773e5774a3e0a7a11), [9362417](https://github.com/wall-ucd/Wild_Card/commit/9362417383d086851957d54826c1f2e88d905359)), so conflicts were resolved on my branch, where I knew the changes, and not left for the reviewer. My transformation and card work also depended on the system-tools branch (abilities) and the UI branch (card hand), so in [c1f04b9](https://github.com/wall-ucd/Wild_Card/commit/c1f04b914804a31ed68ad9283ec040e7618253bd) I brought both into my branch and reconciled them with my changes, and the pull request merged into main as one working version.

##### Testing and Evaluation

Before each pull request, I ran the game and the automated tests ([in this commit](https://github.com/wall-ucd/Wild_Card/tree/97cb5a9a7d16f6d760e5a4b5debf4719972cfd94/tests)) to check that my changes worked with everything already in main.

Looking back, my biggest weakness was the size of my commits. Some, like "Final version", changed hundreds of files at once, which made them hard to review and to trace. Smaller commits with clearer messages would have made Ryan's reviews easier and the history more useful.

##### Your Contribution

I made the branches, commits and pull requests listed above, and wrote the changelog. Ryan Wu reviewed and merged the pull requests and fixed the conflicts after PR #17. I used Claude (generative AI) for help with Git steps, such as how to update a branch from main and resolve conflicts.

##### Supporting Evidence

- [My pull requests](https://github.com/wall-ucd/Wild_Card/pulls?q=is%3Apr+author%3AM-Metz-01) - All of my pull requests to main.
- [Changelog](https://github.com/wall-ucd/Wild_Card/blob/main/docs/changelog.txt) - Versioned notes for the team.
- [Merging main into my branch](https://github.com/wall-ucd/Wild_Card/commit/9362417383d086851957d54826c1f2e88d905359) - Resolving conflicts before the pull request.

- 
## Team Member 2: Matthew Coyle ([@mscoyle-ucd](https://github.com/mscoyle-ucd))



### Main Role: System Tools Engineer

My role is modified from the original role of System Tools Engineer provided in class. I was responsible for integrating systems that worked with many different other systems from other roles that overlap together. I was a near top contributor for development integrating many systems and making new systems that interact with others escpecially in the early and mid sections of development.

Specifically:
- **Player respawn:** I implemented the respawn system that teleports the player back to the start of the level after they die.
- **Death Zones:** I implmented the death zones in the game. This includes the first spikes, and a large death zone for the void. Later death zones used for other traps were also based on these. This is especially relevant because the functionality behind dealing with death was also implemented by me making the idea of death actionable.
- **Level reset system:** I implemented the level resetting when the player dies. This means all cards in the level come back from having disappeared when collected.
- **Early and Midstage Moving Platforms:** I implemented the moving platforms that were present for a large part of the game's development. I later added platforms that also move up and down, and with a couple of different types of platforms for speed and distance both horizontally and vertically.
- **Early Card Objects in Level:** I implemented the early card objects in levels.
- **Signalling of any Card Collection to UI:** After I implemented card objects I implemented a system that notified the User Interface of a card pick up in the way the UI role person liked.
- **First Portals that Move to Next Level:** I implemented early teleporters that teleport the player to the next level.
Please note that I say first, or early because later another team member made their own changes that are now our current ones.


### Sub-Role: Audio

I was responsible for audio in parts of the game.

**Early Background Music / Current Titlescreen Music:** I made the music that was the in game background music, and is now the title screen music. I made this music on the website SoundTrap. I made my own sound loops each note at a time.
**Death Noise:** I implemented the varying pitch and functionality for the death noise of the player.
**Card Collect Sound:** I added the sound effect that triggers when collecting cards.


### Contributions outside of roles

- **Snail Card Functionality:** I created the functionality for the snail card.

### Joint contributions
No pair programming.

### Competency Claims

#### System Interrelations - Mastered

**GitHub Username:** mscoyle-ucd
**Relevant Game System:** Level reset, player death and respawn, levels, cards, level transition, UI.

##### Claim

I claim Systems Interrelations, this is a huge portion of my entire effective main role. Almost every single change I made affected multiple gameplay systems technically and by design.

##### My Technical Approach
For each of these systems they all interact with others and my decisions around this and alternatives etc.
I'll go through each system for you to clearly see: (One sentenceish each).
- **Player respawn:** Player respawn interacts with the player who has multiple systems, movement, physics built into them (C28423), the card UI (SM-GameDev) since cards reset on respawn, and the level structure itself which has to reset with my system. When making this system I chose to use the single death related system bool already in the player from (C28423), and teleport the back to the start of the level based on the last start of the level they were teleported via my teleport system. From my *independent* decisions the number of **dependencies** on other game systems I need to make the player respawn is largely independent of other systems. An alternative was to have a set level to level respawn point, but I wanted the level designer to have many degrees of freedom from my system so I used this self encapsulated system.
From a design perspective, respawning the player quickly and rapidly back to where they started encourages rapid trial and error in our levels, with the prerequisite system that there is a level. I thought about this when designing this system.
- **Death Zones:** Death Zones interact with the level, player death and respawn, and UI. An *independent* decision was again to limit the dependencies this system relies on. It relies on the bool in the player to switch to false, and talk only to the player directly. An alternative approach would have been to globalize the death zones, however, our levels each are their own scenes, so any kind of global conditions can get messy fast. I **independently** prioritized limited **dependencies** on other systems. I thought thoroughly like this about the death zones.
From a design point of view, death zones that rapidly kill and then trigger the respawn of the player overlap a lot with the other gameplay systems with the main dependency being the respawn system.
- **Level reset system:** This system interact with player death and respawn, cards, and the level. I chose to reset cards 
- **Early and Midstage Moving Platforms:** Platforms interact with the level, and player gameplay. Technically, I used an animation based approach which I was more efficient than a script and easy to modify via a single keyframe. An alternative would have been to 
- **Early Card Objects in Level and Signalling of any Card Collection to UI:** This interacts with 
- **First Portals that Move to Next Level:** This interacts with the player and the levels themselves.

##### Development and Iteration
Not every system was made at the same time. I used what I learned from previous systems for the next set of systems. Also realise that the entire game was shifting from other people as I made different changes. Please see supporting evidence for examples of 
multiple successive changes and evolution in each pull request. One example here is moving platforms as the levels shifted to be more complex speed options, direction and distance were needed as a dependency on these new levels: https://github.com/wall-ucd/Wild_Card/pull/26, https://github.com/wall-ucd/Wild_Card/pull/32 (Update to have a vertical platform also), https://github.com/wall-ucd/Wild_Card/pull/43 (Add more platforms for different distance and speed).

##### Testing and Evaluation

I never merged my branches directly into main myself (until the last day when I was updating the readme only), or edited main directly. I would make my changes and try my manual tests against it to find bugs and fix them, and then I would create a pull request that another team member would review and confirm nothing was wrong before merging into main. If later an issue did arise I would fix it and do another pull request.

##### Your Contribution

I did not use AI agents. When I did not know what to do I searched Bing and would try to avoid the AI overview and use Godot forums and Godot's documentation. I think I only looked at the overview once or twice. For my moving platforms I use the approach Brackey's tutorial linked in the class used which is an animation of the position of the platform. Please note that I say early or first because later other teammembers changes are the current version of this system. I used assets provided to me by M-Mets-01.

##### Supporting Evidence
- **Player respawn:** https://github.com/wall-ucd/Wild_Card/pull/20
- **Death Zones:** https://github.com/wall-ucd/Wild_Card/pull/20
- **Level reset system:** https://github.com/wall-ucd/Wild_Card/pull/32
- **Early and Midstage Moving Platforms:** https://github.com/wall-ucd/Wild_Card/pull/26, https://github.com/wall-ucd/Wild_Card/pull/32 (Update to have a vertical platform also), https://github.com/wall-ucd/Wild_Card/pull/43 (Add more platforms for different distance and speed).
- **Early Card Objects in Level:** https://github.com/wall-ucd/Wild_Card/pull/7   , https://github.com/wall-ucd/Wild_Card/pull/8 (Updated based on feedback).
- **Signalling of any Card Collection to UI:** https://github.com/wall-ucd/Wild_Card/pull/7  , https://github.com/wall-ucd/Wild_Card/pull/8 (Updated based on feedback developed and iterated),    https://github.com/wall-ucd/Wild_Card/pull/14
- **First Portals that Move to Next Level:** https://github.com/wall-ucd/Wild_Card/pull/14
Background music added: https://github.com/wall-ucd/Wild_Card/pull/14
Note sometimes one pull request has changes that affect more than one system.
Snail card: https://github.com/wall-ucd/Wild_Card/pull/34

#### Engine Usage - Mastered

**GitHub Username:** mscoyle-ucd

##### Claim

I claim Engine Usage, I have been using Godot continuously now from late September until today in December. Across that time specifically I will focus on this game project, I have used Godot in many different ways for many hours to help create this game.

##### Technical Approach
As I said I used the Engine nearly continuously throughout the entire development process. You can see from my various systems the results of my Engine usuage. I used the signal viewer, the animation editor for the moving platforms, and the tile editor for cropping the original moving platform's texture. I used many other parts of the Godot engine throughout this development process see the supporting evidence for more.

##### Development and Iteration
As I developed my skills in using the Engine over time. Starting of course with the earlier exercises but by the time I reach the group project, I had learned about using the engine. I knew intuitively about sending messages up and down through scenes. I used this very well in my system for making sending signals to the UI for when a card is picked up. Each level is its own scene within the word scene and cards are only within these level scenes, but the UI lives in the world scene, and the UI only receives a signal from one object so I used my understand built on top of previous Godot systems to complete this as an example. There are many other examples to look at in supporting evidence PRs.

##### Testing and Evaluation

For all of these changes (until the last day when I was updating the readme only), I made sure to not merge my own branches directly into main without making a pull request and having another person confirm it is good. Specifically, I would make my own changes in a separate branch from main, then manually test my changes to find bugs. I would then make a pull request to merge my branch into main with another person testing it themselves and approving the request. If there was another bug later I would then create another pull request with the fix for it to finish this off.

##### Your Contribution

I did not use AI agents. When I did not know what to do I searched Bing and would try to avoid the AI overview and use Godot forums and Godot's documentation. I think I only looked at the overview once or twice. For my moving platforms I use the approach Brackey's tutorial linked in the class used which is an animation of the position of the platform. Please note that I say early or first because later other teammembers changes are the current version of this system. I used assets provided to me by M-Mets-01.

##### Supporting Evidence
- **Player respawn:** https://github.com/wall-ucd/Wild_Card/pull/20
- **Death Zones:** https://github.com/wall-ucd/Wild_Card/pull/20
- **Level reset system:** https://github.com/wall-ucd/Wild_Card/pull/32
- **Early and Midstage Moving Platforms:** https://github.com/wall-ucd/Wild_Card/pull/26, https://github.com/wall-ucd/Wild_Card/pull/32 (Update to have a vertical platform also), https://github.com/wall-ucd/Wild_Card/pull/43 (Add more platforms for different distance and speed).
- **Early Card Objects in Level:** https://github.com/wall-ucd/Wild_Card/pull/7   , https://github.com/wall-ucd/Wild_Card/pull/8 (Updated based on feedback).
- **Signalling of any Card Collection to UI:** https://github.com/wall-ucd/Wild_Card/pull/7  , https://github.com/wall-ucd/Wild_Card/pull/8 (Updated based on feedback developed and iterated),    https://github.com/wall-ucd/Wild_Card/pull/14
- **First Portals that Move to Next Level:** https://github.com/wall-ucd/Wild_Card/pull/14
Background music added: https://github.com/wall-ucd/Wild_Card/pull/14
Note sometimes one pull request has changes that affect more than one system.
Snail card: https://github.com/wall-ucd/Wild_Card/pull/34



#### Game Systems - Mastered

**GitHub Username:** mscoyle-ucd

##### Claim

I claim Game Systems, I implemented many systems that help in creating game play. The systems I implemented are linked in the supporting evidence and they are very much needed to influence the gameplay. When making the player die and reset, I chose to make this process go very quick, which helps with one, allowing the game to reset and go again without ending, very good for encouraging gameplay, but also to encourage rapid trial and error in the level which is what we as a team were going for. There are many other systems each I independently devised to and implemented that are linked in the supporting evidence. One such system is player teleportation back to the start of the level when they die (from my original or an evolution of my kill zones). This creates gameplay in terms of letting players continue to play the game and operating this sequence of activities rapidly to encourage rapid trial and error for the player.

##### Testing and Evaluation

I would not merge my own branches into the main branch (until the last day when I was updating the readme only), or change the main branch itself without testing and evaluation. Instead I would make my changes and manually test them myself to try to find bugs. I would then make a pull request another team member would review and confirm there were no issues before merging the change into main. If I found an issue later I would fix the issue and make a pull request.

##### Your Contribution

I did not use AI agents. When I did not know what to do I searched Bing and would try to avoid the AI overview and use Godot forums and Godot's documentation. I think I only looked at the overview once or twice. For my moving platforms I use the approach Brackey's tutorial linked in the class used which is an animation of the position of the platform. Please note that I say early or first because later other teammembers changes are the current version of this system.

##### Supporting Evidence
- **Player respawn:** https://github.com/wall-ucd/Wild_Card/pull/20
- **Death Zones:** https://github.com/wall-ucd/Wild_Card/pull/20
- **Level reset system:** https://github.com/wall-ucd/Wild_Card/pull/32
- **Early and Midstage Moving Platforms:** https://github.com/wall-ucd/Wild_Card/pull/26, https://github.com/wall-ucd/Wild_Card/pull/32 (Update to have a vertical platform also), https://github.com/wall-ucd/Wild_Card/pull/43 (Add more platforms for different distance and speed).
- **Early Card Objects in Level:** https://github.com/wall-ucd/Wild_Card/pull/7   , https://github.com/wall-ucd/Wild_Card/pull/8 (Updated based on feedback).
- **Signalling of any Card Collection to UI:** https://github.com/wall-ucd/Wild_Card/pull/7  , https://github.com/wall-ucd/Wild_Card/pull/8 (Updated based on feedback developed and iterated),    https://github.com/wall-ucd/Wild_Card/pull/14
- **First Portals that Move to Next Level:** https://github.com/wall-ucd/Wild_Card/pull/14
Background music added: https://github.com/wall-ucd/Wild_Card/pull/14
Note sometimes one pull request has changes that affect more than one system.
Snail card: https://github.com/wall-ucd/Wild_Card/pull/34


#### Versioning and Team Development - Mastered

**GitHub Username:** mscoyle-ucd

This over a month of development: hundreds of hours of time spanned across 6 people and we successfully maintained the project without fail. I would put in pull requests repeatedly for this project in the manner I describe in my controbution and we had a system of looking each other's pull requests' to make sure they satisfied what were looking for.

##### Testing and Evaluation

I would not merge my own branches into the main branch (until the last day when I was updating the readme only), or change the main branch itself without testing and evaluation. Instead I would make my changes and manually test them myself to try to find bugs. I would then make a pull request another team member would review and confirm there were no issues before merging the change into main. If I found an issue later I would fix the issue and make a pull request.

##### Your Contribution

I did not use AI agents. When I did not know what to do I searched Bing and would try to avoid the AI overview and use Godot forums and Godot's documentation. I think I only looked at the overview once or twice. For my moving platforms I use the approach Brackey's tutorial linked in the class used which is an animation of the position of the platform. I used assets provided to me by M-Mets-01.

##### Supporting Evidence
Please see all of my pull requests within the repository from mscoyle-ucd. Each of these were reviewed and approved by another team member.
For example see this pull request I made, and who approved it: https://github.com/wall-ucd/Wild_Card/pull/34
There are many others you can see in: https://github.com/wall-ucd/Wild_Card/pulls?q=is%3Apr+state%3Aclosed
Example of me talking about reviewing a pull request from our Discord:
"My change for respawning and dying from spikes and and falling out of the level is also ready, but I changed player.gd which was also changed extensively from the latest pull request so I think it would be the easiest if you merge that pull request and then I merge the current main into my change and then remove the conflict in the player file on then do a pull request right after that"
<img width="766" height="109" alt="image" src="https://github.com/user-attachments/assets/3b3aff2d-9dba-4e0b-9ce5-9a200de62711" />
A conflict that was resolved where I was involved:
<img width="913" height="190" alt="image" src="https://github.com/user-attachments/assets/1d495836-d3e5-469d-9157-472224fab580" />
Me talking about a PR that has a merge issue I will fix:
<img width="866" height="53" alt="image" src="https://github.com/user-attachments/assets/5b8bbc5d-176c-443f-a85e-f6d1477a68a4" />


## Team Member 3: Chiamin Yeh ([@chiaminyeh](https://github.com/chiaminyeh))

### Main Role: Level and World Design

I designed and built the main puzzle campaign and wired how levels connect together in the world.

- **Campaign levels:** built the 10-level single-use animal-card puzzle progression ([level1.tscn](scenes/levels/level1.tscn) through [level10.tscn](scenes/levels/level10.tscn)), starting from the initial level layout ([c10de1f](https://github.com/wall-ucd/Wild_Card/commit/c10de1f5d43b5f97395e05692db7cc802e8cdfe9)), expanding to five levels ([99ebf0b](https://github.com/wall-ucd/Wild_Card/commit/99ebf0bc242d2adc2bf6255b3ee1bf2bbf8f97bc)), and completing levels 6–10 using teammates' traps, moving platforms, rune doors, and duration boosts ([eb8745f](https://github.com/wall-ucd/Wild_Card/commit/eb8745fe86cdc3cfd53f929ccb491778c504021d)).
- **Campaign progression and level select sync:** defined the sequential campaign list in [`world.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L3) so level exits auto-wire to the next level (and return to `menu.tscn` after the final level), and synced [`level_select.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/ui/level_select.gd) to read directly from `world.gd.levels`.
- **Playthrough verification:** wrote [`level1_playthrough_test.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/tests/levels/level1_playthrough_test.gd) and updated the level transition, intro skip, settings, and duration boost tests in [`eb8745f`](https://github.com/wall-ucd/Wild_Card/commit/eb8745fe86cdc3cfd53f929ccb491778c504021d) so solvability could be checked headlessly after physics changes.

### Sub-Role: Game Feel

I worked on camera responsiveness, quick-retry flow, and ability transitions so retries and movement feel smooth.

- **Intro follow camera:** added an `intro_level`-only 2D PushBox + distance-sensitive smooth catchup camera in [`world.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L29-L190) (adapted from Exercise 2's Obscura camera) dynamically clamped to the level's `Platforms` tilemap bounds and paused during cutscenes/dialogue.
- **R-key quick retry:** added a `retry` input action bound to `R` (`project.godot`), handled in [`_unhandled_input()`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L93-L101) with guards against cutscenes, death state, pause/Settings overlay, and key echo, and added it to the Controls list in [`settings_overlay.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/ui/settings_overlay.gd).
- **Ability feel fixes:** cancelled active Bat glide cleanly when triggering Frog or Hedgehog abilities and tuned `SHRINK_DURATION` in [`player.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/player/player.gd#L10).

### Contributions outside of roles

- **Code review and style/safety audit:** reviewed teammates' merged UI and VFX scripts (PRs [#55](https://github.com/wall-ucd/Wild_Card/pull/55)–[#57](https://github.com/wall-ucd/Wild_Card/pull/57)) against Godot's GDScript Style Guide in [`docs/CODE_REVIEW.md`](https://github.com/wall-ucd/Wild_Card/blob/3786beacc42d8eafafd98fbf4d7d02b864b5724e/docs/CODE_REVIEW.md) and pushed verified minimal fixes on the [`code-review-fixes`](https://github.com/wall-ucd/Wild_Card/tree/code-review-fixes) branch ([`3786bea`](https://github.com/wall-ucd/Wild_Card/commit/3786beacc42d8eafafd98fbf4d7d02b864b5724e)).

### Joint contributions

- **Levels, traps, and intro integration:** integrated my puzzle campaign (`level1`–`level10`) with M-Metz-01's intro cutscene, dialogue, traps, and rune doors, SM-GameDev's card UI, moving platforms, and level select, C28423's player movement/abilities, and mscoyle-ucd's killzones and spikes across PRs [#22](https://github.com/wall-ucd/Wild_Card/pull/22), [#31](https://github.com/wall-ucd/Wild_Card/pull/31), and [#53](https://github.com/wall-ucd/Wild_Card/pull/53).
- **Playtest bugfix:** fixed Level 1's unreachable final platform and jumpable spikes reported by SM-GameDev in [Issue #28](https://github.com/wall-ucd/Wild_Card/issues/28).

### Competency Claims

#### Claim 1: System Interrelations - Mastered

**GitHub Username:** chiaminyeh  
**Relevant Game System(s):** Campaign progression (`world.gd`), Level Select (`level_select.gd`), Intro 2D follow camera (`world.gd`), Quick-retry input (`project.godot`, `world.gd`, `settings_overlay.gd`), Player abilities (`player.gd`)

##### Claim

I am claiming Mastered in System Interrelations for connecting five teammate-owned systems across clean ownership boundaries in [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53) ([`eb8745f`](https://github.com/wall-ucd/Wild_Card/commit/eb8745fe86cdc3cfd53f929ccb491778c504021d)) so campaign progression, menus, camera tracking, retry input, and player abilities stay consistent without duplicating state.

##### Technical Approach

As teammates merged the intro cutscene ([PR #52](https://github.com/wall-ucd/Wild_Card/pull/52)), movement changes ([PR #51](https://github.com/wall-ucd/Wild_Card/pull/51)), and UI updates ([PR #50](https://github.com/wall-ucd/Wild_Card/pull/50)), several cross-system dependencies needed explicit boundaries:

- **Single source of truth for levels:** made [`world.gd.levels`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L3) the single list defining campaign order (`intro_level` → `level1`..`level10` → `MichaelLevel1` → `level_sean1` → `trap_test_level`), auto-wiring exits sequentially back to `menu.tscn` and updating [`level_select.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/ui/level_select.gd) to read from `world.gd.levels` so adding or reordering levels cannot desync the menu.
- **Scoped intro camera:** implemented a 2D PushBox + smooth catchup camera in [`world.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L103-L190) active only on `intro_level.tscn`. [`_compute_level_bounds()`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L163) derives bounds dynamically from the `Platforms` `TileMapLayer`, and `_process()` yields during cutscenes/dialogue (`_intro_cam_settling`) so fixed-camera puzzle levels are never affected.
- **Guarded `R`-key retry and ability handoff:** [`_unhandled_input()`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L93-L101) rejects retry while in a cutscene, dying, paused/in Settings, or on key echo, and [`player.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/player/player.gd#L236-L237) cancels Bat glide when activating Frog or Hedgehog so abilities do not leave stale flight state.

One tradeoff: keeping the intro camera and retry handling inside `world.gd` avoided extra scene-file merge conflicts late in the quarter, though extracting a separate camera controller node would be cleaner if more scrolling levels were added.

##### Development and Iteration

- Early level integration in [PR #9](https://github.com/wall-ucd/Wild_Card/pull/9) conflicted with scene layout and was reverted in [PR #11](https://github.com/wall-ucd/Wild_Card/pull/11); I separated the level scenes and portal transitions and re-integrated cleanly in [PR #22](https://github.com/wall-ucd/Wild_Card/pull/22) ([`4e64551`](https://github.com/wall-ucd/Wild_Card/commit/4e64551692fcc2bef04cff185744016a16c0bdb3)).
- Expanded to five levels with hazard/background fixes in [PR #31](https://github.com/wall-ucd/Wild_Card/pull/31) ([`99ebf0b`](https://github.com/wall-ucd/Wild_Card/commit/99ebf0bc242d2adc2bf6255b3ee1bf2bbf8f97bc)), then merged `main` after PR `#52` and unified all campaign wiring, intro camera, and `R`-key retry in [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53) ([`eb8745f`](https://github.com/wall-ucd/Wild_Card/commit/eb8745fe86cdc3cfd53f929ccb491778c504021d)).

##### Testing and Evaluation

Verified **8/8 PASS** in headless Godot 4.7.2 before merging [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53): `level_transition_test.gd`, `level1_playthrough_test.gd`, `duration_boost_test.gd`, `wizard_trigger_test.gd`, `settings_test.gd`, `intro_skip_test.gd`, intro camera dynamic bounds + level1 disable check, and `R`-key retry guards (cutscene, pause, echo). (As noted above, the automated tests were later removed from `main` to save space, so links point to commit `eb8745f`.)

##### Your Contribution

I wrote commit [`eb8745f`](https://github.com/wall-ucd/Wild_Card/commit/eb8745fe86cdc3cfd53f929ccb491778c504021d) (PR `#53`) connecting my levels with teammates' player, UI, and story systems. AI assisted with updating the headless test scripts and drafting documentation; I chose the integration boundaries and verified all 8/8 checks in Godot 4.7.2.

##### Supporting Evidence

- [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53) - Full cross-system integration and 8/8 headless verification results.
- [`world.gd` at `eb8745f`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd) - Campaign list, intro follow camera, and guarded `R`-key retry.
- [`level_transition_test.gd` at `eb8745f`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/tests/levels/level_transition_test.gd) - Automated campaign transition check.

#### Claim 2: Game Systems - Mastered

**GitHub Username:** chiaminyeh  
**Relevant Game System(s):** 10-level animal-card puzzle campaign (`scenes/levels/level1.tscn`–`level10.tscn`), intro follow camera (`world.gd`), playthrough verification (`level1_playthrough_test.gd`)

##### Claim

I am claiming Mastered in Game Systems for designing, scripting, and iteratively balancing *Wild Card*'s 10-level single-use card puzzle campaign (`level1`–`level10`) alongside an Obscura-derived 2D follow camera for the expanded intro level and an automated playthrough test.

##### Technical Approach

- **Puzzle progression (`level1`–`level10`):** designed each single-screen level around specific single-use card combinations (Frog super jump, Bunny double jump, Bat glide, Hedgehog dash, Mouse shrink, Cat speed) paired with moving platforms, spikes, rune keys/doors, duration boosts, and killzones, so players have to plan card order rather than brute-force jumps.
- **2D PushBox + smooth catchup camera ([`world.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/scripts/level/world.gd#L122-L190)):** adapted Exercise 2's 3D XZ `PushBoxCamera` (`_follow_axis`) and `PositionLockSmooth` distance-sensitive catchup into 2D XY for the wider `intro_level.tscn`, keeping the player smoothly framed without exposing out-of-bounds space.
- **Programmatic solvability checks:** wrote [`level1_playthrough_test.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/tests/levels/level1_playthrough_test.gd) to simulate beating Level 1 headlessly after teammate movement/hitbox tweaks.

##### Development and Iteration

- Started with a basic ascending-platform prototype in [PR #3](https://github.com/wall-ucd/Wild_Card/pull/3) ([`c10de1f`](https://github.com/wall-ucd/Wild_Card/commit/c10de1f5d43b5f97395e05692db7cc802e8cdfe9)), built the first five puzzle levels in [PR #31](https://github.com/wall-ucd/Wild_Card/pull/31) ([`99ebf0b`](https://github.com/wall-ucd/Wild_Card/commit/99ebf0bc242d2adc2bf6255b3ee1bf2bbf8f97bc)), and expanded to 10 puzzle levels with trap/mechanic integration in [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53) ([`eb8745f`](https://github.com/wall-ucd/Wild_Card/commit/eb8745fe86cdc3cfd53f929ccb491778c504021d)).
- When SM-GameDev filed [Issue #28](https://github.com/wall-ucd/Wild_Card/issues/28) ("First level unbeatable" — last platform too high and spikes jumpable without using the intended ability), I adjusted platform heights, spike placement, and `SHRINK_DURATION` so the intended solution works reliably while unintended skips are closed.

##### Testing and Evaluation

Verified Level 1 solvability and intro camera bounds automatically in headless Godot 4.7.2 via [`level1_playthrough_test.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/tests/levels/level1_playthrough_test.gd) and manual playthroughs across levels 1–10. One limitation is that only Level 1 has a scripted playthrough test; levels 2–10 rely on manual playtesting when movement constants change.

##### Your Contribution

I designed and built levels 1–10, adapted the intro 2D follow camera, tuned `SHRINK_DURATION`, and fixed Issue `#28`. The levels build on teammates' player abilities, card UI, traps, and moving platforms. AI assisted with writing `level1_playthrough_test.gd` and polishing this write-up.

##### Supporting Evidence

- [PR #31](https://github.com/wall-ucd/Wild_Card/pull/31) and [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53) - Five-level and ten-level puzzle campaign commits.
- [Issue #28](https://github.com/wall-ucd/Wild_Card/issues/28) - Playtest report and resolution.
- [`level1_playthrough_test.gd`](https://github.com/wall-ucd/Wild_Card/blob/eb8745fe86cdc3cfd53f929ccb491778c504021d/tests/levels/level1_playthrough_test.gd) - Headless Level 1 solvability test.

#### Claim 3: Versioning and Team Development - Developed

**GitHub Username:** chiaminyeh  
**Relevant Game System(s):** Puzzle campaign and integration branches (`level-scene-structure`, `puzzle-design`, `code-review-fixes`)

##### Claim

I am claiming Developed in Versioning and Team Development for using feature branches and pull requests across five merged PRs, recovering cleanly from a reverted integration PR, resolving a teammate-filed GitHub issue, and isolating late-quarter cleanup work off `main`.

##### Technical Approach

- Followed the team's feature-branch and PR workflow (never pushing directly to `main`), opening PRs [#3](https://github.com/wall-ucd/Wild_Card/pull/3), [#9](https://github.com/wall-ucd/Wild_Card/pull/9), [#22](https://github.com/wall-ucd/Wild_Card/pull/22), [#31](https://github.com/wall-ucd/Wild_Card/pull/31), and [#53](https://github.com/wall-ucd/Wild_Card/pull/53) for Ryan Wu to review and merge.
- Kept late-quarter style/safety refactors on a separate branch ([`code-review-fixes`](https://github.com/wall-ucd/Wild_Card/tree/code-review-fixes)) rather than risking merge conflicts on `main` right before submission.

##### Development and Iteration

- **Recovery from a reverted PR:** when [PR #9](https://github.com/wall-ucd/Wild_Card/pull/9) conflicted with scene layout and was reverted in [PR #11](https://github.com/wall-ucd/Wild_Card/pull/11), I isolated the level scenes and portal transitions and re-integrated cleanly in [PR #22](https://github.com/wall-ucd/Wild_Card/pull/22).
- **Issue tracking and conflict resolution:** fixed [Issue #28](https://github.com/wall-ucd/Wild_Card/issues/28) from SM-GameDev, synced `puzzle-design` onto `main` after PR `#52` (preserving teammates' Story Level, movement, and UI changes), and documented an 8/8 headless verification checklist in [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53).

##### Testing and Evaluation

All five PRs merged cleanly into `main`, and PR `#53` passed all 8 automated checks in headless Godot 4.7.2 before merge. Looking back, breaking `eb8745f` (26 files across levels, camera, retry, and tests) into smaller per-feature commits would have made the diff easier for teammates to review.

##### Your Contribution

I created all branches, commits, and PRs listed above and resolved Issue `#28`. Teammates reviewed/merged PRs and reported Issue `#28`. AI assisted with running verification checks and drafting this summary.

##### Supporting Evidence

- [PR #9](https://github.com/wall-ucd/Wild_Card/pull/9) → [PR #11 (Revert)](https://github.com/wall-ucd/Wild_Card/pull/11) → [PR #22 (Clean re-integration)](https://github.com/wall-ucd/Wild_Card/pull/22)
- [Issue #28](https://github.com/wall-ucd/Wild_Card/issues/28) - Teammate bug report and fix.
- [PR #53](https://github.com/wall-ucd/Wild_Card/pull/53) - Synced branch with explicit 8/8 verification list.

#### Claim 4: Code Standards and Review - Developed

**GitHub Username:** chiaminyeh  
**Relevant Game System(s):** UI (`card_display.gd`, `card.gd`, `back_button.gd`) and VFX (`time_slow_effect.gd`) audit & fixes (`code-review-fixes` branch)

##### Claim

I am claiming Developed in Code Standards and Review for performing a line-level technical review of merged teammates' scripts (PRs [#55](https://github.com/wall-ucd/Wild_Card/pull/55)–[#57](https://github.com/wall-ucd/Wild_Card/pull/57)) against Godot's GDScript Style Guide and defensive runtime practices, documented in [`docs/CODE_REVIEW.md`](https://github.com/wall-ucd/Wild_Card/blob/3786beacc42d8eafafd98fbf4d7d02b864b5724e/docs/CODE_REVIEW.md) with verified minimal fixes in commit [`3786bea`](https://github.com/wall-ucd/Wild_Card/commit/3786beacc42d8eafafd98fbf4d7d02b864b5724e).

##### Technical Approach

Reviewed `main` (`0d56ac2`) and addressed five concrete code-quality and runtime issues on [`code-review-fixes`](https://github.com/wall-ucd/Wild_Card/tree/code-review-fixes):

1. **Type mismatch (`card_display.gd`, `card.gd`):** `Card` declared untyped scalar `externScale = 1` while `CardDisplay.adjustCardPositions()` assigned a `Vector2` (`getScale() * Vector2.ONE`), working only because `externScale` lacked a type annotation. Typed `hoverScale: float` and `externScale: float = 1.0`, assigned scalar `card_scale`, and cached `getScale()` once per layout pass.
2. **Defensive null/zero-division & per-frame reset (`time_slow_effect.gd`):** replaced hard-coded `get_parent().get_node("Player")` with `@export var player: Player` + `get_node_or_null` fallback, replaced magic `1.31` with `@export var expiration_sound_lead_time`, guarded `Engine.time_scale` (`maxf(..., 0.001)`) and `screen_size > 0`, gated `_reset_effect()` so it stops firing every frame during death/cutscenes, and reset `_ending_started` / `_resume_sound_played`.
3. **Stale comment, tween stacking, and parent casting (`card.gd`):** updated a misleading comment on `decrement() -> void`, tracked `_shake_tween` so rapid invalid clicks kill the previous tween instead of stacking, and cast `get_parent() as CardDisplay`.
4. **Signals instead of `_process` polling (`back_button.gd`):** replaced per-frame `is_pressed() && is_hovered()` polling (and unused `delta` warning) with `BaseButton` signals (`button_down`, `button_up`, `mouse_entered`, `mouse_exited`) and `const PRESSED_LABEL_OFFSET_Y := 8.0`.
5. **Repo hygiene:** removed the accidentally committed temporary file `world.tscn2559840127.tmp`.

Tradeoff: I intentionally did not rename teammates' existing `camelCase` public methods (`setCanUse`, `addCard`) to `snake_case` late in the quarter so external scenes and callers would not break.

##### Development and Iteration

Branched off `main` (`0d56ac2`), recorded each finding with exact file/line citations in [`docs/CODE_REVIEW.md`](https://github.com/wall-ucd/Wild_Card/blob/3786beacc42d8eafafd98fbf4d7d02b864b5724e/docs/CODE_REVIEW.md), applied minimal non-breaking edits, and pushed [`code-review-fixes`](https://github.com/wall-ucd/Wild_Card/tree/code-review-fixes) for review.

##### Testing and Evaluation

Verified `res://menu.tscn` and `res://world.tscn` boot and run cleanly with zero script errors (`exit code 0`) in headless Godot 4.7.2 on [`3786bea`](https://github.com/wall-ucd/Wild_Card/commit/3786beacc42d8eafafd98fbf4d7d02b864b5724e).

##### Your Contribution

I performed the audit and authored `docs/CODE_REVIEW.md` and commit `3786bea`. AI assisted with scanning teammates' scripts against GDScript Style Guide rules, applying the diffs cleanly, and drafting the review document; I chose the scope/tradeoffs and verified headless runs in Godot 4.7.2.

##### Supporting Evidence

- [Commit `3786bea`](https://github.com/wall-ucd/Wild_Card/commit/3786beacc42d8eafafd98fbf4d7d02b864b5724e) - Full review diff and style/safety fixes.
- [`docs/CODE_REVIEW.md`](https://github.com/wall-ucd/Wild_Card/blob/3786beacc42d8eafafd98fbf4d7d02b864b5724e/docs/CODE_REVIEW.md) - Line-by-line audit report.

## Team Member 4: [Ryan Wu] ([@wall-ucd](https://github.com/wall-ucd))

### Main Role: Producer

### Sub-Role: Build and Release Management

### Contributions outside of roles: Made the trailer, added vfx and sfx to snail, changed how some abilities were handled (dash, double jump, and bat), added shuffled background playlist of music as well as main menu vs level music handling, fixed some bugs, playtested levels.

### Joint contributions

### Credits / Notes

City Girl is a California based music producer. Check out her music it's really nice. I asked her for permission to use the music and she said yes so big thank you to her.

GPT helped me figure out a lot of the file conflicts for merge requests I'm not gonna lie. Sometime I would sit there for an hour without any progress and then finally give up and ask GPT what the issue was. Is that cheating? Maybe. BUT LLMs are the future and I believe that eventually this practice will be commonplace. I DID NOT SIT HERE AND ASK GPT HOW TO CODE EVERYTHING. a lot of this took me HOURS to figure out and afterwards I felt pretty stupid. 

I used this [gdshader](// https://godotshaders.com/shader/za-warudo-shockwave-effect/) from online because I wanted the snail to have vfxs like Dio from JJBA part 3. I modified it because I found the inversing colors to be too distracting but a borrow is still a borrow.

### Competency Claims

#### [Versioning and Team Development] - [Mastered]

This started back when we were planning our roles. No one wanted to be producer so I decided to manage the team. I wrote a majority of the [initial plan document]([url](https://docs.google.com/document/d/1dqBrB4QJ2v_ioggGK_BymO60mUN70iB53w4pWliab7k/edit?usp=sharing)) while also planning ahead a few weeks to see what everyone would be doing. I organized the work into 4 weeks even though we had 5 weeks to account for variance. This would give us an extra week if we finished (which we did) to add features we wanted as well as iron out the issues in our current features. Every week I would send out a message telling everyone what was expected of them and what work needed to be done first so that other people weren't stuck due to not have a file they needed (dependency managing). I also set up the github page as well as the general file structure. Whenever someone was merging a branch into main, I was the one who would double check it and make sure there was no major conflicts as well as no game breaking bugs. [The commits page]([url](https://github.com/wall-ucd/Wild_Card/commits/main?after=d108b332dfebd5deb3e056c3c5155e770a7e5664+34)) is about 1/4 [just me]([url](https://github.com/wall-ucd/Wild_Card/commits?author=wall-ucd&after=d108b332dfebd5deb3e056c3c5155e770a7e5664+69)) merging people's branches into main. TLDR producer did his job by keeping everyone on track and making sure everyone had what they needed to work on their own parts. 

Here's some pics of communication 

<img width="1266" height="373" alt="image" src="https://github.com/user-attachments/assets/0caa35e5-7a99-425a-b86e-a1fab635bc93" />

<img width="1060" height="264" alt="image" src="https://github.com/user-attachments/assets/f840cf84-444d-42a4-8790-045ccce8592c" />

<img width="1254" height="885" alt="image" src="https://github.com/user-attachments/assets/84faf40e-3332-401f-a8a4-c8af23595077" />

<img width="1193" height="695" alt="image" src="https://github.com/user-attachments/assets/9468817f-24b4-4683-91e8-0d179142fd4d" />

#### [Debug and Testing] - [Mastered]
I fixed a lot of bugs. I'll show the commit list. Most of them are self explanatory but please look at them. I would find bugs in pull requests that got past the original developers and implement fixes. 

#####Some Funny Bugs I found

<img width="968" height="325" alt="image" src="https://github.com/user-attachments/assets/a965f61e-6c70-4c23-bbb9-a86bf17e3024" />

<img width="696" height="424" alt="image" src="https://github.com/user-attachments/assets/21f438ae-41d5-4571-a363-e5600c579b49" />

<img width="1053" height="127" alt="image" src="https://github.com/user-attachments/assets/e62d0825-c72a-4567-9a1d-1cddad6c7be4" />

<img width="1083" height="248" alt="image" src="https://github.com/user-attachments/assets/e611bf4f-9cc6-472a-a3b2-03cb437f4907" />

<img width="1075" height="102" alt="image" src="https://github.com/user-attachments/assets/9ffd7a7f-579e-4cd3-b3da-8284979063f0" />

#####Bugs I fixed

Bug where the tilemap only had 9 blocks
https://github.com/wall-ucd/Wild_Card/commit/bd4d16038b2cb0a762074290ed88fad2313c6b4f

Double Jump bug fix + the dash and speed boost fix
https://github.com/wall-ucd/Wild_Card/commit/432121e235286409234f66155d6fa6ce2f4044ed

Made level 5 playable
https://github.com/wall-ucd/Wild_Card/commit/f0cc131b70862cbbf61eab474b51799f54d9d325

Mouse Shrink was not binded to card useage
https://github.com/wall-ucd/Wild_Card/commit/7bc3a74bd81c99543e877265ac443a7bb52306d9

shorten the duration of the cat transformation so they are in sync. make the mouse transformation the same time as the duration of the shrink. added a way to track the most recent buff card. after using an ability card, transform back into the most recent buff card instead of a the owlet moster
https://github.com/wall-ucd/Wild_Card/commit/1d18578cfc02c2a7fc3d6e3750a9fb2a78b03e45

dialogue cleanup
https://github.com/wall-ucd/Wild_Card/commit/be1b0307b1946d71ef0a573a1729cbd2ae016c26

fixed card double usage bug. if you clicked on a card and had multiple copies it would select the card. Thus the next time you used space bar it would cause the card to be used
https://github.com/wall-ucd/Wild_Card/commit/2fbf415dba74dddf5dd5ae282a0cd0c28632f078

fix bug where retry would be pressed if you pressed spacebar after clicking it once
https://github.com/wall-ucd/Wild_Card/commit/98baa8bcfbd0d13543287265c87a2c2f10978465

fixed jump boost persisting even after the original frog jump happened
https://github.com/wall-ucd/Wild_Card/commit/7dbe763c00b14e83513586279af5076847817100

added DIO to snail. also fixed an issue where the click sound effect would play even when a card couldn't be played
https://github.com/wall-ucd/Wild_Card/commit/fd2adb8a36aa524bfa67cff8eac47f56ac06fd23

#### [Interaction Design] - [Mastered]

I added some juice. Call me the juicer.

Made the snail have sfx and vfx like Dio from JJBA. This made me so happy. It also made the snail really feel like it was slowing down time.
https://github.com/wall-ucd/Wild_Card/commit/fd2adb8a36aa524bfa67cff8eac47f56ac06fd23

Added SFX to the cards. Cards were originally silent and it felt like I was just clicking a button. The button giving feedback elevated the game.
https://github.com/wall-ucd/Wild_Card/commit/6f4a8f0963af95577cf45f28f5d01959377b47da

Made the timer in the UI functional. Some people like speedrunning so this is juice.
https://github.com/wall-ucd/Wild_Card/commit/9a190ec04e8f09d84b1c5f2cbb016730cdfdd3ce

shorten the duration of the cat transformation so they are in sync. make the mouse transformation the same time as the duration of the shrink. added a way to track the most recent buff card. after using an ability card, transform back into the most recent buff card instead of a the owlet moster. THIS IS COPY PASTE FROM EARLIER IN MY CLAIMS. The reason why this is relevant is because this change was made so that the gameplay would FEEL good.
https://github.com/wall-ucd/Wild_Card/commit/1d18578cfc02c2a7fc3d6e3750a9fb2a78b03e45

Added a separate playlist to play during the level (shuffled). This game is calm and relaxing, but if I was to listen to the main theme over and over again I'd probably close the game due to being tired of hearing the same song
https://github.com/wall-ucd/Wild_Card/commit/19542db8bd8d2dc81a158b7cedb873fbf4bec5d0

## Team Member 5: [Rowan Knox] ([@C28423](https://github.com/C28423))

### Main Role: Movement/Physics

I was responsible for developing most of the abilities used in the game.  
  
Player - Set up the player character script, and integrate all the abilities with it.  
  
Basic Movement - Horizontal movement and jumping, making sure the sprite flipped correctly, implemented quality of life features (Coyote time, jump buffering, dynamic gravity during jumps)  
  
Input - Implemented hotkeys for/during development  
  
Planning - Maintained a list of potential abilities and iterated on it  
  
Ability implementation - made 8 abilities (7 made it to game)  

### Sub-Role: Game Feel

Revision - Tested each ability and made changes according to feel, functionality, and integration with the game as a whole   
  
Ex. - Speed from speed boost, dash length, jump height, basic movement speed, wall jump horizontal distance   
  

### Contributions outside of roles

Made some modifications to death/respawn handling.

### Joint contributions

Quality of life features that I implemented recommended by Michael Metz.

### My Contributions/outside code declaration

I used the design pattern from project one, and used some of the code from character.gd, player.gd and command.gd, as well as file naming conventions. When I was uncertain about how to implement something I referenced godot documentation and forums.  

### Competency Claims

Claim 1: Interaction Design - Mastered   
  
Problem - The ability system  
	The game relies on abilities the player can collect and expend via cards to complete the level. In order to implement this, there needed to be a structured system to manage and activate abilities.  
   
Contribution - I designed and implemented 8 abilities, 7 of which were used in the game.   

This started from a planning phase, which included a starting list of potential abilities proposed by the group, separated into categories:  
  
Single use effects  
double jump  
glide  
shrink  
wall cling  
  
Extended effects  
jump boost  
speed boost  
  
The final version modified the jump boost into a high jump ability, and the wall cling was changed to an extended effect enabling wall jump. Glide and shrink were also made to last longer rather than being an on/off or brief event. Dash was added. Other than that implementation went as initially planned.  

My goal with the abilities were to have a variety of ways to navigate the world, with some intentional overlap between them to create player options. For example, high jump and double jump can both be used to accomplish the same jumps in some circumstances, but one might be harder or easier than the other.  
  
Evidence: The ability and player scripts. These show all the different implementations of the controls. The content I believe falls under interaction design because it dictates how the player interacts with the levels. The scope and complexity I believe falls under mastery.  
  
Player script:  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd  

Ability scripts:  
https://github.com/wall-ucd/Wild_Card/tree/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/commands  

Input binding for all the abilities I did:
https://github.com/wall-ucd/Wild_Card/blob/a7a8a370011449dd3b973c626d3778bce7062084/scripts/player/player.gd#L480-L487  

PRs making & changing these scripts:  
https://github.com/wall-ucd/Wild_Card/commits?author=C28423  
  
#### Claim 2: Game Systems - Mastered  
  
Problem - The ability system  
	For the ability system to work, there was a lot of maintaining and changing the state of the player character.  
  
Contribution - I implemented the time duration functionality for all the abilities I created, and most of the other code for them.    

A lot of the abilities need to be activated and then wear off after a certain amount of time. I had a lot of timer variables that I would subtract delta from if the ability was active, which was a fast and reliable way to implement this if not the most elegant. There are also a lot of variables changed by the command scripts to indicate ability activation.
  
Evidence: The ability and player scripts again. Player state was managed from the player script so that would be the primary evidence. I believe the content falls under game systems because it manages player states, relationships between abilities, and the overall process used to play the game.  
  
Player script:  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd  
  
Ability scripts:  
https://github.com/wall-ucd/Wild_Card/tree/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/commands  

PRs making & changing these scripts:  
https://github.com/wall-ucd/Wild_Card/commits?author=C28423  

#### Claim 3: Versioning and Team Development - Mastered  
  
Problem - Making the game as part of a team where people are modifying conflicting things.  
  
Contribution - Used git. I developed a few abilities at a time and made a pull request from a separate "player [branch number]" branch with the changes. Our established process was to work on our own branch then merge when weekly or other significant progress was made.  
  
Evidence: My pull requests, which show my sectioned progress.  
  
https://github.com/wall-ucd/Wild_Card/commits?author=C28423  
  
#### Claim 4: System Interrelations - Developed  
  
Problem - One ability needed to interact with level elements.  
  
Contribution - Worked to integrate ability with course design.  
  
Evidence: When the shrink ability wears off in a section where the full-sized player does not fit, the player dies. This is implemented through a “shrink death zone.” The integration of this zone with the shrinking ability I think falls under systems interrelations.  

PR that implemented this: https://github.com/wall-ucd/Wild_Card/commit/d87d4bfa78475ea19a1570c51266f4625ed139da  
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scenes/shrink_death_zone.tscn  
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd#L166-L170  
  
#### Claim 5: Code Standards and Review - Developed  
  
Problem - Producing readable code  
  
Contribution - In the course of the project I wrote code that other people later modified, integrated with other systems, or otherwise interacted with. I left comments during development to make functions or certain sections more legible to others who would interact with it when I thought it would help.  
  
Evidence: Player script, which has a few remaining comments from me and whose general structure hopefully demonstrates some level of code standards.  
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd#L35  
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd#L608  
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd#L82  
  
#### Claim 6: Evaluation and Iteration - Developed  
  
Problem - Abilities needed modifications based on feedback.  
  
Contribution - Made changes to ability and movement function based on team feedback and reported player feedback.  
  
Evidence: One example of changes made were adding coyote time and dynamic gravity to assist with making jumps easier, since that was reported as a challenge during playtesting. This provides a new iteration of the movement system based on a playtesting evaluation.  

PR that implemented this: https://github.com/wall-ucd/Wild_Card/commit/7f38717cdfadaf5a87bfa6635b1a9e2da41e36f3  
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd#L608-L614
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd#L83-L84  
  
https://github.com/wall-ucd/Wild_Card/blob/2ce21f7461182039f894bb43fd5e34a5cec07b29/scripts/player/player.gd#L389-L400  


## Team Member 6: [Sean McCarty] ([@SM-GameDev](https://github.com/SM-GameDev))

## LLM Usage:

I don't want to be redundant, so I'm putting this here at the top. I utilized Chat GPT for a lot of Godot-related, as well as Git-related questions. The implementation design was pretty much always my own, but I didn't always know the proper GDScript syntax or nodes to implement them, and digging through documentation is just a less efficient use of time.

## Main Role: User Interface and Input

My job was to implement the technical aspects of the User Interface.

- **Card UI** implemented a system for adding collected cards to the player's hand, with context-dependent usage restrictions. Main implementation: ([card_display.gd](scripts/ui/card_display.gd)).
- **Main Menu** implemented a menu system with a level select: ([menu.tscn](menu.tscn)).
- **Effect Duration Indicator** implemented a ring to display the remaining time for duration-based abilities like cat and mouse: ([effect_display.gd](scripts/ui/effect_display.gd)).

### Sub-Role: Gameplay Testing

Basically, I went to GDAC play-testing night and collected feedback.

- **Feedback Document** ([playtesting_front.png](docs/playtesting_front.png)), ([playtesting_back.png](docs/playtesting_back.png)).
- **Implementation of Changes** pushed some ([hotfixes](https://github.com/wall-ucd/Wild_Card/commit/7d355d61c8d8237569bbd1274154c87574430aa2)) during the play-testing session, as recent changes had messed some things up. Implemented the requested ([spike hitbox change](https://github.com/wall-ucd/Wild_Card/commit/6dc3263aca6d30387fe688b8a06e4f87006219a1)).

### Contributions outside of roles

- **Level Degign** designed and implemented ([level 13](scenes/levels/level_sean1.tscn)). This included updating the ([winter tilemap](assets/environments/seasonal/winter_world/tiles/terrain_16x16.png)) with more tiles as they were needed, and adjusting the level to curb the power of cheese strategies (not that I did a very good job at that :/).
- **Moving Platform Rework** created a ([new moving platform class](scenes/moving_platform.tscn)) to have more flexibility than the old ones (which can still be found as scenes with scenes in scenes/moving_platform\*.tscn. The old system depended on animations rather than code, and required making a new scene type for every variation. The new implementation is a single scene type, and allows simple modification of width, movement path and speed, hold time (which sadly goes unused), and level theme.

### Joint contributions

N/A

### Competency Claims

#### Competency Claim: [Versioning & Team Development] - [Developed]

**GitHub Username:** SM-GameDev
**Relevant Game System(s):** UI, Moving Platforms

#### Claim

I am claiming developed for this competency because I believe I demonstrated the ability to work collaboratively through github while carrying out good practices, like making commits small, using different branches when necessary, properly preparing my branches to be merged, and to updating teammates whenever an important change is made that will affect their workflow.

#### Technical Approach:

First and foremost, I tried to ensure that each commit I made implemented a specific change to the code, which could then be addressed with a commit message that is concise and to the point.<br>
I'll use some of my earliest commits as an example. When implementing the player's hand, I first created a scene for the card in ([this commit](https://github.com/wall-ucd/Wild_Card/commit/a475a42893dd967a84d0c8ec84435314219f65cc)). Then, I implemented dynamically adding cards to the hand ([here](https://github.com/wall-ucd/Wild_Card/commit/69415452549bd32fb4e76ea33062a804e344d34c)), and removing cards from the hand ([here](https://github.com/wall-ucd/Wild_Card/commit/76ba151a5cde23f27e42a7e25bb7209d6cbc58f7)). Even though all of these commits can be grouped under the same idea of "implement cards", each stage of the process required significant, distinct work. For example, adding new cards is mostly seperate from removing them, and vice versa. If you look at my commit history (linked in the contribution sections), you can see that I made a decent number of commits, which I hope counts for something.

As far as branches go, I mostly worked on things serially, so there wasn't much of a reason for me to create new branches most of the time. As a result, I mostly made my changes on the ([ui branch](https://github.com/wall-ucd/Wild_Card/tree/ui)). However, there was a notable time, for which this didn't apply. While I was making my level on the ui branch... ok, maybe in retrospect, doing level design on a branch called ui wasn't the best choice. I should've called it "sean's branch or something. Anyways, I found that the current platform implementation wasn't sufficient for what I needed for my level. I wanted to make the new platform implementation available to everyone as soon as possible, so it wouldn't have made sense to implement it on the same branch, as the rest of my changes would have to be merged as well. Thus, I decided to create a new branch just for Mr. Moving Platform, called... ([moving_platform](https://github.com/wall-ucd/Wild_Card/tree/moving_platform)). A fitting name, if you ask me. I was able to get these changes merged into main, while also merging them into my primary branch, so I could continue working on my level, while everyone else also had quick access to the changes I had made.

For pull requests, I tried to follow best practice, and fixed the merge conflicts with main before making PRs, which can be seen ([here](https://github.com/wall-ucd/Wild_Card/commit/b5a1b9b0e5a11b83d0f174ac2c6d754fb94471da)) and ([here](https://github.com/wall-ucd/Wild_Card/commit/13e6dc1a316cf657104fdcefb13f91bf96a54ed9)), for example. I also made sure to run the game to ensure that things still worked. *More on that last bit in the development and iteration section.* I tried to ensure that I was effectively communicating, which I did almost entirely through discord. Examples include the following messages:
![Message 1](readme_images/sean_discord1.png)
![Message 2](readme_images/sean_discord2.png)

#### Development and Iteration

While I was making some effort to ensure correctness before pushing changes, there was one time in which something slipped through the cracks. For my first ([PR I made](https://github.com/wall-ucd/Wild_Card/pull/47)) to incorporate my moving platform class, I realized shortly after that I'd broken something, so I closed it, let my team know that there was an error, and made another PR with the fixes. I was in a hurry to get this merged, that I wasn't sufficiently thorough in verifying that everything worked. I did learn my lesson, though, and did spend a bit more time on ensuring that nothing broke for future, such as in one of my most recent ([commits](https://github.com/wall-ucd/Wild_Card/commit/efe43cf5d0c5ebb3d8a6631fae1896b5216791c9)).

There was something else that changed over time. As the project came more to a close, I noticed I was making smaller, more frequent commits compared to the commits I was making at earlier points. My ([latest commit](https://github.com/wall-ucd/Wild_Card/commit/bd1df2e835cdebe14bf3f46dde7fa863024c6763)) literally changed two lines of code. There came a bit of a shift, as the project was entering its final stages, where it no longer made much sense to make commits containing changes to many lines of code. New content wasn't really being added, and changes become more a matter of smaller tweaks and bug fixes.

#### Testing and Evaluation

Most testing of commits came from going through a couple of levels of the game, especially ones that would incorporate some of the changes made. Of course, there's also pull requests, which require another pair of eyes to verify that changes are correct and don't break everything. I didn't make any rigorous tooling for testing here, and fixed errors as they came up through natural gameplay testing.

#### Your Contribution:

A full list of commits I made can be seen ([here](https://github.com/wall-ucd/Wild_Card/commits/main/?author=SM-GameDev)).<br>
I did ask ChatGPT some questions about how git and github operate. A specific example is this: "If you're working on the main branch locally, and pull origin/main, does it overwrite your changes, or is it similar to merging?". This class has been my first time actually using git beyond a simple "git clone", so I had quite a bit to learn.

#### Supporting Evidence

I already included the evidence I wanted to talk about in their corresponding sections above.

### Competency Claim: [Evaluation & Iteration] - [Developed]

**GitHub Username:** SM-GameDev
**Relevant Game System(s):** Card UI, Effect UI

#### Claim

I am claiming developed for this competency because throughout the course of the project, I made multiple decisions to tweak some aspects of the game I had previously implemented. Specifically, the Card UI and Effect UI were changed because they presented issues at the time. I believe that the soultions I implemented did alleviate those issues to an extent.

#### Technical Approach:

The card UI, referred to internally as CardDisplay, implementation found ([here](scripts/ui/card_display.gd)) works by instantiating preloaded scenes that build off of from the base ([card class](ui/scripts/card.gd)). When new cards are added, it checks whether or not a card of that type is already in the hand, and just increments the existing card's quantity value. Otherwise, a new card is added, with all of the baggage that entails (including connecting the card's pressed signal). When a card is used, its quantity is decremented, and if it reaches 0, it is removed from the hand. All updates to the hand come through the ([SignalManager](signal_manager.gd)). When the hand size is changed, the member function "adjustCardPositions" is called, which does exactly what you would expect. When the number of cards is greater than 3, the cards are scaled down.

The ([EffectDisplay](scripts/ui/effect_display.gd)) generally works in the same general way as the card manager. The important distinction for this claim is that the effect display doesn't scale the effects depending on the number, and it is visually represented by a ring on top of a semi-transparent black circle. The ring spans a ratio of the full 2PI radians, dependent on the callback function passed from the player in its initialization. Basically, this function just divides the current duration of the corresponding ability with its maximum duration.

#### Development and Iteration

Initially, the card display didn't have the cards shrink. This was fine at first because of a few reasons. First, when the cards were ([first implemented](https://github.com/wall-ucd/Wild_Card/commit/a475a42893dd967a84d0c8ec84435314219f65cc)), they were significantly thinner than they are now, meaning they took up less horizontal space. Secondly, no levels in the game (outside of the debug level for testing) allowed the player to hold very many cards at a time. This issue was brought up in the context of somebody playtesting the level I had made, level 13 of the game. In this level, the end of the level requires venturing to the bottom-left of the level, which, inconvieniently, is where the cards are. Initially, I had just intended to design my level in such a way that players won't have too many cards by the time they reach that spot. Unfortunately, you shouldn't estimate the capabilities of the player to ignore your meticulous game design, and blow your level right open. I could have kept trying to tweak the level, but this would have been a band-aid fix to a real issue. I had toyed with the idea of making the cards translucent when the player was beind them. A problem with this implementation is that the cards are kind of an important part of the game. They should be easy to use at all times. That's when I decided to scale down the cards, which I did in ([this commit](https://github.com/wall-ucd/Wild_Card/commit/0db85377e0552370734daf63eac93c72971bac08)). The more cards are in the hand, the smaller each card becomes. There were concerns with smaller cards being harder to press, but I don't personally think that ended up being much of an issue.

For the first iteration of the effect display, each ([EffectBar](scripts/ui/effect_bar.gd)) only drew a ring with its designated color. This is great and all, but try figuring how much time your yellow speed boost has on a light green background while moving through the level. It just didn't work very well. I ([changed](https://github.com/wall-ucd/Wild_Card/commit/f3f344f65c1074ce82026537bd226010a81c62cb)) this to have a background. Here, I experimented for a bit with different styles. An opaque black background just looked bad and a white background didn't really fix the contrast issue. A transparent black background is what I settled on in the end. Unfortunately, I still don't think the UI is perfect. It's anchored to the left of the screen, above the card display, but this means that the player needs to split their attention between the player and the indicator during gameplay, which isn't ideal. I had thought up an approach that basically mimics the stamina meter from Breath of the Wild, or maybe more like the ability cooldowns from the game Bopl Battle, where the cooldown would hand above the player's head. Unfortunately, changing this system wasn't the top priority at the time, and this change could have presented its own problems to contend with. For example, this new system might block visibility while the player's trying to make a jump. This is probably the approach I'd go with given more time for polish.

#### Testing and Evaluation

When implementing the shrinking change to the card display, I tested it on my own level, as that seemed to be the most egregious, with the entrance to the end area able to be obstructed by the cards. I made sure that the scaling of the cards ensured that a player would reasonable be able to see by the time they reached that final region. I also generally played the game quite a bit after the change. For most levels, which don't give the players many cards at once, this change wasn't really applicable, so levels 12 and 13 were pretty much the only levels I had for testing, and the solution seemed to work well enough in that context.

When implementing the effect bar, I went to the debug level, spammed the effect cards, and checked that things worked. They didn't for quite a while, but once each implemented animal was properly showing its meter (including hedgehog at the time, but its meter was, understandibly, later removed), I felt things were working properly.

#### Your Contribution:

Again, I did make some use of chat GPT here. For example, Godot doesn't have a build in ring drawing function, because I guess the devs are cowards or something, so I asked ChatGPT how you would do this. However, most of the work was done myself. Here's the ([original commit](https://github.com/wall-ucd/Wild_Card/commit/0a3d0a3252a8660de4acb954f844912e239d151c)) for the effect bar, and the other commits are also listed above. Try to ignore the fact that I also added the game logo in this commit. Forget about the developed claim in versioning I guess.

#### Supporting Evidence

I already included the evidence I wanted to talk about in their corresponding sections above.
