# Agent A notes: school, playground, college, training

Studio id 9e4996a9-c5a9-41d8-98ee-06f32b5dacd0. All script edits are small exact
replacements in `ReplicatedFirst.SchoolClient` via UpdateSourceAsync; each checked
with loadstring.

## Script changes (SchoolClient)
- Wet floor signs / cones (`topple`): no longer hide the sign and throw a clone
  (the clone fell through the floor, so the middle sign "disappeared"). The real
  model now tips over onto the floor in the direction you ran, slides 2.4 studs,
  lies there, and stands back up once you are 16+ studs away and 7 s have passed.
  `knocks` records each sign's floor height; retrigger allowed 1.5 s after it is up.
- First chase (stage 2, Hall B): three frozen tutorial beats (`BEATS`, `lesson`).
  Player anchored, bullies frozen mid-stride (`paused`), big centred card with
  keycaps and a draining timer bar: 1) "RUN! Hold SHIFT to sprint" at the end of
  the reveal, 2) "SLIDE UNDER: while sprinting press C" when you pass X<1 (before
  the shutter at X=-11), 3) "JUMP THE WATER" at X<-24 (puddle -45..-33). Momentum
  is restored after each beat. Touch devices get text without keycaps. Beats run
  once per session (reset with the menu).
- Second chase (stage 6): `hard=true`; bullies 21.6 speed (was 20.6), home in on
  you from 18 studs (was 9) with lead on your velocity, throw more often and
  tighter, catch radius 3.6 (was 3).
- Monkey bars (all): reaching the end now pops you up 18 and forward 5 (was 34/13)
  and caps walk speed at 5 for 0.5 s (`barLand`), so sprinting off the end of the
  first training bar lands you on the island instead of launching you past it.
  Jump-release is 30 up / 8 forward (was 42/14).
- Training race (stage 16): rivals now run one lap of a new running track around
  the course (`TRACK`), at about 21-23 studs/s instead of creeping along the road.
  Name tags JOE / JYNXZI / SPEED over them during stage 16; the HUD progress dots
  are labelled JOE, JYNXZI, SPEED, YOU; run animation speed 1.45; hint "RACE: Beat
  Joe, Jynxzi and Speed round the track to the finish" (key changed from "run",
  which the chase already used so the race hint never showed). Rivals list ignores
  `Rival`-tagged models outside Workspace.School (agent B's TMP_B_ copies broke the
  `#rivals==3` check).
- Crawl charges: each charge's red lamp blinks fast when the ring warns and
  pulses slowly otherwise.
- Telescope room (stage 14): hint now "FIND JUPITER: Step aside to the big wheel by
  the wall and turn it"; a gold pulsing Highlight on the dome crank wheel and a
  "TURN THE WHEEL" billboard with a bobbing arrow until Jupiter is found.
- Star projector: on by default (room lights at 12%, stars visible); the button
  reads "Switch off".

## World changes
- Workspace.School.Observatory: compass letters and azimuth marks rotated 180
  degrees about the floor centre (620,-889): N now at -Z, E at +X (matches the sun:
  ClockTime 15, latitude -38, sun in the north-west).
- Kepler Hall: Bush x4, Orrery Model planet x9, Orrery sun, Planet ring now
  CanCollide. Campus green: Bush, Tree trunk CanCollide. Lecture hall: Hall planet,
  Planet ring CanCollide.
- Playground.Trail sign: arrow now points straight ahead (up arrow).
- Obstacle course: new Model "Running track" (oval, 5 wide, 3 lanes, centre X 2200,
  straights X 2177.2 / 2222.8 from Z -480 to -664, bend radius 22.8, start/finish
  checkers at Z -480). Rival Tall/Wide/Quick moved to the start line.
- Obstacle course Dirt charge (Blast) x8: each now has a "Charge" model: olive
  casing with yellow bands, pressure cap, red lamp, det cord to a stake with a
  yellow "BLAST ZONE" flag.

- Cafeteria (the "shop room geysers" are the three soup geysers here): Soup
  geyser 1-3 rebuilt: the ball cluster on a plain cylinder is gone; now a glassy
  soup column with a lighter core, a crown of 14 thin splash wedges, a droplet
  spray and steam (ParticleEmitters on an attachment in Hit), plus a static
  "Geyser boil N" bubbling ring on the soup surface that marks each spot.
  Hazard timing (Sweeper Kind=slide) unchanged.
