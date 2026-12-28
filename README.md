# Doors That Stay Open

Project files for tutorial 17.1 of the Godot 4 series by Phaix on YouTube (https://www.youtube.com/@Phaix).

Doors that stay open behind you, and an enemy that throws open the next door too, for a game like Roblox DOORS in Godot 4.
A door that closes two rooms behind you and waits until the camera can't see it, a frustum check with eight corners of a box, and an Overload that opens a shut door, lets the level build the room behind it and is gone after that room.

Until now, every door closed right behind the player, to hide the hole the removed rooms leave. Now the level keeps one more room and closes the door before it. The door asks the camera with get_frustum() if the space it swings through can be in the picture, and it closes only when it can't. In step 2 the Overload opens the next shut door at the middle of the last room. The door sends its opened signal, the level builds the room, and the Overload goes through that one extra room. A locked door stops it, so you still need the key.

## Steps

Every step of the video is its own folder in `steps/`, the exact state at the end of that
part. Open the project in Godot 4.7, then open `steps/<step>/main.tscn` and press F6 to run
that step. The project's main scene is the final step.

| Folder | Part of the video |
|---|---|
| `steps/step_00_start` | Starting point (the final state of tutorial 17) |
| `steps/step_01_doors_stay_open` | Step 1 - Doors stay open |
| `steps/step_02_the_next_door` | Step 2 - The next door |

## Controls

- W A S D or the arrow keys walk, and so does the left stick of a gamepad.
- The mouse or the right stick looks around.
- Space or the A button jumps.
- Esc gives the mouse back, and a left click captures it again.
- Hold Shift, or hold the left stick pressed in, to walk slowly.
- V or the left shoulder button shows your body from a second camera above the door, and V again gives the view back.
- Tab or the Back button shows and hides the map.
- R or the Y button starts the run again on the same seed.
- N or the right shoulder button starts a run on the next seed.
- T opens the seed box: type a seed and press Enter to start a run with it, or press Esc to close the box and change nothing. While the box is open, every other key you press goes into it.
- C or the X button copies the seed to the clipboard.
- F3 shows and hides the gizmos: the box of every planned room and its markers, drawn through the walls.
- F4 lifts the camera above the rooms to watch the generator, Enter plans the next room while you watch, and F4 again gives the view back.
- O or the Start button opens the settings. In them, the arrow keys, the d-pad or the left stick move between the rows, left and right change a volume, Enter, Space or the A button turns an effect on or off, and O, Start or Esc closes them.
- Near a closet or a bed, E hides you, and E again brings you back out.
- After a death, E gets you back up once per run, at the entrance of the room you died in.
- Near a dresser or a cupboard, F opens the one you face, and you take what lies inside; F again at an open container takes an item that stayed inside once a slot is free.
- Near a painting hook, F swaps what hangs on the hook you face with what is in your hands: it takes a painting down, hangs the one you carry, or swaps the two.
- A gallery's door opens when every painting hangs in its own outline; until then, walking into it only rattles it, and its hooks stay fixed once it is solved.
- The keys 1 to 5 use the item in that slot: the flashlight's key turns its beam on and off, a battery's key fills its charge, the lighter's key lights it and puts it out, and the vitamins' key heals you and makes you walk faster for ten seconds.
- In a dark room the Snapper can come behind you: turn and look straight at it within a second and a half, or it bites; hiding sends it away.
- When every lamp flickers, the Overload is on its way: press E at a closet or a bed and stay inside until it has passed, and walk on when the light is back; whoever is not hidden when it goes through the room is dead.
- Walking into a locked door you have no key for uses a lockpick from any slot; the lockpick's own number key does nothing.
- While you hide, while you are dead and after the run is finished, F does nothing; while you are dead and after the run is finished, the number keys do nothing.

## Tests

```sh
godot --headless --path . -s res://tests/run_tests.gd
```

## Support

Support the channel: https://ko-fi.com/phaix or https://github.com/sponsors/schemann

## License

Code and scenes: MIT (see LICENSE).
The figure and its animations: Animated Characters Protagonists by Kenney (www.kenney.nl), CC0, see character/License.txt.
The sounds: RPG Audio (https://kenney.nl/assets/rpg-audio), Impact Sounds (https://kenney.nl/assets/impact-sounds) and Foley Sounds (part of https://kenney.itch.io/kenney-game-assets) by Kenney (www.kenney.nl), CC0, see sounds/CREDITS.md.
