# World changes made in Studio

Changes to parts in the place, not to scripts, so git can't show them. They are
saved in the place on Roblox. Newest first.

## 2026-12-22

- **Camera blocking.** Two collision groups, `CameraBlock` and `CameraRay`.
  13,339 large non-colliding decorations under `Workspace.School` (paintings,
  signs, ceiling lights, frames) were moved to `CameraBlock` and made
  queryable. `CameraBlock` collides with nothing except `CameraRay`, so
  physics and every other raycast are unchanged; only
  `StarterPlayerScripts.CameraGuard` sees them.
- **The lair.** The 6 `Cover rock` and 17 `Crag` spikes are solid
  (`CanCollide`, Hull collision), so they stop Joe's bullets and the player.
  `Space.luau` sets cover rocks solid if the lair is ever rebuilt.
- **Suit room.** The suit bays' back and side walls (`Bay back`, `Bay side`)
  are solid, so the pods can't be walked through. Spare helmets and gloves
  were lowered onto their shelf boards (they floated 0.2 to 0.3 studs above).
- **Rifle range (Air station).** `Range roof` and `Roof seam` are solid. Lane 2
  got the bench rifle the other lanes have. The eight `Distance board`s were
  raised 2.2 studs out of the rocks.
- **Briefing.** The model plate reads `THE ALBATROSS  1:300`.

## 2026-12-22 (later)
- Mateo (Workspace.School.People.Mateo): added MeshPart "Caricature head" (Roblox-generated mesh, asset 110225753004552), 2.5 studs wide, welded to Head. Head, the "Drawn head" card and its decal, and the two small ear blocks are now transparent. Mega Mateo clones this model, so it inherits the new head; scaling checked at 4.6x.
