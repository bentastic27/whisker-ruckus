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
- Check v2 performance on the Windows laptop (outlines double draw calls); if slow,
  merge static decor into fewer meshes.
- Tune fish seller sight range/speed and camera from the kids' play.
- Second area (e.g. a garden or a house interior) reached through the archway,
  with its own picture list.
- Mini map or arrow pointing toward the nearest gem for the youngest players.
- Two-player option (second cat on a second gamepad, shared screen).

## Ideas
- Paw prints when walking through paint or puddles.
- Hats/collars to unlock for the cat.
- Day/evening lighting change after the nap.
- Volume and controls settings screen (icon based).
- Simple NPC navigation (NavigationRegion3D) so chasers path around stalls.
