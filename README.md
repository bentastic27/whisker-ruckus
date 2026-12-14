# Whisker Ruckus

An original, non-violent 3D cat mischief game for kids, made with Godot 4.8.
You are a cat in a sunny town square. Work through the picture list at the top of the
screen, then find the sunny cushion for a nap. Everything (models, sounds, music) is
generated in code, so there are no asset files and no text a young reader needs.

## Mischief list (v1)

| Icon | Task |
| --- | --- |
| Can tower | Knock over the tin cans by the fruit stall |
| Fish | Sneak a fish from the fish cart into your basket (pink flag). Don't let the fish seller see you! |
| Birds | Scatter the pigeons (run at them or meow) |
| Bell | Ring the bicycle bell (stand by the bike, press Grab) |
| Flowerpot | Hop up the crates and push the flowerpot off the shelf |
| Palette | Startle the painter (meow close by, or ring the bell) |
| Moon | After everything else: nap on the sunny cushion |

**Dress-up:** under the cat picker there's a row of things to wear (bow, collar, flower
crown, party hat, crown). They unlock as you collect trophies by finishing tasks.

**Settings:** pause, then press the gear. Slide the music note and the speaker to change
volume; the sparkles button is pretty graphics, the lightning bolt is fast graphics for
slower laptops (no shadows or smoothing).

**Saving:** progress saves by itself after every task. After picking a cat, the "Where to?"
screen shows the town square with a dot per task (green = done) and a gold star for every
finished round. Pick the town to carry on, or the small round-arrow button under it to start
that place over. Locked cards are places still being built. The save file lives in Godot's
user folder (`~/.local/share/godot/app_userdata/Whisker Ruckus/save.cfg` on Linux,
`%APPDATA%\Godot\app_userdata\Whisker Ruckus\save.cfg` on Windows); delete it to reset.

Stuck? After a minute without finishing a task, glowing orange paw prints show the way.
Anything with a soft glowing edge can be grabbed or poked. Pale gold gems float over anything still to do, and when none is in view a paw arrow at the screen edge points to the nearest one. Chickens potter about by the east houses just for fun.

**Notepad:** press Tab (or N, or Back on a gamepad), or click the notepad icon at the top
left, to open a handwritten list of the tasks. Finished ones are crossed off. The speaker
button reads the unfinished tasks out loud, and clicking any line (or any task icon in the
top bar) reads just that one. Read-aloud uses the computer's own offline text-to-speech:
built in on Windows; on Ubuntu it needs speech-dispatcher
(`sudo apt install speech-dispatcher espeak-ng` if the speaker button is greyed out).

## The garden (second place)

Pick the garden on the "Where to?" page. Its picture list:

| Icon | Task |
| --- | --- |
| Sock | Steal a sock off the washing line (the gardener will hang it back) |
| Tap | Turn the garden tap to start the sprinkler |
| Butterflies | Chase the butterflies over the flower bed |
| Pumpkin | Roll the big pumpkin into the pond |
| Leaves | Jump into the pile of leaves |
| Gnome | Knock over the garden gnome |
| Moon | After everything else: nap in the sunny spot by the hay barrow |

## The market (third place)

| Icon | Task |
| --- | --- |
| Yarn | Run off with a ball of yarn from the knitting stall (the knitter wants it back) |
| Balloons | Poke the balloon cart to let the balloons fly away |
| Melon | Roll a melon off the fruit table |
| Hat stand | Knock over the hat stand |
| Drum | Jump on the big drum (hop up the little step) |
| Box | Hop into the cardboard box |
| Moon | After everything else: nap on the rugs |

## The house (fourth place)

A cosy living room and kitchen with the roof left off, like a doll's house.

| Icon | Task |
| --- | --- |
| Milk | Sneak the milk carton off the kitchen counter (the cook wants it back; hop up the stool) |
| Vase | Knock the flower vase off the little table by the sofa (hop up the pouffe) |
| Sofa | Scratch the sofa three times (grab button next to it) |
| Blocks | Push over the tower of toy blocks |
| Piano | Step on five different keys of the rainbow piano mat |
| Mouse | Catch the wind-up mouse (pounce when it stops to wind down) |
| Moon | After everything else: nap on the window seat |

## The park (fifth place)

A green park with a duck pond, a little playground, a grassy hill and an open bandstand.

