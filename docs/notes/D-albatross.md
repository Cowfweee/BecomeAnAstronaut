# Agent D notes: launch, the Albatross, docking, the Sparrow bay

Started 2026-12-22. Priorities after the 19:10 update: ring camera, bed/corner
Z-fighting, lived-in rooms + Sparrow bay, launch screens + black cylinder,
text boxes clipping, title black box, Jupiter lighting.

## World changes
- `Workspace.School.Halley.Wheel`: every `Ring bay`, `Port glass`, `Ring glow`
  and `Room sign` part that does not collide now has `CanQuery=false` (550
  parts), so the camera guard's spherecast no longer hits the moving floor and
  ceiling chords of the wheel.
- `Wheel` `Bulk` (bulkhead walls with doorways) and `Ladder` meshes:
  `CollisionFidelity` Box -> PreciseConvexDecomposition (64 parts). With Box,
  the doorway counted as a solid block for camera rays, so the camera slammed
  to 0.5 studs behind your head every time you walked through a door, then
  slid back out over a second. That was the "jumps and snaps with every step".
- `Wheel` `Bunk` (4): the blue outline mesh (`...131409394202022`) was 0.5
  thick and overlapped the bunk face plate, so their inner rims Z-fought. Now
  0.12 thick and wholly in front of the plate (world z offset 4.36).
- `Halley.Ring floor strip` (the invisible flat walking floor) raised 0.15 so
  feet stand on the new room floors.
