# Multiplayer: a proposal

Status: proposal only. Nothing here is built yet.

## The problem

Every chase, cutscene and boss in the game runs on each player's own client.
In a shared server, other players watch you sprint from bullies they can't see,
stand in a room for a cutscene they aren't in, or walk through a door you just
blew open. The story needs to be played alone, or by a group that experiences
it together.

## Two modes

**Story (solo).** The default. One player per server, so nobody walks through
anyone else's scene. Matchmaking sends each player to their own reserved
server. The game already behaves like this when it runs alone.

**Party (up to 4).** Friends who join together through Roblox's Party feature
share one reserved server and play the story as a group.

## How a party stays together

- On join, the server reads `Player.PartyId`. If it isn't empty, players with
  the same id go to the same reserved server, in one `TeleportService:TeleportAsync`
  call with a `ReservedServerId` made by `HttpService:GenerateGUID()`.
  (`SocialService:GetPlayersByPartyId` lists members already in the server;
  `TeleportPartyAsync` is deprecated and not used.)
- The party has one shared stage. The server owns `Stage` for the whole group,
  not per player; the checkpoint system advances everyone at once.
- Joining mid-story puts the newcomer at the group's current checkpoint.

## What changes in each kind of scene

| Scene | Solo today | Party |
|---|---|---|
| Chases (bullies, keys) | Client spawns the chasers | Server spawns chasers; they target the nearest player. **Anyone caught fails the group**; everyone restarts at the checkpoint. |
| Cutscenes and dialogue | Client camera | Server fires one "play beat N" event; every client plays it in sync. Skip only ends when every player has pressed it (or the host skips). |
| Objectives (switches, flag, radio) | Client checks | Server checks; any player can complete it for the group. |
| Boss fights (Joe, Mateo) | Client simulation | Server runs the boss; health scales with player count (×1, ×1.6, ×2.1, ×2.5). |
| Vehicles (rocket, docking, Sparrow, dogfight) | One pilot | One pilot, the others ride along and get a turret or co-pilot task. |
| Story roles | Player is Case | The host is Case. Other players are extra crew in suits; no bully lines are reassigned to players. |

## Order of work

1. Matchmaking: solo players to their own reserved servers. This is small and
   fixes the "chased by nothing" bug for strangers right away.
2. Party grouping through `PartyId` and a shared server-owned `Stage`.
3. Move one chase (the stage 1 hallway) to the server as the template.
4. Synced cutscenes through a single server event.
5. Bosses and vehicles, one at a time.

## Testing

Studio's Party Simulator assigns parties in a Server & Clients playtest, so
grouping and shared stages can be tested with 2 to 4 local clients.
