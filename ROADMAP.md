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
- Save + area picker (2026-12-12, nightly): progress saves to user://save.cfg after every
  task and remembers the chosen cat. After picking a cat, a "Where to?" screen shows the
  town square card (one dot per task, green when done, a gold star per finished round)
  and locked cards for the garden, market and house. Picking the town resumes the saved
  round; a small restart button under it starts that place over. Finishing a round adds
  a star and clears the round. Dev runs use a separate save file.
- Juicy feedback (2026-12-12): squash-and-stretch on jump, landing and meow; dust puff
  on landings (plus a boing for big drops); confetti burst and a party "ta-da" sound when
  a task is done; bouncy comic words (MEOW! CRASH! BONK! SPLASH! DING! EEK! FLAP FLAP!
  BAWK!) in `scripts/fx.gd`.
- Grab glow (2026-12-12): everything the cat can grab or poke (fish, flower pot, bike
  bell) gets one shared pulsing magenta outline instead of black ink
  (`scripts/grab_glow.gdshader`, `Fx.accent`). New grabbables should call `Fx.accent`.

## Next
Work roughly top to bottom; one item (or a coherent slice of a big one) per nightly run.

1. **Gentle hints + paw-print trails**: if no task is finished for ~60 s, a glowing
   paw-print trail leads toward the nearest unfinished task. Also lingering paw prints
   when the cat walks through mud, flour or paint (decals that fade over time).
2. **Expressive faces**: townsfolk swap to big surprised eyes / open mouth when
   startled, shaking fists and puffs of steam when grumpy (non-violent, comic).
3. **Wind and wobble**: swaying grass, flowers and awnings; jiggly squash when props
   are bumped, so the world feels alive.
4. **Storybook menus**: hand-drawn style title screen, page-turn transitions that match
   the notepad, storybook pause and win screens.
5. **Settings menu** (icon based): music/sfx volume sliders, controller remapping,
   graphics quality toggle for the laptop (outlines/shadows/tilt-shift off, lower MSAA).
   Also check performance on the Windows laptop; merge static decor into fewer meshes if slow.
6. **Adaptive music**: sneaky tiptoe layer while carrying something or near a watching
   NPC, bouncy fanfare sting after a prank lands, calm loop otherwise (all synthesized).
7. **Tilt-shift toy look**: soft depth-of-field blur at top/bottom of the screen so the
    town reads like a little diorama (toggle in settings; check compat renderer support).
8. **More areas**, each with its own picture task list and its own colour palette
    (e.g. warm oranges for the market, cool greens for the garden, cosy indoor tones for
    the house interior), reached through the archway / doors.
9. **Cozy home base**: a cat bed corner that fills up with little trophies from
    finished pranks (a can, a fish bone, a feather...), persists via the save file.
10. **LAN multiplayer** (Ben's request: one cat per computer, Ubuntu desktop + Windows
    laptop on the same home network, not split-screen). Godot high-level multiplayer
    (ENet): host/join from an icon menu, LAN auto-discovery via UDP broadcast so the kids
    don't type IP addresses, each player picks a cat colour, shared task list, synced
    NPCs/props (host authoritative). Needs a Windows firewall allow on first run;
    document it in the README.
11. **Character animation**: tail swish, ear twitch, stretch and loaf idle poses;
    grumpy/huffy townsfolk reactions (non-violent).
12. **Collectibles and dress-up**: hats, bows and collars unlocked by finishing tasks,
    shown on the cat (and synced in multiplayer).
13. **Smart camera**: avoid walls/trees, frame what the cat is doing (e.g. pull back
    when carrying, look toward the target).
14. **Day and night cycle** with ambient sounds (birds by day, crickets at night) and
    seasonal decorations.
15. **Photo mode**: freeze, free camera, snap and save PNGs to the user's Pictures folder.
- Ongoing: tune fish seller sight range/speed and camera from the kids' play.

## Ideas
- Mini map or arrow pointing toward the nearest gem.
- Simple NPC navigation (NavigationRegion3D) so chasers path around stalls.
