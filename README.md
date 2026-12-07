# Sailfish Snake

A portrait and landscape Snake game built with Qt Quick and Sailfish Silica.
The home screen links to the game, settings, and about page. Use the left
virtual joystick, the enlarged arrow pad on the right, or swipe the board to
steer; board-tap steering is optional in Settings to prevent accidental turns.
Pause and confirmed restart are available in the top bar. Eat
the food to grow and avoid the walls and your tail. Choose classic walls,
wraparound edges, or a maze with wider passages. The playfield has 17 x 23 cells
in portrait and 23 x 17 in landscape, using the same number of cells; custom
map walls are scaled to fit. A subtle cell grid helps track the snake. A
statistics and awards page tracks records and unlock dates,
with an option to reset them. Settings include sound, separate 8-bit menu/game
music, vibration, adjustable wall-warning time, speed, custom snake color,
several themes, and English or Finnish text. A minutes-and-seconds timer tracks
each round; choose from the original soundtrack or three additional 8-bit
loops for both the menu and game. Map-specific records are saved
between sessions. Apples grow the snake, bananas award bonus points, trees
grant one escape grace, and bright stars grant temporary invincibility.
Background music can also be toggled during a game. The Sailjail profile requests
only Audio; settings and game records are stored in the app-specific configuration
directory.
Keyboard arrows or WASD control the snake; Space or Escape pauses the game.
Difficulty presets, custom map editing, map-specific top-ten scores, 25/50/100
segment snake awards, and victory fireworks are also available. Restarting a
game asks for confirmation. The Sailfish cover page shows an autonomous bot
playing a small Snake demo without affecting the active game or its records.

## Build and install

Build the RPM with the Sailfish OS SDK from this project directory:

```sh
sfdk build
```

Install the generated RPM on a connected Sailfish device or emulator with the
SDK, then launch **Snake** from the app grid. Alternatively, open
`harbour-sailfishsnake.pro` in the Sailfish IDE and build/deploy to a configured
device.

The project requires the Sailfish SDK, Qt Quick, and Sailfish Silica; it does
not include or assume a bundled SDK.
