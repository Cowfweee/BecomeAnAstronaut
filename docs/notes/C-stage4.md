# Agent C notes: Stage 4 ground (air station, flight, centrifuge, suits, jetpack, party) + shared gun

Started 2026-12-22 ~19:00. Studio id 9e4996a9-c5a9-41d8-98ee-06f32b5dacd0.

## World changes
- Rifle range moved (Workspace.School["Air station"]): every range part (benches, bench rifles, ammo boxes, roof, trusses, columns, lane screens/numbers, range floor/line/sign/lamps, target spots/guards/sills, distance boards and marker posts, chalk lines, flags, 46 berm rocks, and the three range Boundary walls that belong to the shed) was moved as one rigid piece: rotated -90 deg about Y and translated so old (2052,-727.5) -> new (2158.5,-716). The range now sits right against the west side of the ready room (shed x 2149..2168, lanes z -735..-697) and fires WEST, parallel to the runway, away from everything. Parts down-range were stretched x1.86 from the firing line (x 2152) so the far berm is ~215 studs out. Moved parts carry attribute CMoved=true.
- Firing line x 2152.4. Targets re-placed at true distances (1 stud = 0.28 m): N1-3 at 15 m (x 2098.4), N4-6 at 25 m (2062.7), N7-9 at 40 m (2009.1), N10-12 at 50 m (1973.4). Each target's guard and sill moved with it. Distance boards relabelled "15 m / 25 m / 40 m / 50 m" and moved (with their marker posts) to those distances; chalk lines likewise.
- 14 extra "Range rock" clones (attribute CFill) fill the gaps in the side berms after the stretch.
- Deleted: all 19 "Range path" parts (the painted path that led to nowhere); the old patch fences/boundaries at x 2033 / 2036.5 (z -736..-745) and at x 2070 (z -696..-718, incl. the invisible Boundary walls there and the corner post).
- Range spot attribute Look = (-1,0,0).
- People: Range master moved behind the firing line (2163,-725), Jinxie ("Range Jynxzi") behind lane 4 (2161,-704), both standing on the range floor (feet checked at y 0). Ground crew 4 moved off the range edge to (2112,-752).
- Gravity rig: the six "Cell ring" discs deleted (they sliced through the fuel cells). Each "Fuel cell" is now a canister: neon green core (the tagged part) inside a glass tube, two metal end caps, two amber bands, three struts, a handle (all children of the cell).
- Gravity rig Jet fences: SurfaceGui "Fence words" on both faces of each Energy fence: "ENERGY FENCE / GO AROUND ->" with the arrow pointing at the open end.

- Launch tower (party, stage 23): old box cake and its two bands deleted. New generated mesh cake (Model "Cake", two tiers, white with navy trim, asset 84970942128902) on the existing Cake table/cloth, moved from the corner (2181,-1340) onto the award stage at (2193,-1369), beside the lectern, facing the audience. Cake bottom = table top (23.70).
- Air station centrifuge-door barrier (z -813.1): the ten 1.2-stud "Barrier arm" boxes replaced by one white cylinder "Barrier arm" (x 2194.05..2205.95, 0.15 clear of each post) with five red "Barrier band" sleeves; the two post caps raised 0.01 so they overlap the posts instead of sharing a face.
- ServerStorage staging copies (C_stage_*) and the edit-time preview jet removed.

## Script changes
- NEW ModuleScript ReplicatedStorage.Gun (+ child Part "Rifle": an M4 (Creator Store "Factory AR-15/M4A1", carry handle removed) with an EoTech holographic sight (Creator Store "EoTech EXPS3-0") on the rail, all welded to an invisible root). API below.
- NEW LocalScript ReplicatedFirst.AirGuide: stage 18 objective card (big, centre screen, then shrinks to the top) and an always-on-top marker with distance: RIFLE RANGE until Shot, then FLIGHT SUIT until FlightOn, then YOUR JET.
- ReplicatedFirst.Mission (range block): lanes now work along any firing direction (uses the Look attribute, not world X); the rifle is Gun.mesh; the bench rifle you pick up is hidden from the table while you shoot and comes back after; ammo is finite (30 in the rifle + 30 spare for 20 targets), R reloads, empty = dry click; the goal line shows AMMO clip + spare; key hints CLICK Shoot / RIGHT CLICK Aim / R Reload.
- ReplicatedFirst.SchoolClient: antenna puzzle (PUZZLE[2]) shows "HEIGHT  ✓ MATCH" etc., turns each matched dial's panel green with a chime, and shows "n OF 3 DIALS MATCH" / "SIGNAL LOCKED" on the scope. Jetpack: fuel cell children hide/show with the cell; the jetpack hint now explains fences and green cells.
- ReplicatedFirst.SchoolClient flight (ACT.flight): the jet now has separate engine nozzles: for each engine a dark metal cylinder, a lighter flange and a thin glowing ring, welded to the jet at (+-3, .45, ~26.5) so they stick out behind the fuselage; the flame plumes start at the nozzle exit (z 27.05, was 25.6 inside the fuselage). Nozzles hide/unhide with the jet on a crash.
- ReplicatedStorage.Suit flag(): the patch part is navy fabric, 0.03 thick, with the flag on both faces (it read as a white cube).

