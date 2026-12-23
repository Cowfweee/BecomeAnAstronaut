# Agent B notes: characters and suits

(work log; final per-item status at the bottom)

## Findings
- All 256 NPC rigs in `Workspace.School.People` (and the 3 kid bullies in
  `ReplicatedStorage.Cast`) share one head: the Roblox default dynamic head
  (mesh 123480233606534, texture 111092388570647). That is the "pretty eyes"
  face Case complains about, on every NPC in the game.
- Clothes are stacks of welded Parts named `Outfit`.
- Runtime dressers that touch NPCs: `SchoolServer` calls `Suit.crewDress` on
  "X in the briefing" / "X on the wheel"; `Suit.crewHead` swaps hair for the
  crew; `Suit.bare` (via `wear`/`flight`/`dress`) hides accessories and
  destroys Shirt/Pants on whoever gets a suit.

- 19:07 Studio had shown "Place is not open" for 6+ minutes (studio id now
  `9e4996a9-c5a9-41d8-98ee-06f32b5dacd0`). B reopened place 92638785458796.
- 19:4x someone started a playtest while B held .viewport-lock; B released it.

## Changes so far
### Suit (item 2)
- Script `ReplicatedStorage.Suit`, `M.wear`: new block before the helmet
  ("the gloves hang palm-in..."): rotates `S3GloveL`/`S3GloveR` welds 90
  degrees about the arm so palms face the thigh (they faced backwards/forwards
  before = "hands rotated off to the side"); widens each glove shell 6% so the
  cuff no longer shares a surface with the sleeve (wrist Z-fighting); measures
  the collar ring (`S3Torso__metal_8E969C`) against the bottom of the head and
  slides the suit torso (and the CASE name tape) down so the ring sits on the
  neck (it sat at mouth height, ~0.4 to 0.5 studs too high).
- Checked in a playtest at stage 21 on Case's own character (screenshots
  before/after: collar out of the face, gloves palm-in).
- The same fix applied in Edit to every baked suit already in the place
  (attribute `FitB` on each `Spacesuit` model): Joe/Speed/Jynxzi on Jupiter
  and aboard, Joe at the lair, safety divers, suit stands, founders statue.

### Faces (items 1, 4)
- Every NPC used the Roblox default head (big glossy eyes), and 53 also wore a
  "Drawn head" overlay with painted pretty eyes. All Drawn heads removed.
- Heads swapped for free Roblox heads (templates in
  `ReplicatedStorage.Faces`: `Head_ManFace`, `Head_Skeptic`, `Head_Dennis`,
  `Head_WomanFace`, `Head_Lin`). Joe = Skeptic, Jynxzi = Dennis, Speed =
  ManFace in every version (Cast kids, Rival *, * in the briefing / on the
  wheel / aboard / on Jupiter, Joe at the lair, Range Jynxzi). Crowd NPCs:
  women's heads for NPCs with bun/long hair meshes, the 3 men's heads spread
  by name hash. Attribute `BHead` marks a converted NPC.
- Kid bullies (`ReplicatedStorage.Cast`): block clothes and block hair
  removed; each wears his adult self's hair mesh (so the same person is
  recognisable at every age) and Roblox classic clothing: Joe grey striped
  shirt + denim jacket / ripped skater pants; Jynxzi guitar tee + black jacket
  / black jeans; Speed green jersey / jean shorts.
- 42 NPCs with block hair/caps: blocks removed, Roblox hair accessories
  (Brown Hair, Brown Charmer, Blonde Spiked, Black Short Parted, Cinnamon,
  buns for women) and a Roblox baseball cap tinted to the old cap colour.
- Edit-time helper (not used by the game): `ServerStorage.B_NpcTools`.

### Joe's death (item 5)
- `ReplicatedStorage.Under`, Joe duel ending only: new local `ragdoll(m,mode)`
  just before `local function lie`. "slump" stops his tracks and holds a limp
  pose through the joints' `Transform` every PreSimulation (head rolled to
  one side, one knee up, arms flopped out), "flail" windmills arms and legs
  while he falls; `ragdoll(DUEL,nil)` when he gets up and when he is removed.
  Hooked at: the knock-down (`lie` loop), the get-up (`running(DUEL,true,1.6)`),
  the fall (`F.play("swing"...)`), and `DUEL.Parent=nil`. G: please keep these
  four calls if you rewrite those lines.