| Icon | Task |
| --- | --- |
| Slide | Climb up the steps and whizz down the slide |
| Swing | Push the swing two times (grab button next to the seat) |
| Chimes | Hop on the bandstand and ring the chimes (grab button) |
| Sandwich | Sneak the sandwich off the picnic blanket (the picnicker wants it back) |
| Ducks | Splash into the pond by the ducks |
| Ball | Roll the big striped ball off the hill (up the gentle slope from the west) |
| Moon | After everything else: nap on the cushion by the flower bed |

## The harbour (sixth place)

A stone quay with sheds, a long wooden jetty over calm water, a little fishing boat and
a flock of gulls. Things can be pushed into the sea, but the cat can't fall in.

| Icon | Task |
| --- | --- |
| Bucket | Tip over the bucket of fish on the jetty (run into it) |
| Boat bell | Hop on the boat and ring its bell (grab button) |
| Gulls | Make the seagulls fly away |
| Cap | Sneak the fisher's spare cap off the barrel (hop up the crate; the fisher wants it back) |
| Pots | Knock over the stack of lobster pots |
| Float | Push the red float off the end of the jetty into the sea |
| Moon | After everything else: nap on the coil of rope at the end of the jetty |

## The bakery and café (seventh place)

A bakery with the roof left off and a sunny café terrace out front.

| Icon | Task |
| --- | --- |
| Flour | Bat the flour sack in the corner, then walk through the spill for white paw prints |
| Bread | Knock over the tower of loaves |
| Croissant | Sneak the croissant off the counter (hop up the stool; the baker wants it back) |
| Umbrella | Spin the striped umbrella at the café table (grab button by the table) |
| Cup | Push a cup off a café table (hop up a chair first) |
| Shop bell | Hop on the crate by the door and ring the bell over it |
| Moon | After everything else: nap in the sunny window display |

## The farm (eighth place)

A red barn, a hen house, a little tractor, a hay trailer, a pig pen, a water trough and a
vegetable patch with a scarecrow.

| Icon | Task |
| --- | --- |
| Egg | Sneak an egg from the basket by the hen house (the farmer wants it back) |
| Tractor | Climb up onto the tractor seat (hop up the hay step, then the big wheel) |
| Trough | Splash in the water trough |
| Pig | Meow near the pen to wake the sleepy pig |
| Hay | Push a hay bale off the trailer (hop up the crate) |
| Scarecrow | Knock the scarecrow's hat off (grab button by its pole) |
| Moon | After everything else: nap in the hay by the barn |

## The beach (ninth place)

Soft sand, gentle waves, a striped lifeguard hut, beach towels, a rock pool with crabs and
an ice-cream van.

| Icon | Task |
| --- | --- |
| Sandcastle | Squash the sandcastle (just walk into it) |
| Flip-flop | Sneak a flip-flop off the towel (the sunbather wants it back) |
| Beach ball | Bump the beach ball off the towel |
| Van | Honk the ice-cream van's horn (grab button by the front bumper) |
| Crabs | Send the crabs scuttling into their rock pool (go near or meow) |
| Dig | Dig in the soft sand mound three times to find a shell |
| Moon | After everything else: nap on the towel under the parasol |

## The snowy hill (tenth place)

A log cabin with a smoking chimney, a sledging hill, a frozen pond, pine trees, a snowman
and gently falling snow.

| Icon | Task |
| --- | --- |
| Snowman | Bump the snowman so his head rolls off (grab button by him) |
| Sledge | Walk up the hill and hop in the sledge for a ride down |
| Ice | Skate across the frozen pond |
| Mitten | Sneak a mitten off the bench (the walker wants it back) |
| Snowballs | Knock over the pile of snowballs |
| Bells | Jingle the sleigh bells on the gate post |
| Moon | After everything else: nap on the blanket by the fire |

## The train station (eleventh place)

A little country platform with a parked train (a round green engine, a carriage and an
open wagon), a ticket kiosk, lamp posts, a platform clock and the station cat's basket.