- Kepler Hall: new Model "Back wall posters", 5 posters on the far wall
  (x 591.5, 597, 602.5, 613, 627; z -667.5): Visit Jupiter, Rocketry Club,
  Star Night, Physics 101, The Moon (SurfaceGui gradient + emoji + jokes).
- Playground monkey bars: Bar header x2 CanCollide off (could stand on them);
  Play tower 3's railing on the side the bars leave from removed (5 parts); new
  "Bar landing" pads at both ends, aligned with the diagonal bars, so the bars
  meet a landing square-on instead of a corner (0.03 below the deck to avoid
  Z-fighting).
- Playground "Zip sign" removed.
- Creek run geese: Angry goose 1-3's block-built bodies replaced by a textured
  Canada goose mesh (Creator Store 15357774403, mesh 14051335087, no scripts),
  as a MeshPart scaled x1.9 inside each Sweeper model (Hit kept).
- Creek run nest island: the six "Island turf" pieces had tops 0.01 apart
  (-2.40 / -2.41), which Z-fought; all now at exactly -2.40.
- Creek run Nest sign: restyled as a green wooden park sign with cream border,
  yellow CAUTION band, "NESTING GEESE / Keep to the trail. They will chase you."
  on both faces; second post added ("Nest sign post 2").

## How things were checked
Studio's 3D view stopped drawing during the second half (blank screenshots in
Edit and Client, GUI only), so many items are checked by query, not on screen.
- Screenshots (before the view went blank): cafeteria geysers after the rebuild
  (look like soup jets with a splash crown), running track from above, Hall B.
- Playtest logs (client, scripted movement): beat 1 "RUN!" holds the player
  anchored 3 s after the reveal; beat 2 "SLIDE UNDER" fires at X=0 with the
  bullies frozen (Bully Tall stayed at X=45 for 2.4 s) and play resumes; beat 3
  "JUMP THE WATER" fires at X=-28 with bullies frozen 43 studs back. Stage 16:
  the three name tags enable, rivals start down the west straight of the track.
  No script errors in the output.
- Every script edit: loadstring OK.

## Checklist status (section A)
- Obstacle course tutorial beats (freeze, SHIFT / SHIFT+C / jump the water): DONE,
  checked by playtest log (card on screen in GUI, player + bullies frozen).
- Middle wet-floor cone disappearing: DONE (sign now tips over and stays
  visible, stands back up later). Checked by code; not seen on screen.
- Second chase harder and more accurate: DONE (speed, homing, aim). Not
  playtested end to end.
- Geysers (cafeteria soup geysers): DONE, checked in a screenshot.
- Monkey bars (stand on top / diagonal meeting square platforms / railing):
  PARTLY. Headers no longer solid, tower 3's front rail removed, aligned landing
  pads added. Not seen on screen after the change; towers not rotated.
- Zip line sign: DONE (removed).
- Trail sign arrow: DONE (now points straight ahead). By query only.
- Nesting geese Z-fighting / better sign / better geese: DONE by query (turf
  heights equalised, new sign, mesh geese). Not seen on screen: goose mesh
  facing direction is unverified (may face backwards while walking).
- College plants no collision: DONE (Kepler Hall and Campus green bushes, tree
  trunks).
- Hanging planets no collision: DONE (Kepler orrery planets, sun, ring; lecture
  hall planets).
- Back wall posters: DONE (5 posters). Not seen on screen.
- Compass points east: DONE (rotated 180 so N is -Z). By query only; Case's
  "east" may have meant 90 degrees, check in play.
- Telescope room: make wheel obvious: DONE (new hint, pulsing highlight, TURN
  THE WHEEL marker). Not seen on screen.
- Star projector on by default: DONE (code). Not seen on screen.
- Training race: clear you race Joe, Jynxzi and Speed; laps on a real track:
  DONE (track built and seen; name tags, labelled HUD, hint; rivals at ~21-23
  studs/s). Rivals do one lap per race, not several. Full race not run.
- Sprinting off the first training monkey bar launches the player: DONE (smaller
  end pop, speed cap 0.5 s). Not playtested.
- Crawl red circles don't read as explosives: DONE (charge casings, blinking
  lamps, BLAST ZONE flags). Not seen on screen.

## Left for others / notes
- Agent B's TMP_B_Rival models in Workspace are tagged Rival; the race now
  ignores them, but they should be removed when B is done.
- Someone should look at all of the above on screen once Studio's 3D view draws.
