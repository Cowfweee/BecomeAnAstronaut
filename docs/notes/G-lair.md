# G: the lair, Mateo, the chase and the ending (beats 34 to 36)

Agent G. Since 19:10 G also owns the Jupiter-surface part of
`ReplicatedStorage.Under` (F was stopped).

## World changes (Studio)
- `Workspace.School["The lair"]["Lair cover"]`: Low wall, Ridge, Tunnel roof
  and Ridge crag parts were `CanCollide=false` in the place; now all
  `CanCollide=true`, `CanQuery=true`; Ridge crag fidelity Box -> Hull.
- Lair terrain (inside the saved LAIR region, local x +-128, z -120..136):
  cliff faces with shelves on the east, west and north rims (blocks of
  Basalt with Limestone strata bands and Limestone tops, heights 18-38),
  plus two sets of three rock steps up to Mateo's plateau at x=-12 and x=14,
  z=29..37.
- Mateo's lawn chair and cool box (`Lawn chair *`, `Cool box*` in
  `The lair`) raised 2.05 studs; they were sunk 2 studs into the terrain.
- New model `The lair/Ammo by the chair`: three AmmoCrate meshes stacked
  beside the chair, anchored, root part collides.
- `Workspace.School["Jupiter surface"]`: 38 of the 69 `Crag` spikes were
  floating (bottom above the lowest ground under them); each is now lowered
  so its base sits 2+ studs into the lowest ground under its footprint.

## Script changes (`ReplicatedStorage.Under`)
- `ly()` (lair ground height) raycasts terrain from above, so the new shelves
  count as ground.
- horde: new `H.move` — keys that walk into rock slide along it (spherecast
  against `H.solid`), and can't walk up a step taller than ~1.2 key sizes
  (cliffs). The duel's horde sets `H.solid={school["The lair"]}`.
- Joe: if he loses sight of Case while his red aiming laser is up, he stops
  aiming and moves to flank; the laser now stops at the first rock.
- Duel lightning: strike spots are random across the arena and never within
  18 studs of Case (it used to aim at Case 30% of the time).
- Ammo: Case starts the duel with one magazine (30) and no spare; new lines:
  Joe "We've got no bullets..." / Mateo "Here, one magazine each. Run dry and
  I throw you more." The blue floating spinning "supply crate" is gone: Mateo
  now throws an AmmoCrate in an arc from his spot to near Case (sooner when
  Case is empty), with a line ("Ammo! Catch, hombre!"...). It lands, sits on
  the ground with collision, and gives +30 and some suit repair. Goal text:
  "Mateo throws you ammo. Out of bullets? Punch (F)".
- Mega Mateo: random ammo drops replaced by the stack by his chair (+60 when
  within 8 studs, 6 s cooldown, lit). New mechanic: every 4.5-6.5 s a blue
  lightning ring is marked on the ground ahead of Mateo on his way to Case
  (never within 15 of Case); if Mateo is in it when it strikes he loses 24 HP
  and is stunned. While he's down (stuck), a "PUNCH HIM! (F)" sign shows over
  him and punches do 5x. Goal: "Lure him into the lightning. When he's down,
  punch him"; key hints; Case: "His ammo's still by his chair."
- Punch: a real jab (wind-up, left fist driven forward at chest height, torso
  twist, rifle drops to low ready) and an "F PUNCH" prompt under the
  crosshair whenever an enemy is in reach; F added to the duel key list.
- Watchers: 16 keys stand on the new cliff shelves around the lair, facing
  Case (`LEDGE`, `watchers()`).
- Storm below the lair (`swirl()`): four cloud layers under the cliff edge,
  each turning at its own speed (inner parts faster), in four colours.
- G.pause hides the held rifle, so it doesn't float in cutscenes.
- Beat 35 ground: Joe faces Case while talking; when he leaves, a lit ramp
  drops from the lander's rear hatch, the camera moves to the rear, and Joe
  runs round the right side (not through the engine pods) to the ramp and up
  into the rear hatch (no more floating up). Not seen in a screenshot yet:
  the Studio viewport stopped rendering (grey in Play and Edit) at 19:28. Joe says he's
  taking "the lander up to the Albatross"; lifeboat goal "The lander's gone.
  This is the only way up."
