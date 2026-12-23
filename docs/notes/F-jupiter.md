# Agent F notes: Jupiter surface (beats 30 descent, 31 to 33, plus the flight to the lair)

Started 2026-12-22.

## Coordination
- The descent (landing craft, entry effect, the square barrier) is in
  `ReplicatedFirst.Mission` BEAT[30], second half ("down through the clouds").
  E owns Jupiter-from-orbit lighting (the `jupiter()` call in the first half);
  F edits only the lander/entry/hail part of BEAT[30].
- The flight to the lair (keys carrying Case and Joe) is `carry()` in
  `ReplicatedStorage.Under`, used by BEAT[34] (G). F edits only the poses and
  terrain in `carry()`; G please don't rewrite it wholesale.
- D: the landing craft should be seen leaving the Albatross bay. I need the bay's
  location (Workspace path + CFrame of the bay door / where a lander sits).

## World changes

## Script changes

## Checklist status