## Shared gun: how F/G should use it (ReplicatedStorage.Under)
`local Gun=require(RS:WaitForChild("Gun"))`
- `Gun.mesh(parent,k)` returns `{p=root,rel=CFrame.identity,all={parts},put=function(cf),hide=function(bool)}` — same shape as `F.mesh`. Origin is 0.335 below the sight line, barrel along -Z, so `put(cam.CFrame*CFrame.new(0,-.335,-.62))` puts the holo sight in front of the eye (the same numbers Under already uses for "Rifle3"). Parts whose name contains "glass" are the sight windows: set them transparent when aiming.
- In Under, replace `F.mesh("Rifle3",1,workspace)` (the ADS view gun `vg`) with `Gun.mesh(workspace)`, and in `newGun` replace `Info.make(Assets,"Rifle3",RK)` with `local m=Gun.mesh(nil,RK) local gun,rel=m.p,m.rel` (root is anchored: set `gun.Anchored=false` as now). Hand targets: pistol grip ~ (0,-.30,.62)*k, fore-grip ~ (0,-.05,-.75)*k (Gun.GRIP / Gun.FORE). Check the hand IK after switching.
- `Gun.mag({clip=30,spare=n})` is the magazine logic (clip, spare, 1.35 s reload, 0.105 s between shots): `M.fire(now)` -> bool, `M.reload(now)`, `M.update(now)` each frame, `M.phase(now)` 0..1 for the reload animation, `M.empty()`. Under's own G.clip/G.spare logic already matches these numbers; switching to it is optional.

## Checklist status
(see final report)

## Checks run
- 3D view was not drawing after the restart (screen_capture returned a blank viewport at 20:52), so the final visual checks were not possible. Screenshots taken before the pause: the new rifle (M4 + EoTech) and the moved range from above and from outside the ready room's south door.
- Playtest at stage 18 (20:55): AirGuide shows "RIFLE RANGE FIRST" card and the RIFLE RANGE marker (15 m away from spawn); the range spot follows the player to the nearest lane along Z (lane 4 at z -701.75). Could not start the range minigame in that test: the title screen still owned the camera (I had forced InMenu=false), so the prompt never fired. No console errors.
- Gun module tested on the client: 39 parts follow the root, scale 1.36 works, Gun.mag fires exactly 60 rounds with 30 spare and then reports empty.
- All edited scripts pass loadstring. Place saved (version 30).

## Checklist status (section C)
- Rifle range spot/path/invisible wall/Z-fight corner/Jinxie/man in lane: done (moved next to ready room, path and patch walls deleted, NPCs placed on the floor behind the line); corner Z-fight not re-checked visually.
- Clear objective + marker: done (AirGuide), checked by query in a playtest.
- Rifle: done: new model, leaves the table, red-dot/holo, finite ammo + R reload, true distances. Targets unchanged (not more detailed). Minigame not run end to end after the change.
- Shared gun: module done; Under (F/G) not switched yet.
- Pilot uniform: AirGuide step 2 points at the flight suit lockers.
- Fuel truck lettering/model: not done (could not see it; left unchanged).
- Control tower: not done.
- Shoulder flag: done in code (navy patch, flag both faces); not seen.
- Jet engines: done in code (separate nozzles, flames start behind); not seen.
- Flight map terrain square: not done.
- Centrifuge barrier: rebuilt (one arm + bands, gaps from posts); not seen.
- Signal puzzle: done (per-dial MATCH, green panels, chime, n of 3 / SIGNAL LOCKED); not seen.
- Suit-room light bars: not done.
- Diving instructor: B's.
- Jetpack: fences explained (signs + hint), fuel cells rebuilt without Z-fight; room otherwise unchanged ("more interesting / prepare for Jupiter" not done).
- Party cake: done (generated cake, central on the stage); audience is B's.
