# Brief for agents working on Become an Astronaut

Several agents work on this Roblox game at the same time, each on one area.
Read this file in full, then your section of
`docs/playtest-feedback-2026-12-round2.md`. The earlier list,
`docs/playtest-feedback-2026-12.md`, has more detail on some items.

## The place
- Roblox Studio is open with the game (Team Create). Studio id
  `9e4996a9-c5a9-41d8-98ee-06f32b5dacd0`. Call `list_roblox_studios` if that
  id stops working.
- Before Roblox work, load the Studio skills and best practices that fit
  (`list_roblox_skills`, `get_roblox_skill`, `get_best_practices`).
- The world is in `Workspace.School` (despite the name, every stage lives
  there). Scripts are `ReplicatedFirst.SchoolClient`, `Mission`, `Title`,
  `Music`, `FlagWave`; `ReplicatedStorage.Under` (Jupiter, beats 31 to 36),
  `Space`, `Flight`, `Suit`, `Mood`, `Planet`, `MeshInfo`;
  `ServerScriptService.SchoolServer`. Local copies are in
  `C:\dev\roblox\BecomeAnAstronaut\src` (read them with grep/sed; they are
  dense, mostly one statement per line).
- Stages: the `Stage` player attribute. 1 to 10 the school, 12 college,
  16 training race, 17 crawl, 18 ready room and air station, 19 suits,
  20 dive, 21 rig, 23 party. 24 to 30 the mission (Mission.client), 31 to 36
  Jupiter (Under).

## Rules for working together
1. **Studio is the source of truth for scripts. Do not edit the local `src`
   files**; the coordinator copies Studio's scripts to `src` at the end.
2. **Edit scripts only with small exact replacements** inside
   `ScriptEditorService:UpdateSourceAsync(script, function(s) ... end)`: find
   one exact, unique snippet in `s` with `string.find(s, old, 1, true)`,
   assert it was found, splice in the new text and return it. The callback
   gets the current source, so other agents' edits to the same script are
   kept. Never write back a whole script from an old copy. After each edit,
   check `loadstring(script.Source) ~= nil`. Don't put a `--` comment inside a
   one-line statement.
3. **The viewport is shared.** Before anything that uses the game view
   (`start_stop_play`, `screen_capture`, `user_mouse_input`,
   `user_keyboard_input`, `video_capture`), take the lock: in Bash,
   `mkdir C:/dev/roblox/.viewport-lock` (atomic). If it already exists,
   someone else has it: do Edit-mode work and try again in 30 to 60 seconds.
   Release it with `rmdir` as soon as you're done; hold it for at most 6
   minutes at a time. If you started a playtest, stop it before you release
   the lock. `execute_luau` in Edit mode needs no lock and works during
   someone else's playtest (their running game won't see it until the next
   one).
4. **Stay in your area.** Change only the scripts' sections, models and
   folders for your items. If you need something in another area, write it
   in your notes file and carry on.
5. **No git, no publishing.** Never publish the game. You may `save_place`
   while you hold the viewport lock and no playtest is running.
6. **Write notes as you go** to `C:\dev\roblox\BecomeAnAstronaut\docs\notes\<your-area>.md`:
   - every world change (path, what changed);
   - every script change (which script, what it does);
   - each checklist item: done (and how you checked it), partly done, or not
     done (and why).
   The coordinator merges these into the docs and commit.

## Starting a playtest at a given stage
1. Hold the lock. `start_stop_play(is_start=true)`.
2. `user_mouse_input` (Client): wait 6000 ms, click PLAY at (320,595), wait
   1500, click a stage row (stage 5's is at (557,715)), wait 800, then click
   START at (557,850).
3. `execute_luau` on the Server: `task.wait(3) local p=game.Players:GetPlayers()[1] p:SetAttribute("Stage",N) p:LoadCharacter()`.
4. X skips dialogue. Check `get_console_output` for errors, then stop.
If the coordinates miss, take a Client screenshot and find the buttons.

## Quality bar
Case is the player character and the game's owner's own name; never call the
player "Joe". Case is angry that the last pass looked "lazy" and "vibe coded"
and that many requests were skipped. So:
- Do every item in your section, or say plainly in your notes why not.
- Check each change in a screenshot from where a player would stand.
- Nothing floats, Z-fights, clips or looks solid without collision.
- Build with real assets. You may use `search_asset` and `insert_asset`
  (Creator Store models, hair, clothing, accessories), `generate_mesh`,
  `generate_texture`, `generate_material`, `generate_procedural_model`, and
  Roblox's own parts, unions and terrain. Check that inserted assets contain no
  scripts (delete any) and fit the scene's scale and style.
- Blender (`mcp__blender__*`) may be used to make models, but uploading needs an
  approved upload folder (`C:\dev\roblox\BecomeAnAstronaut\assets`) that may not
  be approved yet; check with `get_permissions` before relying on it. Only one
  agent at a time may use Blender: hold `mkdir C:/dev/roblox/.blender-lock`.
- Write on-screen text plainly and briefly.

## Your final report
List every item of your section with done / partly / not done, how you
checked it, and what is left. Be honest: an item reported done that isn't done
is worse than one reported not done.

## Update (19:10): new Studio id, tighter budget
- Studio was reopened. The id is now `9e4996a9-c5a9-41d8-98ee-06f32b5dacd0`.
- Usage is limited: about half the budget is left for all agents together.
  Work in order of what a player notices most. Make each fix clearly better,
  then move on; don't keep polishing. Keep screenshots small (one per check)
  and avoid reading whole scripts. Aim to finish within about 90 minutes.
- If `.viewport-lock` was left over from before the restart (made 19:00), it
  is stale: the coordinator removed it.
