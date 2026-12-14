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
- Hints + paw prints (2026-12-12): after 60 s with no task finished, a trail of glowing
  orange paw prints walks from the cat toward the nearest unfinished task (to the crates
  for the flower pot, to the basket while carrying a fish), repeating every 25 s. Paint
  splats by the easel and the fountain give painty/wet paws that leave fading prints
  (`scripts/paws.gd`).
- Expressive faces (2026-12-12): townsfolk swap between normal, surprised (big eyes,
  open mouth, raised brows), grumpy (cross brows, frown, steam puffs while chasing) and
  happy (squinty eyes, smile, when the cat meows hello). Carrying a fish back, they
  shake a comic fist for a moment. Faces are swappable nodes (`npc.gd set_face`).
- Wind and wobble (2026-12-12): one cheap breeze loop (`scripts/wind.gd`) sways tree
  tops, flowerbed flowers, scalloped awning edges and new grass tufts, with slow gusts
  rolling west to east. Props the cat bumps do a jelly squash (`Fx.jiggle`).
- Storybook menus (2026-12-12): start, "Where to?", pause and win screens are pages of a
  little storybook (cream double page, stitched spine, cover border, paw/star/yarn
  doodles) that flip open with a paper swish; picking a cat turns the page.
- Settings page (2026-12-12): gear button in the pause book opens an icon-only page with
  music and sound volume sliders (own audio buses) and a pretty/fast graphics switch
  (fast = no ink outlines, no shadows, no MSAA). Saved in user://save.cfg [settings].
- Adaptive music (2026-12-12): a synthesized tiptoe layer (staccato plucks + soft ticks,
  same tempo and length as the main loop) crossfades in while the cat carries something
  or the fish seller is alerted/chasing; music ducks under the task fanfare
  (Music -> MusicDuck -> Master buses).
- Tilt-shift toy look (2026-12-12): single-pass screen blur at the top and bottom of the
  screen plus a touch of saturation (`scripts/tiltshift.gdshader`, its own CanvasLayer
  under the HUD), works in the Compatibility renderer. Toggle on the settings page; off
  in fast graphics.
- Garden area (2026-12-12): second playable area, picked on the "Where to?" page (the
  scene reloads into it). Cool greens, picket fence, back of the house, shed, veg patch.
  Tasks: steal a sock off the washing line (the gardener hangs it back), turn the garden
  tap to start the sprinkler, chase the butterflies, roll the pumpkin into the pond, jump
  into the leaf pile, knock over the gnome, then nap by the hay barrow. `scripts/garden.gd`.
  Pause and win pages gained a storybook button back to the title. Restart now restarts
  the current area. Garden autotest: `-- --area=garden --autotest` ends `garden won=true`.
- Treasures page (2026-12-12): a cat-bed button on the "Where to?" page opens "My
  treasures": the cat bed, a gold star per finished round (all places), and a shelf per
  place with a trophy icon for every task ever done (faint until won). Trophies persist
  in user://save.cfg [trophies].
- Market area (2026-12-12): third playable area, a warm terracotta market hall with
  string lights. Tasks: run off with a ball of yarn (the knitter wants it back), let the
  balloons go at the balloon cart, roll a melon off the fruit table, knock over the hat
  stand, jump on the big drum, hop into the cardboard box, then nap on the rugs.
  `scripts/market.gd`; check `-- --area=market --autotest` ends `market won=true`.
- Cat animation (2026-12-12): ears on pivots that twitch now and then; after ~5 s standing
  still the cat picks an idle pose: loaf (paws tucked, tail curled round), a big stretch,
  or a quick paw groom. Townsfolk reactions are covered by the expressive faces.
- Dress-up (2026-12-12): a row of things to wear under the cat picker: bow (2 trophies),
  collar with bell (4), flower crown (7), party hat (10), crown (14). Locked ones show a
  padlock and say "finish more tasks". Choice saved as settings/outfit; built on the cat
  model in `cat.gd _dress_up`. (Multiplayer sync comes with the LAN item.)
- Smart camera (2026-12-12): looks a little ahead of where the cat runs, pulls back while
  carrying something or while a townsperson is after the cat, and slowly swings back
  behind the cat when running roughly forward and the camera hasn't been touched for
  2.5 s. Spring arm still keeps it out of walls. Mouse wheel sets `cam.zoom`.