- New `Wheel.Rooms` (everything in it rolls with the wheel):
  - `Floors`: a floor of its own for each of the ten rooms, 138 short flat
    pieces that follow the curve (top 0.15 above the old floor): airlock
    diamond plate, galley ceramic tiles, engine gallery plate, gym rubber,
    garden wood planks, lab marble, quarters carpet, stores concrete, flight
    deck metal, lounge warm carpet. This also hides the one blue runner that
    went all the way round and made it read as one corridor.
  - `Quarters props`: a half-drawn curtain in each crew member's colour on
    every bunk, photos inside each bunk, things on each bed (hoodies, game
    controller, headphones, football, Case's tablet, a book), laundry bag,
    sneakers, a guitar, a crossed-off calendar and a "quiet hours" note over
    the benches, name notes on the lockers, a warm lamp.
  - `Galley props`: mugs, plates, food pouches and hot sauce on the mess
    table, a chore board, a velcro pantry wall of food pouches, a coffee
    machine and a bowl of tomatoes from the garden on the counter, a lamp.
  - `Lounge props`: blanket on the bench, cushion, books and a mug on the
    games table, a full bookshelf, a movie-night poster, two bean bags, a
    potted plant, a lamp.
  - `Lab props`: microscope, glowing sample tubes, notebook, a glovebox with
    glove ports, a whiteboard with the Europa sample plan, a lamp.
  - `Gym props`: yoga mat, water bottle, towel on a treadmill, kettlebells,
    exercise bike, run log board.
  - `Stores props`: labelled supply boxes (food by month, filters, spare
    parts, medical, batteries, socks), cargo net, inventory sheet.
  - `Flight deck props`: mugs, sticky notes, family photo, a little plush.
  - `Airlock props`: "SPARROW BAY S-1 / S-2" signs over the two -z windows,
    hazard stripes either side of the ladder, a helmet, an EVA checklist.
  - `Sparrow bay` (Model): a hangar pod built onto the -z side of the airlock
    room, seen through two windows: deck with pad markings, walls, ceiling
    lights (tagged RingGlow), closed outer doors with warning stripes, two
    parked Sparrows (`Sparrow3` at scale 2.4) on cradles at S-1 and S-2, and
    the Jupiter lander (`Lander20` at scale 2.6) stowed behind them on a pad
    marked LANDER.
- Bay 31 (the airlock room's other half) used the windowless `SegWall` bay;
  it is now a copy of bay 1's `SegWin` bay with its two port glasses, so the
  Sparrow bay can be seen from both sides of the ladder.

### For agent F (Jupiter lander)
The lander is stowed at `Workspace.School.Halley.Wheel.Rooms["Sparrow bay"]["Stowed lander"]`
(the old `Lander20` mesh). If you build a new lander model, replace that
model's contents in place (same spot, centred on the LANDER pad, about 17
studs wide); the wheel script picks up anything under `Wheel` when the game
starts.

## Script changes
- `ReplicatedFirst.SchoolClient` `say()` (every speech bubble in the game):
  bubbles are now `AlwaysOnTop`, so they never cut into walls or furniture,
  and a per-frame ray from the camera to the bubble hides it while something
  opaque stands between you and the speaker.
- `ReplicatedFirst.Mission` beat 25: the black `Stage ring` at the top of the
  second stage is hidden once you are in space with the rest of the upper
  stage, so the black cylinder no longer hangs round the engine and breaks
  off at orbit.
- `ReplicatedFirst.Title`: the floating book that read as a black box beside
  the logo was already removed (comment in the script) before I got to it.

- `ReplicatedFirst.Mission` `cockpit()` (beat 25): the left and right launch
  screens moved in and up (x 3.02 -> 2.5, y -0.95 -> -0.45, yaw .42 -> .3,
  size 2.62x1.92 -> 2.4x1.76). The middle screen is unchanged.
- `ReplicatedStorage.Flight` `F.sparrow` damage: the fire emitter is now a
  fast pale jet of venting gas (smoke texture, narrow, quick); smoke and
  sparks unchanged. (G's request: no flames in space.)

## Checklist status
Studio's 3D view stopped drawing after the restart (blank Edit and Client
screenshots, even of the school at the origin; only GUI draws), so nothing
below was checked by eye. Checks were by query and by measuring in a playtest.

- Camera jumping/snapping in the ring: DONE. Cause found and measured: camera
  distance logged every frame while walking through a doorway went 11.0 ->
  0.5 -> slowly back to 11 (Bulk meshes had Box collision, filling the
  doorway for camera rays). After the fix the same walk logs a steady 11.0 /
  4.43 height for the whole walk through the doorway. The moving bay
  floor/ceiling chords are also out of camera queries.
- Bed Z-fighting: DONE by geometry (the outline no longer overlaps the bunk
  plate); not seen on screen.
- Corner Z-fighting between areas: PARTLY. The new room floors sit above the
  old floor strips (which overlapped within 0.02), but the bulkhead/wall
  corners were not checked visually and nothing was changed there.
- Real rooms that look lived in, Sparrow bay: PARTLY. Every room has its own
  floor and a set of personal/working props (see world changes), the bunks
  have curtains and personal things, and there is a Sparrow bay with two
  Sparrows and the stowed lander behind two windows. The ring is still one
  loop of rooms joined by bulkhead doors (no side rooms off a corridor), the
  crew cabins are not separate rooms, and the hangar can only be looked into,
  not entered. Props were checked by query not to sit inside furniture
  collision boxes (3 found and moved); wall distances are estimates, so some
  wall-mounted boards may sit slightly off the wall.
- Launch screens clipping: DONE by measurement. Built the cockpit mesh with
  precise collision and cast rays from the camera point to a 5x4 grid on each
  screen: the old side screens were 30% hidden behind the cockpit, the new
  ones 0%. Not seen on screen.
- Black cylinder at staging: DONE by query (it was the black `Stage ring`
  left with the upper stage); hidden now. Not seen on screen.
- Solar panels unfolding while boosting; engine exposed after the fairing;
  Earth's look: NOT DONE (out of time; lower priority in the 19:10 order).
- Docking harder/better with thruster sounds: NOT DONE (skipped per
  coordinator).
- Outside airlock look: NOT DONE.
- Text boxes clipping: DONE for every NPC speech bubble (all go through
  `say()` in SchoolClient). Tested in a playtest: bubbles are AlwaysOnTop and
  a bubble whose speaker was behind a wall from the camera was hidden while
  one in plain view showed. Mission's own dialogue is screen UI and was not
  affected.
- New Sparrow model: NOT DONE (skipped per coordinator); the bay uses the
  existing `Sparrow3` mesh.
- Title black box: already removed by someone else before me (verified in
  the Title source).
- Jupiter lit by two suns / dark middle strip: NOT DONE. Looked at
  `Planet.build` (8 octant meshes, Sand material) and the space Mood (one
  sun, EnvironmentDiffuseScale 0); could not find the second light without
  seeing it, and the viewport would not draw.
- Sparrow damage fire -> venting gas: DONE (script edit, loadstring checked;
  not seen on screen).
