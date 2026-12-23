# Playtest feedback, round 2 (2026-12-22)

Case replayed from the start after the first round of fixes. Most of the first
list (`playtest-feedback-2026-12.md`) was still not done. This file merges
both rounds into one checklist, split by area. Each area belongs to one
workstream (A to G). Anything from round 1 that is still open is repeated
here, so this is the full list.

Quality bar: Case calls the current look "lazy" and "vibe coded". Every change
must be checked from the player's view: no Z-fighting, nothing floating,
anything that looks solid is solid, nothing clipping, and models built from
real assets (Creator Store, generated meshes, Blender) instead of stacked
blocks.

## Across the whole game
- Camera: fixed, keep it. But inside the Albatross ring the camera jumps and
  snaps lower with every step (D).
- NPCs all look low quality. Use real Roblox hair, clothing and accessories (B).
- Speech bubbles and text boxes clip into objects (D owns the bubble code; all
  areas check their scenes).
- One gun system: the rifle range and Jupiter use different gun code. Use one,
  with real ammo and reloads (C builds it, F uses it).
- Gun model looks cheap; use a rifle with a red dot or holo sight, not a long
  sniper scope (C makes it, F reuses it).
- Title screen: a black box floats next to the logo, in front of Jupiter (E).

## A. School, playground, college, training (stages 1 to 3)
- Obstacle course at the start must be more obvious: frozen tutorial beats in
  the water section ("SHIFT to run", "SHIFT + C to slide", "Run and jump to
  clear the water"), with the player and bullies frozen during each beat.
- The middle wet-floor cone keeps disappearing.
- Second chase harder and more accurate.
- Shop room geysers look low quality (and phallic). Rebuild them.
- Monkey bars: players can stand on top; the diagonal bar meets the square
  platforms awkwardly; the railing sits in front at both ends.
- Zip line sign: move it up or remove it.
- "Galileo Creek Nature Trail" sign points right; the trail goes straight.
- Nesting geese: Z-fighting on the left; better sign and better geese.
- College: plants have no collision; hanging planets have no collision; the
  back wall is empty (posters must be creative).
- Astronomy room: the compass points east (rotate it); make it obvious that you
  step aside and turn the wheel to find Jupiter; the star projector is on by
  default and can be switched off.
- Training race: make it clear you are racing Joe, Jinxie and Speed. Give them
  laps on a real running track so they run at normal speed.
- Sprinting off the first training monkey bar launches the player.
- Crawl section: the red circles don't read as explosives.

## B. Characters and suits (all stages)
- Joe, Jinxie and Speed: same faces as before. They look "beautiful" and
  "majestic"; the eyes and faces are the problem. Make them ordinary, slightly
  scruffy kids at school age and ordinary adults later. Use Roblox hair and
  clothing from the Creator Store. Different from each other at a glance.
- Every other NPC (teachers, pilots, technicians, the diving instructor, the
  suit-room man, the audience, briefing crew) looks low quality. Fix the
  pilots' detached arms.
- Case's space suit: the collar sits in the face; the hands rotate off to the
  side (asked about many times); Z-fighting at the wrist cuffs.
- Mateo: he must look like the meme in `docs/reference/1.png`, as close as
  possible: bald, round, heavy jowls and neck, big pouting lips, raised
  brows, white T-shirt reading KEYS. The current head looks like "3 circles".
  It applies to Mateo, Mega Mateo, and the faces on the key monsters (E/F use
  B's face texture and mesh).
- Joe's death: he lies as if rotated 90 degrees, legs straight, arms at his
  sides. He should ragdoll and slump. When he jumps off he should flail while
  falling.

## C. Stage 4 ground: air station, flight, centrifuge, suits, jetpack, party
- Rifle range: the last move made it worse. Find it a proper spot or fix this
  one. The path leads to a sidewalk that doesn't exist (you fall through); an
  invisible wall is left where a fence was; Z-fighting in a corner; Jinxie
  floats near it; a man stands inside the range in lane 1.
- Not clear you must use the rifle range first or what to do in the ready room
  at all. Big centre-screen objective and a marker on the range.
- Rifle: better model with a red dot; when you pick it up it must leave the
  table; better scope; better, more detailed targets; distance signs at true
  distances; ammo matters (no endless hip fire). Shared gun system (see top).
- Pilot uniform: still unclear.
- Fuel truck: fix the lettering ("JET FUEL" is a solid block) and the model.
  Control tower looks rough. Shoulder flag is a plain cube.
- Jet engines look clipped into the plane; make them separate parts attached
  to it.
- Flight map: a square of low-quality terrain surrounds only the desert, and
  the original map juts out of it. Make it one continuous map.
- Centrifuge entrance: the posts and the red-and-white barrier Z-fight.
- Signal (height / width / shift) puzzle: a friend got stuck. Make it obvious
  when each value matches and when all three do.
- Light bars at the suit room entrance aren't attached to anything.
- Diving instructor looks like stacked cubes (with B).
- Jetpack room: the energy fences need to be explained (go around); fuel cells
  Z-fight and should look better; the room is boring and should prepare you for
  Jupiter.
- Party: the cake looks low quality and should be central; the audience is
  basic (with B).

## D. Launch, the Albatross, docking, the Sparrow bay
- Briefing room is fine; the people look bad (B).
- Albatross airlock (outside) should look better.
- Launch: left and right cockpit screens clip into the walls. Switch prompts
  can stay as they are.
- Staging: the solar panels never unfold (show them unfolding while still
  boosting); the last stage's engine is exposed straight after the fairing;
  a black cylinder around the engine breaks off at orbit. Earth looks low
  quality.
- Docking with the Albatross is too easy, a bit annoying, and looks bad. Make it
  harder (but fair) and better looking, with thruster sounds.
- Albatross interior: still one ring corridor with beds. It must look lived in
  for months: real rooms (crew quarters, galley, lab, gym, flight deck,
  storage), and a Sparrow docking bay so it's clear where the small craft are
  kept. Beds and their outlines still Z-fight. Corners between areas Z-fight.
- Inside the ring the camera jumps and snaps lower with every step (the ring
  trick seems to fight the camera).
- Text boxes clip through objects.
- The Sparrow looks lazy; make a better, more futuristic small craft.

## E. Space: asteroids, spacewalk, Europa, Jupiter from orbit, title
- Asteroids are fine; the Sparrow model comes from D.
- Spacewalk (weakest part): the airlock looks bad and you clip through it; you
  clip through the arms; the solar panels clip into the fuel tanks and have no
  collision; the rotating section turns too slowly to make 1 g (check the
  maths: v = sqrt(g r)); hollow fake windows by the airlock; after the work
  it's unclear where to go and you just wait for dialogue. Add a re-entry
  scene: Case enters the airlock and changes.
- Europa: looks like a square; repetitive textures; it should look like a
  sphere's surface; the Albatross should be moving fast over it; cracks should
  be huge; geyser holes are spikes, not holes. Idea Case likes: fire missiles
  to make the geysers.
- Jupiter from orbit: the lighting looks like two suns with a dark strip in the
  middle; one sun only. The glowing ring around Jupiter should not be lit on
  the night side.
- Title screen: the floating black box next to the logo (see
  `docs/reference/6.webp`).

## F. Jupiter surface (stage 5, beats 31 to 33)
- Landing craft: the worst asset ("ugliest, laziest ship"). Rebuild it: good
  design, landing gear on the ground, no Z-fighting at the back, a place it was
  stored (the Albatross bay, D) and a launch.
- Entry: a cylinder spawns around the ship as the heat effect; replace it with a
  real entry effect.
- An invisible square barrier stops the flight; remove it or make the edge
  physical and visible.
- The small craft next to the main ship also looks awful.
- Rain sound: remove it or replace it with a normal rain sound (Case muted the
  game). The glass crack sound is bad. Why a ding when lightning strikes near?
- Flag: say clearly that you plant the flag first; drop "on the rise just
  past the ship". No moon-style horizontal pole on the flag (there is air).
- Spikes: bases are cut flat and float; scaled-up small spikes sprinkled
  around the mountains look bad; sink and fit them to the ground.
- Blue gradient between ground and rock looks lazy.
- Mountains and terrain look copy-pasted.
- The gun floats next to Case in cutscenes.
- Speed says "anyone else see a key?" but no key is shown.
- Key faces must look like the meme (B's face).
- The master key, while Joe dashes at you, should hit the spikes and stop
  him.
- Why do the keys stay together at the top?
- Flying to the lair: the two crew's wings overlap and clip; they fly over
  nothing (add terrain below).

## G. The lair, Mateo, the chase and the ending (beats 34 to 36)
- Lair terrain "looks copy-pasted". No cliffs, no interesting obstacles; add
  cliffs with keys visible.
- Rocks have no collision as far as the keys go (they run through them). Joe
  sees Case through rocks.
- Lightning still targets Case.
- Ammo: "how many bullets do you have?" "None", then Case has 30. Explain it:
  Mateo throws Case ammo during the fight, and more ammo waits where he sat.
  The ammo boxes don't look like ammo boxes and have no collision. Mateo's
  chair is sunk into the ground.
- Punching isn't obvious and has no proper animation.
- The storm cloud below should swirl: layers turning at different speeds and
  in slightly different colours.
- Mega Mateo fight needs more creative mechanics than shooting; spikes near the
  corner lack collision.
- Joe boarding: he is sunk into the ground and floats up into the ship; the
  thrusters do nothing. Why is Joe in the Sparrow, and why doesn't he take the
  main ship? Make the chase logic make sense.
- Dogfight: clouds all stop at the same height; colliding with a plane or the
  spaceship does nothing; "shoot it or flip it" (why flip a missile?). They
  should be moving very fast across Jupiter, in orbit.
- The fire looks bad. The little Sparrows look bad (D's model).
- Jupiter seems lit by two light sources here too.
- Ending card "Home, Earth, the day you land": drop it.

## Status after the agent pass (2026-12-22 evening)

Five agents worked on areas A, B, C, D and G (E and F were stopped for
usage; G took F's most visible items, D took E's title and lighting items).
Each agent's notes, with every world change, script change and per-item
status, are in `docs/notes/`. Studio's 3D view stopped drawing at about
19:30, so much of the later work was checked by query or playtest log only and
still needs a look on screen.

Still open:
- A: monkey bar towers not rotated; check the goose direction, posters,
  compass (turned 180 degrees; may need 90) and crawl charges on screen.
- B: adult bullies' and crowd's block clothing; pilots' detached arms; check
  Mateo's final texture, the key faces and Joe's ragdoll on screen.
- C: fuel truck, control tower, flight map terrain square, suit-room light
  bars, more detailed targets; Jupiter still uses the old rifle (swap steps in
  `docs/notes/C-stage4.md`); the range round was not played through.
- D: solar panels unfolding, exposed engine, Earth's look, docking rework,
  outside airlock, new Sparrow model, side rooms off the ring.
- E (not worked): spacewalk, Europa, Jupiter's two-sun lighting.
- F and G: landing craft rebuild, spires that repeat, the blue seam between
  rock materials, the boarding ramp route, storm swirl and dogfight
  collisions unseen.

## On-screen check (2026-12-22)

Studio's view works again (the window had been minimized). Checked with screenshots and a stage-34 playtest:

- **Fixed: invisible heads.** 43 NPCs whose heads had been swapped (Joe, Jynxzi and Speed in every version, plus range, drill and crew NPCs) had their new heads left at Transparency 1, so only their hair showed. All visible again, with ordinary faces.
- **Fixed: key monster faces.** The re-textured key looked like dirty stone and showed no meme face. Keys are back to the gold texture, and every key monster now carries Mateo's realistic generated head (`Faces.MateoHead`, welded in `H.add` in Under). Seen in the stage-34 fight.
- **Fixed: Mateo's arms** were lighter than his head; now the same skin tone.
- **Fixed: carrier wings overlapping** in the stage-34 flight: the two keys holding Case are spaced wider and tilted outward.
- Invisible Boundary walls (79) no longer block ray queries where that's possible. The one on the rifle range firing line doesn't affect hits (targets use plane maths), it only stops walking downrange.
- Two leftover test models (`Gen Speed Kid/Adult`) moved out of the world into `ServerStorage.Unused`.
- Looked fine: rifle range layout and signs, the lair (cliffs, ledges, keys on shelves), Mateo's head and KEYS shirt, the briefing room.
- Not changed: the JET FUEL truck parked beside the range (south of the lanes, out of the line of fire, refuelling the jet). The Albatross rooms are hard to frame from outside the spinning ring and weren't re-checked beyond agent D's walk test.

## Jupiter "two suns" fix (2026-12-22)
- Cause 1: the globe pieces used Sand, a bumpy material that reads the mesh's tangents. Those run wrong across the painted sphere and lit a dark stripe down one side with a sunlit patch beyond it. All planet pieces (Jupiter JH*, Earth EH*, moons) are SmoothPlastic now, in `Planet.build` and in `ReplicatedStorage.Assets`.
- Cause 2: the title put a flat painted Jupiter picture behind the globe for its glow, and its edge peeked out. It is gone; the title uses the same halo as the missions.
- The halo (`Planet.halo`, used by `F.halo`) now tilts with the planet and fades on the night side, so the glow only shows where the sun is.
- Checked on screen: the title, and Jupiter from the spacewalk at close range and from the ship. Europa's own beat wasn't played through, but it uses the same code.
- Also moved `Workspace.E_test` (an unused test copy of the Albatross overlapping the real one) to `ServerStorage.Unused`.