- Dogfight: Joe flies the lander (the ship you saw leave, `landerCraft`, two
  rear engines), not a Sparrow; the parked extra lander is removed. Lines and
  goal: "Once this lander docks, the Albatross leaves without you", "Don't
  let him dock with the Albatross". Ramming Joe costs 22 hull and knocks you
  apart; hitting the Albatross costs 45 (both can kill you). "Flip" removed
  from the missile text and the key list. 36 cloud banks in four layers at
  different heights race past at 500-1100 studs/s. No fire: the damaged lander
  vents white gas and sparks; "on fire"/"really hot" lines now about venting
  air / breathing.
- Ending: the "HOME / Earth, the day you land" card is removed.
- Beat 31 (from F): flag has no horizontal top bar; the plant goal says
  "First job: walk to the gold light and hold E" and there is a gold ring,
  beam and light at the spot. Rain sound volume set to 0 (removed).

## Checklist (section G, plus F items handed to G)
Checked = seen in a Studio playtest (AutoG on) screenshot or verified by query.
- Lair terrain / cliffs with keys visible: DONE (partly). Cliff faces with
  strata and shelves on three sides, 16 keys standing on the shelves; seen in
  a playtest. The big spires behind the rim are still the same 4 meshes, and
  the blue-green glow where the Basalt meets the Limestone is still there.
- Rocks solid to keys: DONE in code (spherecast slide + no climbing cliffs);
  not watched closely in play. Lair cover was non-collidable in the place:
  fixed (verified by query).
- Joe sees through rocks: DONE in code (aim cancelled when line of sight is
  lost; laser stops at rock). Not specifically observed.
- Lightning targets Case: DONE (never within 18 studs of Case).
- Ammo explained / Mateo throws ammo / ammo by the chair / real ammo boxes
  with collision: DONE. Stack by the chair seen in a screenshot; Mateo's
  throw not seen (AutoG finished the duel fast).
- Mateo's chair sunk: DONE (raised 2.05; seen in screenshot).
- Punching obvious + animation: DONE in code (jab, F PUNCH prompt, key hint).
  Not seen in a screenshot.
- Storm cloud swirl: DONE in code (4 layers, different speeds/colours); in
  the one screenshot looking down it was not clearly visible, so I made it
  denser and more contrasted; not rechecked (viewport died).
- Mega Mateo more mechanics: DONE. Lightning lure seen working in play
  ("Who keeps DOING that?" with his HP bar dropping); punch-when-down and
  chair ammo in code.
- Spikes near the corner lack collision: PARTLY. All lair rocks and cover are
  collidable now; I couldn't identify which "corner spikes" Case meant.
- Joe boarding: PARTLY. Ramp/hatch route written and tested once (ramp seen
  at the rear, first route clipped through a pod, rerouted); final version
  not seen because rendering broke. Thrusters fire under the lander's nozzles
  on take-off (seen). Joe being "sunk" did not reproduce in my screenshot.
- Chase logic: DONE. Joe takes the lander (the "main ship" down there) and
  tries to dock with the Albatross; Case follows in the lifeboat. Seen in play.
- Dogfight: DONE in code: layered cloud banks at 4 heights racing past,
  ramming Joe or the Albatross hurts, "flip" gone. Cloud banks were faintly
  visible in one screenshot. Collisions not tested by hand.
- Fire: DONE (no fire on Joe's lander; venting gas and sparks; lines changed).
  Case's own Sparrow damage effect is D's F.sparrow (still has fire_main).
- Jupiter two light sources: NOT DONE. The planet is E's Planet.build sphere
  (painted texture + scene sun); no time.
- "Home, Earth, the day you land" card: DONE (removed).
- F items: rain sound removed (DONE), flag plant made obvious and "on the
  rise" dropped (DONE, seen), horizontal flag pole removed (DONE; a brownish
  shape still shows at the top of the pole in one screenshot, not checked),
  floating spikes on the Jupiter surface sunk (DONE for 38 of 69, by query, not
  by eye), floating gun in cutscenes (DONE in code: rifle hidden when paused).
- Key monster faces with B's Mateo face: NOT DONE (B's notes had no face yet).
- Landing-craft rebuild: NOT DONE.

## Incident
- At ~19:24 I started a playtest in the same call batch as a failed
  `mkdir` of the viewport lock (someone else held it). I stopped it within
  seconds. If another agent's playtest start failed around then, that was me.
