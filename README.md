# Fat Cat Chase (test build 0.4)

A side-scrolling clicker by **Shadrack Games**. The faster you tap, the faster
the cat runs. Catch rats, get fat, and the owner pays you in treats. Five bosses
have cut her Golden Cheese in five, and the cat wants it back.

Every rat in a row pushes the score up: x2, x3 and on. Bumping into things costs
half a heart, a rat that gets away costs a whole one. There are forty levels in
five worlds, each at its own hour and in its own weather. After level 1-3 the
endless mode opens, **Midnight feast**, with a leaderboard. For now that board is
a trial: it lives on the phone, for everybody who plays on that phone.

Made for **Godot 4.8**. No plugins needed.

## Get it on your Android phone

1. On the phone, open **Releases** on the page of this repository.
2. Tap **Fat_Cat_Chase.apk** and open it when it has arrived.
3. Android asks once whether this app may install other apps. Allow it, go back
   and tap **Install**.

It needs Android 7.0 or newer. This is a test build, so Google Play Protect may
ask if you are sure.

## New in 0.4

- A new icon.
- The cat, the mice and the owner are drawn and animated again.
- Forty levels instead of twenty-five, with a new map. What you had finished
  stays finished.
- Shelves to climb and to clear, toasters and awnings to bounce on, gaps to jump,
  things that roll and rocks that fall, a bubble that takes the next bump, and
  one treat rush in every world.
- Morning, sunset, night, rain, snow, thunder and northern lights.
- Eleven more pages of story.

## A new build

Every change you save in this repository makes a new app by itself. Watch it
under **Actions**. Four pretend phones install it first and play it: an ordinary
one, an old one, a small one and a tablet. Only when all four got through does the
file under **Releases** become the new one, about twenty minutes later. The
pictures they took are kept with the run.

A new build normally installs over the old one and keeps your progress. If
Android says the app was not installed, uninstall the old one first. That
happens when no build was made for a week, or when it came from another branch:
GitHub then makes a new test key. Your progress in the game is lost that way.

You can also open the folder in the Godot 4.8 editor, on a computer or with the
**Godot Editor 4** app on the phone, and press play there.

## Controls

| | Phone | Keyboard |
|---|---|---|
| Run | tap anywhere, fast | Space |
| Jump | JUMP, or flick up | Up |
| Come down fast | flick down | Down |
| Toy | TOY, when its ring is full | X |
| Pause | top right, or the back button | Esc |

Settings has **Hold to run** for anyone who can't or doesn't want to tap fast.

## Where things are

| | |
|---|---|
| `game/data.gd` | every number worth changing: mice, levels, toys, prices, modifiers, clothes |
| `game/chase.gd` | the rules of a chase, without any drawing |
| `game/chase_view.gd` | what a chase looks and sounds like |
| `game/backdrop.gd` | the worlds: scenery, floors, the hour and the weather |
| `game/cat_art.gd` | how the cat moves |
| `game/board.gd` | the leaderboard. Only this file has to change when there is a server |
| `game/story.gd` | every word of the story |
| `game/story_art.gd` | the pictures at the start and after each boss |
| `game/story_bits.gd` | the pictures between the levels |
| `game/intro.gd` | Shadrack, the fox at the start |
| `game/main.gd` | screens, lessons, saving, the back button |
| `game/ui/` | one file for each menu |
| `art/`, `sound/`, `fonts/` | sprite sheets, effects, music, lettering |
| `drawings/` | the code that draws the sprite sheets and makes the sounds. Not part of the app |
| `tests/` | bots that play the game. Not part of the app |
| `web/` | the page around the game when it runs in a browser |

## Tests

```
godot --headless --path . --import
godot --headless --path . --script res://tests/bots.gd -- quick
godot --headless --path . --script res://tests/bots.gd -- fuzz
godot --headless --path . --script res://tests/bots.gd -- why 16 21      # why do people lose there?
godot --headless --fixed-fps 60 --path . res://tests/flow.tscn -- campaign
godot --headless --fixed-fps 60 --path . res://tests/flow.tscn -- monkey 1
godot --headless --fixed-fps 60 --path . res://tests/flow.tscn -- jumping
godot --headless --fixed-fps 60 --path . res://tests/flow.tscn -- saves
godot --headless --fixed-fps 60 --path . res://tests/flow.tscn -- board
godot --headless --fixed-fps 60 --path . res://tests/flow.tscn -- endless
python3 tests/phone.py Fat_Cat_Chase.apk pictures 540x1200 210     # needs an Android emulator
```

## Credits

© 2026 Shadrack Games. All rights reserved: please don't copy, sell or upload
this game or its pictures without asking.

Pictures, sound effects, music and the fat lettering were made for this game.
Menu text is DM Sans, under the SIL Open Font License (`fonts/DMSans-OFL.txt`).
Godot Engine is under the MIT licence: https://godotengine.org/license