- **Day and night cycle**: a gentle seven-minute day in every area. Morning, bright noon and a golden afternoon, then a soft blue evening (never fully dark) where lamp bulbs glow and crickets take over from the birds' chirps.
- **Photo mode**: F, right-stick click or the camera button on the pause book. The world freezes and a free camera flies around the cat (kept near it and above the ground). Pick a paw, star or heart frame, then snap: a shutter click, a flash, and an instant-photo pops up. PNGs are saved to Pictures/Whisker Ruckus (or the game's own folder if Pictures isn't there).
- **The house** (fourth area): a cosy doll's-house living room and kitchen in warm indoor tones. Seven new picture tasks: sneak the milk (the cook in a chef's hat wants it back), knock the vase off the side table, scratch the sofa, topple the toy block tower, play the rainbow piano mat, catch the wind-up mouse, then nap on the window seat. It is now open on the "Where to?" page and on the treasures shelf.
- **Button remapping**: a gamepad button on the settings page opens a Buttons page. Each action (jump, grab, meow, photo, notepad) has its picture, a keyboard chip and a gamepad chip. Click a chip and press the new key or button; Esc cancels and the restart button puts the defaults back. Choices are saved, and the help lines follow them.
- **Mac builds**: every build now has an Apple Silicon macOS export (ad-hoc signed, not notarized).
- **Soft restyle** (Ben's new art direction, replacing the cel-shaded chunky look): flat, gentle wrap shading with no ink outlines; every colour calmed into a muted pastel by `B.soften`; soft, lighter shadows; paler sky and day/night keys; a higher, gentler camera (narrower lens, further back). The cat and people now have true-to-life proportions: a long, slim cat with a small head, thin legs, a long tail and amber eyes, and people about 1.75 m tall with small heads, long legs, dot eyes and no blush. Pop-up words, gems, grab glow and market lights are all toned down. The toy blur now defaults to off. Original models throughout.
- **LAN play, part 1**: "Play together" page (two-cats button on "Where to?"). Host with one button; other computers find hosts by UDP broadcast and join by tapping a picture. Friends follow the host's place, see each other's cats (puppets, about 15 updates a second), hear each other's meows, and share one task list. Tested with two copies of the game over localhost (`--nettest=host` / `--nettest=client`), including following the host into the garden. Firewall notes are in the README.
- **LAN play, part 2**: the host's physics is the real one. It sends moved props and every grown-up 10 times a second (with a full refresh every 2 s), and friends' computers show them (props frozen and eased toward the host's positions, grown-ups as puppets with matching faces). A friend's cat sends sideways bumps, grabs and drops to the host. The host carries friend-held items in that friend's cat's mouth, and drops them if the friend leaves. Standing on a prop no longer shoves it.
- **LAN play, part 3** (2026-12-13): grown-ups on the host watch every cat, including friends'. Run off with a guarded thing on a friend's computer and the grown-up chases that cat, the friend's cat does the shoo hop, and the item goes back. Tasks done on another computer now also play their one-off effect here: balloons, sprinkler, butterflies, leaf pile, pigeons, bell and the painter's surprise. The two-copy nettest covers the chase and the pigeons.
- **Next-task pointer** (2026-12-14): a soft cream badge with a paw print and a little arrow tip sits at the screen edge, pointing toward the nearest unfinished task's gem (the nap spot once it shows). It slides along the edge as the cat turns and fades away when that gem is on screen. Hidden on menus, in photo mode and after the win. The town autotest checks it with a test gem in view and behind the camera.
- **The park** (2026-12-14, fifth place): a hedged green park with paths, a flower bed, benches and lamp posts. A duck pond (mum and two ducklings paddling in a line; they flap and quack when the cat splashes in), a slide with easy hop steps, a swing that goes higher with each push, a grassy hill with a gentle ramp and a big striped ball, an open bandstand with bunting and pastel chimes, and a picnic blanket with a watchful picnicker. Seven picture tasks: slide, swing, chime, sandwich, ducks, ball, nap. New icons, notepad lines, treasures shelf (the page is a bit more compact to fit five shelves), LAN effects, its own `--area=park --autotest`, and CI runs it too.
- **Smarter grown-ups** (2026-12-14): every place bakes a walkable map from its solid things (walls, stalls, tables, sofas, the hill) when it loads (about 10 ms). Grown-ups chasing the cat, carrying things home or walking back to work now follow a path round furniture instead of bumping into it, and only walk the last straight bit directly (so the old unsticking sidestep still helps at counters). The house autotest checks that a path past the kitchen table bends round it.
- **The harbour** (2026-12-14, sixth place): a stone quay with pastel sheds, bollards and lamp posts, a long wooden jetty over calm water, a little moored fishing boat with a wheelhouse, a lighthouse out on a rock, and a flock of seagulls (a gull version of the pigeon flock). Cat-only walls along the water's edge keep the cat out of the sea, while things can still be pushed in (the float bobs on the water). Seven picture tasks: tip the bait bucket, ring the boat's bell, scatter the gulls, sneak the fisher's spare cap, topple the lobster pots, push the float into the sea, nap on the coiled rope. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=harbour --autotest` (also in CI).
- **Area picker for more places** (2026-12-14): the "Where to?" book shows four places a page, with soft purple arrows to turn the page (faint when there's no page that way), and opens on the page with the current place. The treasures page pages its shelves the same way.
- **The bakery and café** (2026-12-14, seventh place): a bakery with the roof left off (oven, bread shelves, a long counter with a glass cake case and hanging lamps) and a café terrace out front with tables, chairs, planters and a striped umbrella. Seven picture tasks: bat the flour sack and walk through the spill for floury paw prints, topple the tower of loaves, sneak the croissant (the baker wants it back), spin the café umbrella, push a cup off a table, hop on the crate and ring the shop's door bell, nap in the window display. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=bakery --autotest` (also in CI).
- **Gems bob and spin again** (2026-12-14): the floating task gems now get their little bob-and-spin script before they enter the scene, so it actually runs (it never did before, because a script attached after a node is in the tree gets no `_ready`/`_process`).
- **Camera near walls** (2026-12-14): invisible boundary walls (garden, market, house doorway, park, harbour, bakery) are tagged `bounds`, and the camera's spring arm ignores them, so it keeps its high gentle view by the edges instead of zooming in tight. The harbour's cat-only sea walls were already on their own layer.
- **Pokes before grabs when closer** (2026-12-14): the grab button bats the nearest poke target (bell, swing, umbrella, sofa, tap...) when it is closer than anything grabbable, instead of always grabbing first.
- **The farm** (2026-12-14, eighth place): a red barn with a hay loft, a hen house with pottering hens, a small round-nosed tractor, a hay trailer, a water trough, a mud pen with a sleeping pig (breathing, with "z z z"), and a vegetable patch with a scarecrow, inside a post-and-rail fence with hills beyond. Seven picture tasks: sneak an egg (the farmer wants it back), climb onto the tractor seat, splash in the trough, meow to wake the pig (the first task that uses the meow), push a hay bale off the trailer, knock the scarecrow's hat off, nap in the hay. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=farm --autotest` (also in CI).
- **The beach** (2026-12-14, ninth place): soft sand down to gently lapping waves (a cat-only wall keeps the cat out of the sea), a striped lifeguard hut on stilts, beach towels with a sunbather, a sandcastle with bucket and spade, an ice-cream van with a cone on the roof, a rock pool with three pottering crabs, dunes with grass tufts and a parasol. Seven picture tasks: squash the sandcastle, sneak a flip-flop (the sunbather wants it back), bump the beach ball off the towel, honk the van's horn, send the crabs into the rock pool, dig the sand mound three times for a shell, nap under the parasol. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=beach --autotest` (also in CI).
- **The snowy hill** (2026-12-14, tenth place): gently falling snow, a log cabin with a smoking chimney, a flat-topped hill with a long sledging slope and little flags, a frozen pond, snowy pine trees, a snowman with a scarf and top hat, a bench with a walker in a bobble hat, a pile of snowballs, a gate with sleigh bells and a crackling fire pit with a blanket. Seven picture tasks: bump the snowman so his head rolls off (a real rolling ball), ride the sledge down the hill (the cat sits in it and whooshes down), skate across the pond (a little twirl), sneak a mitten (the walker wants it back), knock over the snowballs, jingle the sleigh bells, nap by the fire. New "whoosh" sound and bobble-hat grown-up. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=snow --autotest` (also in CI).
- **Paw prints in snow and sand** (2026-12-14): on the beach and the snowy hill the cat leaves a trail of soft paw prints that fade after a while (places opt in with `paws.ground_col`). The snow autotest checks that a short walk leaves prints.
- **The train station** (2026-12-14, eleventh place): a country platform called Whisker Junction with a parked train (a round green engine with a brass dome and chimney, a cream and maroon carriage, and an open wagon with benches), gravel and sleepers, a ticket kiosk, lamp posts, a platform clock, benches, flower tubs and the station cat's own basket. Seven picture tasks: toot the whistle (steam puffs from the chimney, new "toot" sound), climb aboard the open wagon, topple the suitcases, sneak the guard's green flag (the guard wants it back), scatter the tickets, push the luggage trolley, nap in the station cat's basket. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=station --autotest` (also in CI).
- **The toy shop** (2026-12-14, twelfth place): a big toy shop with the roof left off, pale blue walls with bunting, shelves of toys, a counter with a sweet jar, a ball pit, a rocking horse, a dolls' house, giant alphabet blocks, a little train going round its track and a reading corner with plush friends. Seven picture tasks: wind up the robot (it marches off, arms swinging), ride the rocking horse (it rocks), open the music box (lid opens, a tiny dancer spins, new music-box tune), sneak the teddy (the shopkeeper wants it back), dive into the ball pit, set the big top spinning (it wobbles and topples), nap on the big cushion. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=toyshop --autotest` (also in CI).
- **Page dots in the "Where to?" book** (2026-12-14): with twelve places the book has three pages, so a row of little dots under the cards shows which page you're on. Checked the treasures page with three pages too (screenshots `00b3_areas_page3`, `00c3_treasures_page3`).
- **The fairground** (2026-12-14, thirteenth place): a travelling fair on the grass with crossing paths, bunting on poles, a carousel that really turns (the cat rides round on it, horses bobbing), a big wheel with level-hanging cars, a strongman pole, a striped coconut shy, a bumper car rink and a candyfloss cart. Seven picture tasks: hop onto the carousel, knock a coconut off, sneak the candyfloss (the seller wants it back), bump the bumper car, ring the strongman bell (the puck flies up the pole), meow to light up the big wheel, nap by the deckchair. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=fair --autotest` (also in CI).
- **The campsite** (2026-12-14, fourteenth place): a woodland clearing by a lake (cat-only wall at the water), with a tent, a crackling campfire and log benches, a red canoe on the pebbly shore, a lantern on a post, a staked woodpile, an owl asleep on a branch and a hammock between two trees. Seven picture tasks: sneak into the tent, sneak the marshmallow stick (the camper wants it back), hop into the canoe (it rocks), bat the lantern (it swings and glows), meow to wake the owl (it opens its eyes, flaps and hoots, new "hoot" sound), topple the firewood, nap in the hammock. Icons, notepad lines, treasures shelf, LAN effects, its own `--area=camp --autotest` (also in CI).
- **Friend tags in LAN play** (2026-12-14): each friend's cat has a little coloured drop floating over it (same colour for that friend all game), so two cats of the same colour can be told apart. The LAN test checks the tag is there.
- **Passing showers** (2026-12-14): in the garden and the park a gentle rain shower drifts over now and then (first after a minute and a half, about half a minute long, with a soft pitter-patter), then clears up (scripts/rain.gd). The garden autotest starts one and checks it stops on its own.

## Next
Work roughly top to bottom; nightly runs do items back to back until time runs out.

1. **Laptop performance check** (needs Ben's Windows laptop): check frame rate and merge
   static decor into fewer meshes if slow (the fast graphics switch already exists).
2. **LAN play on the real computers** (needs Ben): try the Ubuntu desktop + Windows laptop
   (and the Mac) together and fix whatever turns up; then maybe a little colour tag over
   friends' cats.
3. **Polish ideas** (until Ben has tried the builds): more places (library, aquarium,
   castle playground); puddles that splash after the rain.
- Ongoing: tune fish seller sight range/speed and camera from the kids' play.

## Ideas
- (moved into Next: task pointer, NPC navigation)