### Mateo (item 3) and the key faces
- `generate_mesh` from `docs/reference/1.png` gave a head-and-shoulders bust
  that reads as the meme (bald, round, jowls, pouting lips). Re-textured with
  the reference photo as hint (tan skin, open eyes, plain white shirt).
- Reusable copies in `ReplicatedStorage.Faces`: `MateoHead` (final,
  SurfaceAppearance), `MateoHeadPale` (first texture), `MateoHeadTanned`
  (text-only retexture, sleepy eyes; not used).
- `Workspace.School.People.Mateo`: "Caricature head" and the head-welded
  face blocks/Drawn head deleted; new part "Mateo bust" (MateoHead x3.0)
  welded to Head, shoulders sunk into his round shirt; model `KEYS` holds four
  letter cards curved onto the belly reading KEYS. Mega Mateo clones Mateo,
  so it gets the same head.
- Key monsters: `ReplicatedStorage.Assets.KeyFace` replaced by the same key
  mesh re-textured with the meme face (same size, so MeshInfo offsets still
  hold). The old one is `ReplicatedStorage.Faces.KeyFaceOld`. No script change.
- NOT visually verified after 20:50: Studio's 3D view renders blank. The pale
  bust on Mateo was checked in a screenshot (before the final retexture);
  the final textures on Mateo and the keys were not seen.

## Checks after the pause (20:50 to 21:10, 3D view blank, checked by query)
- Playtest at stage 21: Case's suit collar ring top sits 0.03 studs above the
  chin line (was ~0.5 into the face); gloves are turned 90 degrees on the
  lower arm (palm in); glove shell 0.734 wide inside a 0.784 sleeve, so the
  cuff surfaces no longer coincide.
- Ragdoll pose tested on a clone of "Joe at the lair" in a running client:
  slump bends the right knee 66 degrees and flops the arms out; flail moves
  the hands through ~1.5 studs every 0.15 s. Tuned the slump afterwards
  (RightHip 1.0, RightKnee -1.3) so the raised foot doesn't sink into the
  ground when he lies on his back.
- No script errors from B's changes in the console. (The console shows
  "TexturePack ... DependenciesPermissionDenied" and "rbxassethash ... not
  found" errors; none of the bad content ids are in People, Cast, Faces or
  Assets, so they come from another area.)
- Leftover temp models `TMP_B_*` (saved into v29 by mistake) deleted.
- Saved the place (version 32).

## Per-item status
1. Joe, Jinxie (Jynxzi), Speed: PARTLY DONE. Pretty-eyed default head and
   painted "Drawn head" faces gone in every version (16 adult models + the 3
   Cast kids); each bully has his own ordinary Roblox head (Joe Skeptic,
   Jynxzi Dennis, Speed Man Face) and the same hair mesh at every age; kids
   wear Roblox classic shirts and pants instead of block clothes. Checked by
   query only for the final look (screenshot of the old look only). Not done:
   generated "realistic" avatars were tried (two passed moderation; the
   result looked photo-real and out of style with the blocky bodies, so not
   used). Adult training/briefing clothes unchanged (other scripts dress them).
2. Case's suit: DONE (collar, gloves, cuff Z-fighting), checked in a
   playtest by screenshot before the view went blank and by measurement after.
   Applies at stage 19+ and at Jupiter (same `Suit.wear`); baked NPC suits
   patched too.
3. Mateo: DONE, final texture NOT SEEN. Generated bust from the meme photo on
   Mateo and Mega Mateo, KEYS lettering on the shirt; reusable head in
   `ReplicatedStorage.Faces.MateoHead`; key monsters use the re-textured
   `Assets.KeyFace` (G was finished, so B put it on the keys).
4. Other NPCs: PARTLY DONE. All 227 crowd NPCs have new ordinary heads (men's
   and women's), 42 lost their block hair/caps for Roblox hair accessories and
   a cap. Their block clothing (`Outfit` parts) is unchanged. Pilots'
   "detached arms": NOT DONE; the flight-suit sleeves measure as overlapping
   the torso and forearms, and without a working 3D view B could not see what
   looks detached.
5. Joe's death: DONE in code, checked by measurement on a clone, not watched
   in the real beat 34-35 sequence.