| Icon | Task |
| --- | --- |
| Engine | Toot the whistle (grab button by the cord at the engine's step) |
| Wagon | Hop up the step and climb aboard the open wagon |
| Suitcases | Topple the stack of suitcases |
| Flag | Sneak the guard's green flag off the crate (the guard wants it back) |
| Tickets | Bat the ticket rack by the kiosk so the tickets flutter out |
| Trolley | Push the luggage trolley along the platform |
| Moon | After everything else: nap in the station cat's basket |

## The toy shop (twelfth place)

A big toy shop with the roof left off: shelves of toys, a counter, a ball pit, a rocking
horse, a wind-up robot, a music box, a giant spinning top, a dolls' house and a little
train going round its track.

| Icon | Task |
| --- | --- |
| Robot | Wind up the robot so it marches off (grab button by it) |
| Horse | Hop up onto the rocking horse's saddle |
| Music box | Open the music box (grab button by the little table) |
| Teddy | Sneak the teddy bear off the display table (the shopkeeper wants it back) |
| Ball pit | Jump into the ball pit |
| Top | Set the big spinning top whirring (grab button by it) |
| Moon | After everything else: nap on the big cushion in the reading corner |

## The fairground (thirteenth place)

A little travelling fair on the grass: a carousel that really turns, a big wheel, a
strongman bell, a coconut shy, a bumper car rink and a candyfloss cart, under bunting.

| Icon | Task |
| --- | --- |
| Carousel | Jump onto the turning carousel and ride round |
| Coconut | Knock a coconut off its post at the coconut shy |
| Candyfloss | Sneak the candyfloss off its stand (the seller wants it back) |
| Bumper car | Bump the blue bumper car across the rink |
| Strongman | Bat the strongman pad so the puck flies up and rings the bell |
| Big wheel | Meow at the big wheel to make its lights twinkle |
| Moon | After everything else: nap by the deckchair |

## The campsite (fourteenth place)

A clearing in the woods by a lake: a tent, a campfire with log benches, a canoe pulled up
on the shore, a lantern on a post, a woodpile, an owl up a tree and a hammock.

| Icon | Task |
| --- | --- |
| Tent | Sneak into the tent |
| Marshmallow | Sneak the marshmallow stick off the log bench (the camper wants it back) |
| Canoe | Hop into the canoe on the shore |
| Lantern | Bat the hanging lantern so it swings and glows |
| Owl | Meow under the tree so the owl wakes up and hoots |
| Firewood | Topple the pile of firewood |
| Moon | After everything else: nap in the hammock |

With more than four places, the "Where to?" book and the treasures page turn pages with
the purple arrows.

## Playing together (LAN)

Two computers on the same home network can each have a cat in the same place.

1. On the first computer, pick a cat, then on the "Where to?" page press the two-cats button and then the calling-cat button. That computer is the host.
2. On the second computer, open the same page. The host's computer shows up as a button (with its name); press it.
3. The host picks a place, and the friend follows automatically. Each sees the other's cat, and tasks done by either cat tick off for both.

The first time you host on Windows, Windows asks whether to allow Whisker Ruckus on networks: allow it on **private networks**. The game uses UDP ports 24680 (game) and 24681 (finding each other). On Ubuntu, `ufw` is usually off; if it is on, `sudo ufw allow 24680:24681/udp`.

The host's computer runs the pushable things and the grown-ups; the friend's computer shows them and sends its cat's bumps, grabs and drops to the host. Grown-ups chase any cat that runs off with their things, and take them back. Set-pieces like the balloons, sprinkler, pigeons and butterflies happen on both computers. The chickens and the flight paths of pigeons and butterflies are still worked out separately on each computer.

## Controls

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move | WASD or arrow keys | Left stick / D-pad |
| Jump | Space | A |
| Grab / drop / bat at | E, Shift or Enter | X or B |
| Meow | Q or M | Y |
| Turn camera | Z / C, or hold right mouse and drag, wheel to zoom | Right stick |
| Notepad (to-do list, read aloud) | Tab or N | Back / Select |
| Pause (resume / restart / quit) | Esc or P | Start |
| Photo mode (fly, frame, snap) | F | Right stick click |
| Fullscreen | F11 | |

## Running the prebuilt game

**Ubuntu / Linux (x86_64):** unzip `WhiskerRuckus-linux-x86_64.zip`, then
```
chmod +x WhiskerRuckus.x86_64
./WhiskerRuckus.x86_64
```
Needs a GPU driver with OpenGL 3.3 (any normal desktop install has this).

**Windows:** unzip `WhiskerRuckus-windows.zip` and double-click `WhiskerRuckus.exe`.
The exe isn't code-signed, so SmartScreen may warn: click "More info" then "Run anyway".

## Building from source

1. Install Godot 4.8 (standard build, not .NET) and its export templates
   (Editor > Manage Export Templates > Download).
2. Open this folder in Godot and press F5 to play, or export:
```
godot --headless --path . --export-release "Linux" builds/linux/WhiskerRuckus.x86_64
godot --headless --path . --export-release "Windows" builds/windows/WhiskerRuckus.exe
```

## Making a release

`.github/workflows/release.yml` builds Linux, Windows and macOS (Apple Silicon)
zips and publishes them as a GitHub release titled with the date (YYYY-MM-DD;
a second run on the same day becomes YYYY-MM-DD-2, and so on). It never runs on
its own: it only starts when you run it by hand. With the GitHub CLI:

```
gh workflow run release.yml --repo bentastic27/whisker-ruckus --ref claude/project-thread-anltvl
```

`--ref` picks the branch to build from. The latest game work lives on
`claude/project-thread-anltvl`; use `--ref main` to build main instead.

Then watch it and open the release when it finishes (about 5 to 10 minutes):

```
gh run watch --repo bentastic27/whisker-ruckus $(gh run list --repo bentastic27/whisker-ruckus --workflow release.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh release view --repo bentastic27/whisker-ruckus --web
```

You can also start it from the website: Actions > Release builds > Run workflow,
then pick the branch.

## Developer checks

The **Autotest** workflow (`.github/workflows/autotest.yml`) runs the four area
playthroughs below on every push and pull request and fails if any does not end with
`won=true`. The town run also checks that the save file survives an interrupted save.

```
# scripted playthrough of every task; prints [autotest] lines and should end with won=true
xvfb-run -a godot --path . --rendering-driver opengl3 -- --autotest
# same for the garden; should end with garden won=true
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=garden --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=market --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=house --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=park --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=harbour --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=bakery --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=farm --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=beach --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=snow --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=station --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=toyshop --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=fair --autotest
xvfb-run -a godot --path . --rendering-driver opengl3 -- --area=camp --autotest
# LAN play: run a host and a client side by side (prints [nettest] lines)
xvfb-run -a godot --path . --rendering-driver opengl3 -- --nettest=host &
xvfb-run -a godot --path . --rendering-driver opengl3 -- --nettest=client
# screenshots from several viewpoints
xvfb-run -a godot --path . --rendering-driver opengl3 -- --shots=/tmp/shots
```

## Code map

- `scripts/main.gd` builds the town square, props and tasks
- `scripts/cat.gd` player cat; `scripts/npc.gd` townspeople (they follow a walkable map baked in `main.gd` `_bake_nav`); `scripts/pigeons.gd` the flock
- `scripts/hud.gd` + `scripts/icon.gd` picture-only UI drawn in code
- `scripts/fx.gd` comic pop-up words, dust puffs, confetti
- `scripts/paws.gd` hint paw-print trails and painty footprints
- `scripts/wind.gd` breeze that sways trees, flowers, awnings and grass
- `scripts/garden.gd` the garden area (layout, tasks, gardener, butterflies)
- `scripts/market.gd` the market area
- `scripts/net.gd` LAN play (autoload `Net`: ENet host/join, UDP discovery, puppet cats, shared tasks)
- `scripts/controls.gd` button remapping
- `scripts/house.gd` the house area (kitchen, living room, piano mat, wind-up mouse)
- `scripts/park.gd` the park area (pond and ducks, slide, swing, hill, bandstand, picnic)
- `scripts/harbour.gd` the harbour area (quay, jetty, boat, fisher); `scripts/gulls.gd` its seagulls
- `scripts/bakery.gd` the bakery and café area (counter, baker, flour, terrace tables)
- `scripts/farm.gd` the farm area (barn, coop, tractor, trailer, pig pen, scarecrow)
- `scripts/beach.gd` the beach area (towels, sandcastle, ice-cream van, rock pool, crabs)
- `scripts/snow.gd` the snowy hill (cabin, sledge ride, frozen pond, snowman, snowfall)
- `scripts/station.gd` the train station (engine, carriage, open wagon, kiosk, trolley)
- `scripts/toyshop.gd` the toy shop (ball pit, rocking horse, robot, music box, spinning top)
- `scripts/fair.gd` the fairground (turning carousel, big wheel, strongman, coconut shy, bumper cars)
- `scripts/camp.gd` the campsite (tent, campfire, canoe, lantern, owl, woodpile, hammock)
- `scripts/pointer.gd` the paw arrow that points to the nearest unfinished task
- `scripts/photo.gd` photo mode; `scripts/daynight.gd` day and night cycle
- `scripts/save.gd` save file (progress, stars, cat colour)
- `scripts/sfx.gd` synthesized sounds and music loop
- `scripts/build.gd` low-poly mesh helpers with soft pastel materials (every colour goes through `B.soften`); `scripts/outline.gdshader` is the old ink outline, now unused; `scripts/devtest.gd` autotest/screenshots

## Credits

Handwriting font: Patrick Hand by Patrick Wagesreiter, SIL Open Font License 1.1 (`fonts/OFL.txt`).

## License

The game's code is released under the MIT License (`LICENSE`). The bundled font keeps
its own SIL Open Font License (`fonts/OFL.txt`).
