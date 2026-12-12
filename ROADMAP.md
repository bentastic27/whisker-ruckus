# Roadmap

Ground rules: original designs only (do not copy existing games' characters, levels,
task lists or look), non-violent, no monetization, icons over text, gamepad friendly.
Run the autotest (see README) before pushing; it must end with `won=true`.

## Done
- v1 (2026-12-12): town square, cat with 4 colour choices, fish seller who chases and
  returns stolen fish, painter, pigeon flock, 7 picture tasks with gem hints, nap
  finale, pause/restart, synthesized sound and music, Linux + Windows exports.
- v2 (2026-12-12): Ben's feedback: notepad with handwritten task lines and offline
  read-aloud (OS text-to-speech), cel-shaded toon look with ink outlines, handwriting UI font.
  Crate climb difficulty kept as is.
- v3 (2026-12-12): chunky toy proportions and bright saturated palette (Ben: playful,
  Besiege-like spirit, inspired by low-poly cartoon animal packs but all our own models),
  new chunky cat, wandering chickens that flap away from the cat.

## Next
Work roughly top to bottom; one item (or a coherent slice of a big one) per nightly run.

1. **Save progress + level select**: remember finished tasks/areas (user:// save file),
   icon-based area picker so the kids can stop and resume.
2. **Juicy feedback**: squash-and-stretch on jumps/landings, dust puffs, confetti burst
   and a cheer sound when a task is done.
3. **Gentle hints**: if no task is finished for ~60 s, a glowing paw-print trail leads
   toward the nearest unfinished task.
4. **Settings menu** (icon based): music/sfx volume sliders, controller remapping,
   graphics quality toggle for the laptop (outlines/shadows off, lower MSAA). Also check
   performance on the Windows laptop; merge static decor into fewer meshes if slow.
5. **More areas**, each with its own picture task list: garden, market, house interior,
   reached through the archway / doors.
6. **LAN multiplayer** (Ben's request: one cat per computer, Ubuntu desktop + Windows
   laptop on the same home network, not split-screen). Godot high-level multiplayer
   (ENet): host/join from an icon menu, LAN auto-discovery via UDP broadcast so the kids
   don't type IP addresses, each player picks a cat colour, shared task list, synced
   NPCs/props (host authoritative). Needs a Windows firewall allow on first run;
   document it in the README.
7. **Character animation**: tail swish, ear twitch, stretch and loaf idle poses;
   grumpy/huffy townsfolk reactions (non-violent).
8. **Collectibles and dress-up**: hats, bows and collars unlocked by finishing tasks,
   shown on the cat (and synced in multiplayer).
9. **Smart camera**: avoid walls/trees, frame what the cat is doing (e.g. pull back
   when carrying, look toward the target).
10. **Day and night cycle** with ambient sounds (birds by day, crickets at night) and
    seasonal decorations.
11. **Photo mode**: freeze, free camera, snap and save PNGs to the user's Pictures folder.
- Ongoing: tune fish seller sight range/speed and camera from the kids' play.

## Ideas
- Paw prints when walking through paint or puddles.
- Mini map or arrow pointing toward the nearest gem.
- Simple NPC navigation (NavigationRegion3D) so chasers path around stalls.
