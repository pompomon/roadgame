# Tricks: the Warp, the Mirage and the Decoy Car (SL)

- **Status:** draft, 2026-11-29, for the owner's review. On 2026-11-28 the owner answered SLIDE_PLAN.md's Q1 and Q9: slides, and with them the warp (SLIDE §5.12), the mirage exit (SLIDE §10.1) and the lure car (SLIDE §10.2), which the owner calls the decoy car, with every other default kept. So SL builds four tricks, and this plan adds the last three to its stack.
- **Scope:** three tricks, each from a stream of its own, on top of SLIDE_PLAN.md's PRs 1–3:
  - **The warp** (PR 4): a band of a straight's rows bulges to one side on screen and comes back. Only the picture bends: the tiles, the sim and the props stay as they are, and the car bends with the road (§5.2).
  - **The mirage** (PRs 5 and 6): at some decoys, a shimmering road leads off along the turn that the decoy doesn't offer, the one that leads up the screen. It looks like road, but a car that takes it leaves the road (§5.3).
  - **The decoy car** (PR 7): a half see-through car drives ahead of the player's, and at some junctions takes an exit: the correct one, or at a share, a wrong one (§5.4).

  PR 8 sums up both plans. The lying signposts (SLIDE §10.3) are left for later (§9).
- **Verified with:** P8, a Python model of the road with every trick, on 1,000 seeds a road (§6.5); P10 and P11, Godot 4.7.2 probes of the warp's and the mirage's look in Movie Maker frames; and §5.3.2's proof that a mirage keeps the road valid. All are on `sl/prototype` at de34366. P9, the warp's frame cost, and P12, the decoy car's look, run before PRs 4 and 7 (§4.1).
- **Precedence (Δ):** where this plan marks Δ, it replaces:
  - SLIDE_PLAN.md §5.12 (the warp on a `CanvasLayer`, easing before the car), §10.1 and §10.2, and the parts of its §4, §5.11, §6.4 and §7 that make PR 3 the last;
  - greybox_atlas.gd:2–3's rule that the road on screen is exactly the road the off-road test sees (X21);
  - the light rule, that above `VEIL_Z` only glows are drawn (X24), and that only `Headlights`' material on `RoadLayer` lights the road (X25). This plan's PR widens it in `.github/instructions/light.instructions.md:9` and AGENTS.md §2, as HEADLIGHTS' plan did (#117), so PRs 4 and 6 are reviewed by the rule they follow. docs/DAYNIGHT.md's account of it changes in PR 8 (§5.7);
  - the list of streams in IP §5.3 and D8, which gains `warp`, `mirage` and `lure` beside SLIDE's `slide` (X28).

  Elsewhere SLIDE_PLAN.md, IP, plan.md and the docs hold.
- **Reference code:** `main` at 27437ae (2026-11-28, #130). Every line cited is at that commit. SLIDE_PLAN.md cites e73f96d, and PF's PRs between the two (#126–#130) change no file in `road/`, `car/` or `areas/`.
- **Prerequisites:** SLIDE_PLAN.md's PRs 1–3. The warp reads `_slide_at` and `slide_roll()` (SLIDE §5.2), and §5.3.2's proof rests on the shapes that slides give the road (SLIDE §5.2, §5.7.1).
- **IDs:** this plan carries on SLIDE_PLAN.md's: findings X17–X38, and E11–E22, P8–P12, Q10–Q17 and N28–N54. "SLIDE §x" is a section of SLIDE_PLAN.md. Branches are `sl/…`, and commits are `<area>: <what> (SL PR <k>)`.

## 1. Goal and exit criteria

A slide fools players who read bends, but not those who go by the screen (SLIDE X1) or count the turns taken at junctions. The owner wants more players fooled, in more ways, so three tricks join it:
- the **warp** fools the same bend readers as a slide, with no change to the road or the sim;
- the **mirage** fools the screen's readers and the counters: at a decoy, it shows the turn that they expect, where there is none;
- the **decoy car** fools players who follow a car ahead rather than keep count.

None changes the pattern, a junction's exits, or what a turn decides. Only the mirage shows road where a car can't drive, and its shimmer is its tell.

```
A mirage, map, N up and W left:             The decoy offers straight on (N, its correct exit)
                                            and the down turn (E, a dead end). The mirage draws
               │ N: straight on             the up turn (W) as road with a shimmer, so the
               │                            decoy looks like a crossroads that offers the turn
  ░░░░░░░░░░░░░┼──────── E: a dead end      the pattern expects. On screen, N is up-right and
  W: the mirage│                            W up-left: the mirage leads up the screen.
               │ S: the car comes from here
```

**Who each trick fools.** SLIDE X2's rules, on an N road where the next turn is left, and one rule more:

| The player's rule | Warp | Mirage | Decoy car |
|---|---|---|---|
| Turn up the screen, else go straight on (SLIDE X1) | not fooled | **fooled:** a turn leads up | not fooled |
| Alternate the turns taken at junctions (plan.md:28) | not fooled | **fooled:** the expected turn shows | not fooled |
| SLIDE X2's three rules that read bends | as a slide to the warp's side would, if the bulge reads as a bend and a bend back. "Flip at every bend" sees three bends, and is **fooled** | **fooled** if the rule expects the up turn there | not fooled |
| Follow the car ahead | not fooled | not fooled: no decoy car drives at a mirage (X29) | **fooled** when it takes a wrong exit |

A fooled player takes a wrong exit: at a mirage, the mirage itself, which leaves the road beside the decoy (§5.3.3).

**The honest limit.** Only the mirage fools players who go by the screen or keep count, and only at the Desert's decoys, about 1.9 a run at Q11's chance (§6.5). Its shimmer is the tell, and a player who has met one may learn it. The warp fools at most the players that a slide fools. The decoy car fools only players who follow it, and if it lies half the time they soon stop (SLIDE §10.2).

| E# | Criterion | Checked by |
|---|---|---|
| E11 | **The warp's placement.** A straight warps only where §5.2.1 allows, and there with its area's `warp_chance`, to within 0.05 over a test's straights. So it never warps in these places:<br>• the start straight;<br>• the tutorial's straights;<br>• a pit stop's straight;<br>• a set piece;<br>• a straight that slides;<br>• a straight shorter than `WARP_BAND_TILES` + 2·`WARP_MARGIN_TILES`, 6 tiles.<br>At least `WARP_MARGIN_TILES` straight tiles lie before the band and after it. It bulges to the next turn's side, or at `warp_back_share` to the other. The finishing straight warps as the endless one does. | `test_road_generator_tricks.gd` |
| E12 | **A warp is only a picture.** With every eligible straight warping, the road's tiles, its slides and its junctions match those at chance 0 but for `warp_side`, and no code but `Warps` and the tests reads that. | `test_road_generator_tricks.gd`; review |
| E13 | **The warp's look.** Movie Maker frames in each area that warps, at 2, 4 and 7 tiles/s, to each side, by day and by night with the headlights. The road must bulge and come back, the car must ride it on its lane, and nothing may streak at the screen's sides (X32). The Fold4 checks follow (§6.4). | P10; the owner |
| E14 | **The warp's cost.** In Firefox and Chrome, with a band always in view, docs/PERF.md E2's floors hold (line 10), and no scene runs more than 1 fps slower than without bands. If P9 finds otherwise, Q15's default holds instead: the plan records P9's measures, and the Web build draws no band and makes no copy. The Fold4's frame rate holds through bands. | P9; if Q15's default applies, `test_no_bands_on_the_web`; the owner |
| E15 | **The road stays valid with mirages.** For seeds 0–199 of the game's road, the road home and `endless()`, with every trick at a chance of 1 in every area and Q5's slides, and again with every slide backward, each road:<br>• is a connected path, and overlaps no tile, mirage tiles included;<br>• keeps every junction's wrong exits as R5 says (SLIDE E2);<br>• gives each mirage the length its roll asks.<br>The tests check that each schedule they build is valid, and that mirages were laid. The path is the same with mirages and without: the path tiles' signatures without their branches (the slice that `test_road_generator_determinism.gd:58` takes) match at mirage chances 0 and 1. The tutorial lays none, and no area whose `min_straight` is below `MIRAGE_MIN_STRAIGHT` does (§5.3.1). The occupancy holds every mirage tile, and frees each with its junction. P8 runs the same checks on 1,000 seeds a road, with the gaps that §6.5 lists. | `test_road_generator_tricks.gd`, `test_road_buffer.gd`; P8 |
| E16 | **A mirage is no road.** A car on a mirage is off the road, as on grass, and leaves no skid marks there. Each way onto it and off it ends the run, or doesn't, as §5.3.3 says: turning in at the decoy; cutting in from the tile before; a step that ends beside the decoy, or farther back; driving back into a passed decoy's mirage; health that runs out off the road; and coming back onto the junction, onto the path past it or onto its dead end. | `test_car_sim_mirage.gd` |
| E17 | **The mirage's look.** Movie Maker frames by day and by night with the headlights: the decoy reads as a crossroads, the mirage is lit in the cone as the road is, and its shimmer shows from a tile past the junction. `RoadLayer` draws nothing on its cells. The Web build draws it in Chrome and Firefox with no WebGL error. | P11; the owner; PR 6 |
| E18 | **The decoy car's choices.** At each junction past the tutorial that has no mirage, it drives with its area's `lure_chance`, to within 0.05 over a test's junctions. It takes a wrong exit at `lure_lie_share` among the junctions that have one laid, and otherwise the correct exit. No other stream changes. | `test_road_generator_tricks.gd` |
| E19 | **Its route and look.** It keeps `LURE_LEAD_TILES` ahead of the player along the road, takes its exit at the junction, faces its way with its wheels turning, fades in and out, and is gone once the run is over. Movie Maker frames by day and by night, and on a warp. | `test_lure_car.gd`; P12; the owner |
| E20 | **The drives.** `test_drive_to_the_end.gd` (SP's E1) and `test_autopilot_300_turns` pass with Q10–Q12's chances, and with every trick at a chance of 1 in the prototype's run of the suite (§4.1 step 5): no trick changes the time. For seeds 0–2, with Q5's slides, the autopilot drives the game's road with the warp's, the mirage's and the decoy car's chances at 1 and at 0, and meets the same slides, turns and arrival tick (`test_tricks_change_no_drive`). | GUT |
| E21 | **The digests.** `PATH_DIGEST` holds in PRs 4–8, and `ROAD_DIGEST` changes only in PR 6, when the Desert's mirages turn on (`test_road_generator_determinism.gd:11–12`). | GUT |
| E22 | **Docs and CI.** The docs change as §5.7 says, and docs/SLIDE.md and docs/TRICKS.md replace the plans. Every check passes, and `git status --porcelain` prints nothing. | CI; PR 8 |

## 2. Findings

By severity. Each says what is wrong, the evidence, and the fix.

### High

- **X17. The warp needn't ease before the car (Δ SLIDE §5.12).**
  - **What:** SLIDE §5.12 put the warp on a `CanvasLayer` over the whole view. It bent the car with the road, but put both up to a tile from where the simulation has them, against greybox_atlas.gd:2–3's rule that the road on screen is the road the off-road test sees. To keep the rule, the bend had to ease to nothing before the car reached it, and a bend that straightens as the player nears is soon seen through.
  - **Evidence:** P10 (§6.5). A band drawn as World's last child, after all that World draws, bends the road, the car on it and the props alike, by day and by night. In frames 150–190 of the Desert's run, the car rides the bulge on its lane. No glow lay in a band: the Desert has no lit props, and the Village's night run (seed 3, `--hour=22`) caught none, so §4.1 step 3 checks the glows.
  - **Fix:** the band is World's, and never eases (§5.2.2). Every pixel of a row within `WARP_WINDOW_TILES` of the centreline moves by the same amount, so on screen the car keeps the place on the road that the simulation gives it, and the off-road test judges what the player sees. The rule gains the warp's exception (X21). What changes is the picture's shape: the car and the props lean (X30).
- **X18. A rect copy reads the wrong pixels.**
  - **What:** the band reads the screen through `hint_screen_texture`. A `BackBufferCopy` in `COPY_MODE_RECT` copies its rect as screen pixels with no canvas transform in 4.7.2's Compatibility renderer (drivers/gles3/rasterizer_canvas_gles3.cpp:414–421), so the band read pixels from elsewhere, and the road stayed straight.
  - **Evidence:** P10's frames with each copy mode. With a rect copy the road stayed straight; with a viewport copy, and with none, it bent. With none, the band relies on being the first item outside a canvas group to read the screen: the Compatibility renderer copies the screen for that item and lets later ones reuse its copy (rasterizer_canvas_gles3.cpp:429–433, 532). Today the band is that item: Lamps, a `CanvasGroup`, reads its own group's buffer through its shader, which takes no such copy (lamps.gd:2, lamps.gdshader:1–8, line 429). A reader added before the bands would take the copy first, and the bands would show the picture as it was then.
  - **Fix:** one `BackBufferCopy` in `COPY_MODE_VIEWPORT`, just before the bands. Its copy is taken at its place in the draw order, after all that World draws below the bands, whatever read the screen before it (line 414). It copies the whole view whenever it is visible, whatever its rect (Godot's servers/rendering/renderer_canvas_cull.cpp:260), so `Warps` shows it only while a band is in view (§5.2.2, X23).
- **X19. A mirage keeps the road valid.**
  - **What:** a mirage claims cells, as a dead end does, so that no prop, dead end or path tile is laid on it. A cell that the path or a dead end later needs would bend the path or cut the dead end, against R5.
  - **Evidence:** §5.3.2's proof, which needs the straights before and after a mirage's decoy to be at least 3 tiles. P8 on 1,000 seeds of the pier and home roads and 250 endless roads of 300 turns in Rural, the Village, the Desert and a wide fixture of 2–12-tile straights, with every trick at 1, Q5's slides and every slide backward: every mirage gets its full length, and no dead end is dropped or short (§6.5). P8 has no guard: on the wide fixture alone, mirages vetoed 238 backward slides, so the path changed there, though every road stayed valid.
  - **Fix:** a mirage lies only at a decoy, along the turn that the decoy doesn't offer, as long as `_free_run()` allows, and is claimed (§5.3.1). It lies only in an area whose `min_straight` is at least `MIRAGE_MIN_STRAIGHT`, 3. It can cut only a later junction's opposite-turn dead end, which keeps at least 2 tiles, as R5 asks, and it never vetoes a slide, so the path is the same with mirages and without.
- **X20. A mirage needs no change to the sim.**
  - **What:** a mirage must look like road and act as grass.
  - **Evidence:** a tile with no exits is off the road: `RoadGeometry.is_on_road_exits()` and `distance_to_centreline()` (road_geometry.gd:17–29) find no capsule, and `_follow_road()` takes the car off the road (car_sim.gd:321). `JunctionTrigger` skips tiles whose `path_index` is −1 (junction_trigger.gd:65–66), and the car never rejoins the road on one, so `on_rejoin()` (line 90) never meets one.
  - **Fix:** a mirage tile is a `RoadTile` of a new `Type.MIRAGE`, with no exits (§5.3.1). E16's outcomes follow from today's code (§5.3.3).

### Medium

- **X21. The road on screen (Δ greybox_atlas.gd:2–3).**
  - **What:** the atlas's rule is that the road on screen is exactly the road the off-road test sees. The mirage breaks it on purpose. The warp moves the picture of the road, and of all on it, by up to `WARP_SHIFT_TILES`.
  - **Fix:** the rule gains two exceptions, in the header's words: a mirage, drawn by `Mirages` where the test sees no road, and a warp's band, where the picture moves with all that is on it. `RoadLayer` still draws exactly the test's road (X26).
- **X22. The bands are World's.**
  - **What:** SLIDE §5.12's `CanvasLayer` would also bend nothing drawn on other layers, but it would need its own camera sums. World's children share its transform.
  - **Fix:** `Warps` is World's last child, at `WARP_Z`, above `GLOW_Z` (tuning.gd:260). The HUD and the title are on layers of their own, so they don't bend.
- **X23. The warp's frame cost.**
  - **What:** while a band is in view, the copy reads and writes the whole view once a frame, and the band draws its rect again. PF raised the Web's frame rate to 40–50 fps, with little margin: in Firefox, Rural at night ran at 50.26 fps against a floor of 50 (docs/PERF.md:145).
  - **Evidence:** P10's frames took 28.7–31.2 ms on llvmpipe, with the probe's logging and Movie Maker: no measure of cost.
  - **Fix:** P9 measures it before PR 4 (§6.5). If a floor fails, Q15's default turns the bands off on the Web.
- **X24. The light rule draws only glows above the veil (Δ).**
  - **What:** "At `VEIL_Z` draw only MUL veils, and above it only ADD glows" (light.instructions.md:9). The band draws above both a copy of the picture, veiled and glowing.
  - **Fix:** the rule says that `Warps` redraws the finished picture there, shifted, which neither lightens nor darkens it. This plan's PR adds that (header).
- **X25. The headlights must light a mirage (Δ).**
  - **What:** `Headlights`' material is on `RoadLayer` alone (light.instructions.md:9). An unlit mirage in the cone would be dark where the road beside it is lit: a tell by night.
  - **Evidence:** P11's night frames, with the headlights' code in the mirage's shader and their parameters copied each frame.
  - **Fix:** the headlights' code moves to `world/headlights.gdshaderinc`, which both shaders include, and `Headlights` sets its parameters on each mirage's material too (§5.3.4). This plan's PR adds the mirages' layers to the rule (header).
- **X26. `road_coords()` would draw a mirage as road.**
  - **What:** `GreyboxAtlas.road_coords()` returns `Vector2i(tile.exits - 1, row)` (greybox_atlas.gd:34–44). A mirage tile has no exits, so it would ask for column −1.
  - **Fix:** it returns `NO_TILE` for a mirage tile, as for the tiles beyond a finish (§5.3.4).
- **X27. Every reader meets mirage tiles.** §5.3.5's table lists each reader of the buffer's tiles, and what it does with one.
- **X28. Three more streams (Δ IP §5.3, D8).**
  - **What:** a roll from `_rng_road` would move every later junction's kind and dead ends, as SLIDE X11 says of slides.
  - **Fix:** `_rng_warp`, `_rng_mirage` and `_rng_lure`, each drawing a fixed number of rolls, whatever the outcome (§5.1).
- **X29. One trick a junction.**
  - **What:** a decoy car at a mirage would either drive into it, onto grass, or drive straight on past it, and so give it away.
  - **Fix:** no decoy car drives at a junction that has a mirage (§5.4.1). A warped straight never slides (§5.2.1).
- **X30. Things lean in a band.**
  - **What:** a row's shift varies with its place in the band, so a tall sprite shears. The steepest lean is 32π/128, about 0.785 px a row: a 28-px car shears by up to about 20 px, a 40-px cactus by about 27 px. A band of 6 tiles would lean 0.52 px a row.
  - **Evidence:** P10's frames: cacti lean in the band. No frame caught the car at the band's steepest row.
  - **Fix:** Q14's sizes, and P10's look in each area before PR 4.
- **X36. Props would fade for the decoy car.**
  - **What:** `PropScatter.actor_rect()` gives a rect to any visible `Sprite2D` among `Props`' children whose alpha is above 0 and whose scale isn't hidden (prop_scatter.gd:318–334), so that a prop in front of it turns see-through. The decoy car is such a sprite, so the props would fade for it as for the player's car: a tell, and a cost.
  - **Fix:** `actor_rect()` returns an empty rect for a `LureCarSprite` (§5.4.3, N49).
- **X37. A second run would keep the first run's tricks.**
  - **What:** each run binds the renderer to a new buffer (main.gd:199) and sets its car, which it clears at the run's end (main.gd:231, 306). `Warps` and `Mirages` keep a node for each band and each mirage, and `Headlights` keeps each mirage's material, so a retry would draw the last run's bands and layers.
  - **Fix:** their `bind()` frees the last buffer's bands and layers, and gives each layer's material back with `remove_material()`, before it follows the new buffer, as `WorldRenderer.bind()` does its own (world_renderer.gd:105–125). The decoy car's sprite is made once (§5.2.2, §5.3.4, §5.4.3; N50, N51).
- **X38. A mirage's layer must sit on `RoadLayer`.**
  - **What:** `build()` moves `RoadLayer` by `Iso.layer_offset()` (world_renderer.gd:90), since Godot puts the centre of cell (0, 0) half a tile, 64 px, right of the tile's (iso.gd:26–28). A mirage's layer without that offset sits 64 px off its tiles. And the cone is in canvas coordinates (`MODEL_MATRIX`, headlights.gdshader:25), which `Headlights` gets from World's `get_global_transform()` (world_renderer.gd:143), so a mirage's material needs the same.
  - **Fix:** each layer takes `Iso.layer_offset(layer, 1)`, and `Mirages.update()` takes World's global transform (§5.3.4, N52).

### Low

- **X31. `out` is a reserved word** in Godot's shading language, so the probe's shaders name no variable `out`, `in` or `inout` (§6.3).
- **X32. The sides streak.** P10's frames show short streaks at the screen's left side despite the probe's taper. PR 4 reads mirrored at the sides, `from.x = 1.0 - abs(1.0 - abs(from.x))`, or widens the taper, as P10 decides.
- **X33. "Decoy" is taken.** `Kind.DECOY` (road_generator.gd:39) is the junction that offers no turn, so the code calls the decoy car `LureCar` and its fields `lure_…` (Q13).
- **X34. The decoy car by night.** It is drawn under the veil, with no lights, so by night it is dark. P12 judges it. If it can't be seen, a later plan gives it lights.
- **X35. A late show on short straights.** It shows from `LURE_APPROACH_TILES` before its place at the junction, but only once its junction is the trigger's next, so after a straight of 3 tiles it shows from 1.5 tiles before (§5.4.2).

## 3. Decisions and open questions

Each Q# has a default, which the plan follows unless the owner answers otherwise when merging `sl/plan`. SLIDE_PLAN.md's Q1 and Q9 are answered (header), and its Q2–Q8 keep their defaults.

| Q# | Question | Default | Why |
|---|---|---|---|
| Q10 | Which areas warp, and how often? | `warp_chance` 0.1 in Rural, the Meadows and the Village, and 0.15 in the Desert. None in the City or on the Coast. `warp_back_share` 0.5 | The areas that slide (SLIDE Q5). The City's straights of 2–5 tiles are too short for a band of 6, and the Coast's ends at the pier. About 6.6 warps a run (P8), beside about 15 slides. Half bulge away from the next turn, so a bulge's side says nothing of the turn. |
| Q11 | Where do mirages lie, and how often? | `mirage_chance` 0.5, in the Desert only | A mirage is the desert's own illusion. It fools the most players of the four tricks, so it is kept rare: about 1.9 a run (P8). |
| Q12 | How often does the decoy car drive, and how often does it lie? | `lure_chance` 0.1 in Rural, the Meadows, the Village and the Desert; `lure_lie_share` 0.5 | About 9 a run, 4.6 of them lying (P8). A car that always told the truth would be a guide, and one that always lied would be a guide the other way. |
| Q13 | What is the decoy car called in code? | `LureCar`, with `lure_…` fields | `Kind.DECOY` is taken (X33). |
| Q14 | The band's size | 4 tiles, shifted by up to 0.25 tiles, 1.5 tiles to each side of the centreline and fading over 1.0 more | P10's frames. A longer band leans less, but needs a longer straight (X30). |
| Q15 | What if P9 shows that the bands cost a floor? | No bands on the Web: `Warps` draws none there, and the Fold4's frame rate decides for Android | The warp is the trick that is cheapest to drop: the road and the sim don't know it. |
| Q16 | What do the road's digests read? | `signature()` leaves out `warp_side` and `lure_exit`, and takes the mirage tiles | So both digests hold in PRs 4 and 7, and `ROAD_DIGEST` shows the cells that mirages claim (E21). |
| Q17 | How does the mirage show that it is one? | Its alpha dips in waves, by up to 0.35, from a tile past the junction, and it fades out over its last 2 tiles. It isn't brightened. | P11 brightened it as well, which reads as a glow by night and widens the light rule more (X25). A tell is fair: a mirage that could never be told from road would only punish. |

## 4. Work breakdown

The stack carries on SLIDE_PLAN.md's (Δ SLIDE §4): `sl/plan` (both plans, which the owner merges) ← `sl/1-slides` (PR 1) ← `sl/2-back` (PR 2) ← `sl/3-areas` (PR 3) ← `sl/4-warp` (PR 4) ← `sl/5-mirage` (PR 5) ← `sl/6-mirage-look` (PR 6) ← `sl/7-decoy-car` (PR 7) ← `sl/8-docs` (PR 8). PR 3 turns slides on, and keeps SLIDE §4.4's tests and P1's times, but its docs move to PR 8 (Δ SLIDE §4.4). `sl/prototype` holds both plans' probes and never gets a PR (planning.md §2). Each PR's commits end with the Copilot trailer (AGENTS.md §4).

### 4.1 The prototype (`sl/prototype`)

1. Done at de34366: P8's model and P10's and P11's probes (§6.5).
2. Before PR 4, P9: build PR 4's `Warps` roughly, and measure the bands' cost as §6.5 says. The owner runs the Fold4's part (§7).
3. Before PR 4, the rest of P10: each area that warps, at 2, 4 and 7 tiles/s, to each side, by day and by night, with a frame of the car at the band's steepest row, the sides' streaks, and a band by night over a lit barn or cottage (`areas/props/rural/barn.tres`, `areas/props/village/cottage.tres`), whose glows must bend with the picture (X17, X30, X32).
4. Before PR 7, P12: build PR 7's decoy car roughly, and take frames as §6.5 says.
5. Run the whole suite with every trick at a chance of 1, and list each test that fails, with why. The PRs fix them as §5.6 says.
6. Put the measured numbers and the list into this plan, as SLIDE §4.1 step 5 says.

### 4.2 PR 4: `sl/4-warp`, the warp

Q10's chances turn on here. A warp changes no tile but its first, and only its `warp_side`, which the digests leave out (Q16), so they hold.

| Area | Files | What |
|---|---|---|
| road | `road/road_tile.gd` | `warp_side`, −1 on any tile but a band's first (§5.2.1) |
| road | `road/road_generator.gd` | <ul><li>`_rng_warp`, beside `_rng_slide`, seeded beside it (§5.1).</li><li>The warp's fields.</li><li>`_sample_straight()` (line 422) draws its rolls after the slide's, and the static `warp_place()`.</li><li>`next_tile()`'s straight branch (lines 133–138), and `_plan_warp()`.</li><li>A paragraph in the header (lines 3–29).</li></ul> |
| areas | `areas/area_def.gd`; `areas/rural.tres`, `meadows.tres`, `village.tres`, `desert.tres` | `warp_chance` and `warp_back_share` after SLIDE's fields, and their checks in `validate()` (line 75). Q10's chances. |
| config | `config/tuning.gd` | The `WARP_…` constants (§5.5) |
| world | `world/warps.gd` and `world/warp.gdshader` (new); `world/world.tscn`; `world/world_renderer.gd` | `Warps`, unique as `%Warps`, World's last child, after `Lamps` (world.tscn:46). The renderer binds it to the buffer as it binds itself, which drops the last run's bands (X37), and updates it in `_process()` (lines 136–143, §5.2.2). |
| rules | `world/greybox_atlas.gd:2–3` | The warp's exception (X21). The light rule's is this plan's PR's (X24). |
| tests | `tests/unit/test_road_generator_tricks.gd` (new); `test_warps.gd` (new); `test_area_def.gd`; `tests/helpers/road_fixtures.gd`; `tests/sim/test_drive_to_the_end.gd` | §5.6. The fixtures gain `with_chances()`. |

Steps:
1. Add the AreaDef fields and checks, the Tuning constants and `RoadTile.warp_side`.
2. Add the stream, the rolls, `warp_place()` and `_plan_warp()` (§5.1, §5.2.1).
3. Add `Warps` and its shader, and bind them (§5.2.2).
4. Set Q10's chances, and widen the atlas's rule.
5. Write the tests, with N28–N33 and N50 (§6.2).
6. Run the checks, and §6.4's Web check.

About +20 tests. The digests hold.

### 4.3 PR 5: `sl/5-mirage`, mirages in the road

Every area's `mirage_chance` stays 0, so the game's road doesn't change. Mirages are laid, carried, freed and driven into on fixtures.

| Area | Files | What |
|---|---|---|
| road | `road/road_tile.gd` | `Type.MIRAGE`, appended to the enum (line 7), and `mirage`, a junction's mirage tiles (§5.3.1) |
| road | `road/road_generator.gd` | <ul><li>`_rng_mirage` (§5.1).</li><li>`_plan_mirage()`, called in `_junction()` between lines 214 and 215.</li><li>The header.</li></ul> |
| road | `road/road_buffer.gd` | `tiles()` (lines 69–74), and SLIDE §5.7.3's `_generate_to()` and `_free_below()`, take a junction's mirage after its branches |
| world | `world/greybox_atlas.gd` | `road_coords()` (lines 34–44) gives `NO_TILE` for a mirage tile (X26) |
| areas | `areas/area_def.gd` | `mirage_chance`, and its check (§5.5) |
| config | `config/tuning.gd` | `MIRAGE_MIN_TILES` and `MIRAGE_MIN_STRAIGHT` (§5.5) |
| tests | `test_road_generator_tricks.gd`; `test_car_sim_mirage.gd` (new); `test_road_buffer.gd`; `test_greybox_atlas.gd`; `test_world_renderer.gd`; `test_area_def.gd`; `test_drive_to_the_end.gd`; `road_fixtures.gd` | §5.6, and in old tests:<ul><li>`signature()` (road_fixtures.gd:97–104) appends each junction's mirage tiles after its branches (Q16).</li><li>The occupancy's counts add `mirage.size()`: `test_road_generator_occupancy.gd:32`, `test_road_generator_tutorial.gd:134–138` and `test_road_generator_finish.gd:200–204`.</li></ul> |

Steps:
1. Add the tile type, the AreaDef field, its check and the Tuning constants.
2. Add the stream and `_plan_mirage()` (§5.3.1).
3. Carry and free the mirage in the buffer, and skip it in `road_coords()`.
4. Write the tests, with N34–N41 and N48 (§6.2).
5. Run the checks.

About +27 tests. The digests hold: no area lays a mirage yet.

### 4.4 PR 6: `sl/6-mirage-look`, the mirage on screen, in the Desert

| Area | Files | What |
|---|---|---|
| world | `world/headlights.gdshaderinc` (new); `world/headlights.gdshader`; `world/headlights.gd` | The cone's code moves to the include. `Headlights` gains `add_material()` and `remove_material()`, and `_show()` (lines 98–101) sets every material (§5.3.4). |
| world | `world/mirages.gd` and `world/mirage.gdshader` (new); `world/world.tscn`; `world/world_renderer.gd` | `Mirages`, unique as `%Mirages`, right after `RoadLayer` (world.tscn:28), bound and updated as `Warps` is. Each layer sits on `RoadLayer`'s grid (X38). |
| areas | `areas/desert.tres` | Q11's `mirage_chance` |
| config | `config/tuning.gd` | The `MIRAGE_…` constants of the look (§5.5) |
| rules | `world/greybox_atlas.gd:2–3` | The mirage's exception (X21). The light rule's is this plan's PR's (X25). |
| tests | `test_road_generator_determinism.gd:12` | The new `ROAD_DIGEST`. The commit says why (docs/ROADGEN.md §6.1). |
| tests | `test_mirages.gd` (new); `test_headlights.gd` | §5.6 |

Steps:
1. Move the cone's code to the include, and add `Headlights`' materials.
2. Add `Mirages` and its shader, and bind them (§5.3.4).
3. Set Q11's chance and the new digest, and widen the atlas's rule.
4. Write the tests, with N42, N43 and N51–N53 (§6.2).
5. Run the checks, and E17's Web check.

About +11 tests. `PATH_DIGEST` holds (§5.3.2).

### 4.5 PR 7: `sl/7-decoy-car`, the decoy car

Q12's chances turn on here. The digests leave out `lure_exit` (Q16), so they hold.

| Area | Files | What |
|---|---|---|
| road | `road/road_tile.gd` | `lure_exit`, −1 on any tile but a junction that the decoy car drives at |
| road | `road/road_generator.gd` | `_rng_lure` (§5.1), and `_plan_lure()`, called after `_plan_mirage()` |
| areas | `areas/area_def.gd`; `rural.tres`, `meadows.tres`, `village.tres`, `desert.tres` | `lure_chance` and `lure_lie_share`, and their checks. Q12's chances. |
| config | `config/tuning.gd` | The `LURE_…` constants (§5.5) |
| world | `world/lure_car.gd` and `world/lure_car_sprite.gd` (new); `world/world_renderer.gd` | The renderer makes one sprite with itself, and adds it to `%Props` in `build()`. `set_car()` (lines 129–133) gives it the car's `body_texture()` (car_controller.gd:90), or none when the car is cleared, which hides it, and `_process()` updates it (§5.4) |
| world | `world/prop_scatter.gd` | `actor_rect()` (lines 322–334) gives the decoy car no rect (X36) |
| tests | `test_road_generator_tricks.gd`; `test_lure_car.gd` (new); `test_area_def.gd`; `test_prop_scatter.gd`; `test_world_renderer.gd`; `test_drive_to_the_end.gd` | §5.6 |

Steps:
1. Add the tile's field, the AreaDef fields and checks, and the Tuning constants.
2. Add the stream and `_plan_lure()` (§5.4.1).
3. Add `LureCar` and its sprite, and leave the sprite out of `actor_rect()` (§5.4.2, §5.4.3).
4. Set Q12's chances.
5. Write the tests, with N44–N47, N49 and N54 (§6.2).
6. Run the checks.

About +20 tests. The digests hold.

### 4.6 PR 8: `sl/8-docs`, the docs

| Area | Files | What |
|---|---|---|
| docs | `plan.md` §3.2; `docs/SLIDE.md` and `docs/TRICKS.md` (new, replacing both plans); `docs/ROADGEN.md`; `IMPLEMENTATION_PLAN.md`; `docs/README.md`; `docs/DAYNIGHT.md`; `AGENTS.md`; `.github/instructions/light.instructions.md`; the code's citations | §5.7 (SLIDE E9, E22) |

No new tests. P9's numbers go into docs/TRICKS.md. The gathered Fold4 list (SLIDE §6.4 and §6.4 here) goes into the body, with a debug build, mentioning @pompomon (planning.md §5).

### 4.7 Landing (Δ SLIDE §4.5)

1. The owner merges `sl/plan`, which approves both plans, with Q1–Q17 answered or left at their defaults, and widens the light rule (header).
2. Agents land PRs 1–7, each once its base is `main`, with `tools/agent/land_pr.sh <n>` (AGENTS.md §5 step 4).
3. The owner lands PR 8, labelled `needs-owner`. It is the plan's last PR, after the device checks, and it changes `AGENTS.md`, `.github/` and `docs/README.md`.

### 4.8 Review fixes

| PR | Comment | Fix | Tests | Negative case |
|---|---|---|---|---|
| | None yet. | | | |

## 5. Design

Each edge case is said once, here, and cited elsewhere (AGENTS.md §2). The sketches show what changes, with `...` for code that doesn't.

### 5.1 The streams (X28)

Three streams join SLIDE's `_rng_slide`, each seeded from the run's seed and its own name beside it (road_generator.gd:98), as IP §5.3 seeds the others:

```gdscript
var _rng_warp := RandomNumberGenerator.new()  # PR 4
var _rng_mirage := RandomNumberGenerator.new()  # PR 5
var _rng_lure := RandomNumberGenerator.new()  # PR 7
...
	_rng_warp.seed = hash("%d:warp" % run_seed)
	_rng_mirage.seed = hash("%d:mirage" % run_seed)
	_rng_lure.seed = hash("%d:lure" % run_seed)
```

Each roll is `slide_roll(rng.randi())` (SLIDE §5.2), and each stream draws a fixed number of rolls at a fixed place, whatever comes of them. So no chance changes any stream's draws, though the tricks' outcomes meet where §5.2.1, §5.3.1, §5.3.2 and §5.4.1 say: a slide keeps its straight from warping, a mirage keeps the decoy car from its junction and may cut a later junction's dead end, and none moves the path:

| Stream | Rolls | Drawn | For |
|---|---|---|---|
| `_rng_warp` | 3 | in `_sample_straight()`, after the slide's | whether the straight warps, to which side, and where |
| `_rng_mirage` | 2 | in `_junction()`, at each junction past the tutorial | whether it lays a mirage, and how long |
| `_rng_lure` | 3 | in `_junction()`, after the mirage's | whether the decoy car drives, whether it lies, and which wrong exit |

The tutorial's straights and junctions draw none (SLIDE X13), so its road is as today.

### 5.2 The warp

#### 5.2.1 Where a straight warps (PR 4)

A straight warps only if all of these hold:
1. `_sample_straight()` drew it, as for a slide (SLIDE §5.2 item 1): so not the start straight, the tutorial's or a set piece.
2. It doesn't slide, so that a bulge and a slide's step never meet (X29).
3. It isn't a pit stop's.
4. It has at least `WARP_BAND_TILES` + 2·`WARP_MARGIN_TILES` tiles, 6.
5. Its roll is under its area's `warp_chance`.

The finishing straight warps as any other: at Q10's chances it is the Coast's or the City's, which don't.

```gdscript
const NO_WARP := -1

## The warp's rolls for the straight just sampled, emptied once read (TRICKS_PLAN.md §5.2.1).
var _warp_rolls := PackedFloat64Array()
## Straight tiles left before the band's first, or NO_WARP.
var _warp_at := NO_WARP
## The side that the band bulges to.
var _warp_side := -1


func _sample_straight() -> int:
	...  # the slide's rolls (SLIDE §5.2)
	_warp_rolls = PackedFloat64Array()
	for _i: int in 3:
		_warp_rolls.append(slide_roll(_rng_warp.randi()))
	return _rng_road.randi_range(...)
```

`next_tile()`'s straight branch, as SLIDE §5.2 leaves it, with the warp's lines:

```gdscript
		if not _slide_rolls.is_empty():
			_plan_slide()
		if not _warp_rolls.is_empty():
			_plan_warp()  # PR 4
		...  # the corner or straight tile (SLIDE §5.2)
		if _warp_at == 0:
			tile.warp_side = _warp_side  # PR 4
		if _slide_at != NO_SLIDE:
			_slide_at -= 1
		if _warp_at != NO_WARP:
			_warp_at -= 1  # PR 4: from 0 to NO_WARP after the band's first tile
		tile.pit_stop = _pit_stop
		...
```

```gdscript
## Whether the straight about to start warps, to which side and where, from its rolls
## (TRICKS_PLAN.md §5.2.1). After `_plan_slide()`, which sets `_slide_at` if it slides.
func _plan_warp() -> void:
	var rolls := _warp_rolls
	_warp_rolls = PackedFloat64Array()
	if _slide_at != NO_SLIDE or _pit_stop:
		return
	if _straight_left < Tuning.WARP_BAND_TILES + 2 * Tuning.WARP_MARGIN_TILES:
		return
	if rolls[0] >= current_area.warp_chance:
		return
	_warp_side = Heading.turn_for(turn_count + _parity, _heading)
	if rolls[1] < current_area.warp_back_share:
		_warp_side = Heading.opposite(_warp_side)
	_warp_at = warp_place(rolls[2], _straight_left)


## The band's first tile in a straight of `length` tiles, from 0, for `roll` in [0, 1): at least
## WARP_MARGIN_TILES straight tiles lie before the band and after it (E11).
static func warp_place(roll: float, length: int) -> int:
	var room := length - Tuning.WARP_BAND_TILES - 2 * Tuning.WARP_MARGIN_TILES + 1
	return Tuning.WARP_MARGIN_TILES + floori(roll * room)
```

So the band's first tile is the straight's tile 1 to s−5, and its last is at most tile s−2, or path index j−2 for the junction or finish at j.

`RoadTile.warp_side` is −1 on every tile but a band's first. The band's other tiles follow from it: the next `WARP_BAND_TILES` − 1 cells along its heading, all straight (item 2).

#### 5.2.2 The bands on screen (PR 4)

`Warps` (world/warps.gd) is a `Node2D`, World's last child at `WARP_Z`, above all that World draws (X22). It holds one `BackBufferCopy` in `COPY_MODE_VIEWPORT` (X18), and after it a `ColorRect` per band, each with its own `ShaderMaterial` on world/warp.gdshader:

```gdscript
class_name Warps
extends Node2D
## Redraws each warp band's rows shifted to one side, over all that World draws, so the road bends
## on screen with all that is on it (TRICKS_PLAN.md §5.2.2). The band reads the screen through a
## copy of the whole view, which costs a frame's copy while shown, so it shows only while a band is
## in view (X23).

const SHADER := preload("res://world/warp.gdshader")

var _copy := BackBufferCopy.new()
## Each band's rect, by its first tile's path index.
var _bands: Dictionary[int, ColorRect] = {}
var _buffer: RoadBuffer


func _init() -> void:
	z_index = Tuning.WARP_Z
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_copy.visible = false
	add_child(_copy)


## Makes the bands of `buffer`'s straights, those it has and those to come, and frees each with its
## first tile. The last buffer's bands go, as World's tiles do (X37).
func bind(buffer: RoadBuffer) -> void:
	if _buffer != null:
		_buffer.tiles_generated.disconnect(_on_tiles_generated)
		_buffer.tiles_freed.disconnect(_on_tiles_freed)
	for band: ColorRect in _bands.values():
		band.free()
	_bands.clear()
	_copy.visible = false
	_buffer = buffer
	buffer.tiles_generated.connect(_on_tiles_generated)
	buffer.tiles_freed.connect(_on_tiles_freed)
	_on_tiles_generated(buffer.tiles())


## Each frame, from World's `_process()`: each band in view takes its size on the screen, and the
## copy shows only while one is in view. `to_screen` takes World's pixels to the screen's.
func update(to_screen: Transform2D, view: Rect2) -> void:
	var any := false
	for band: ColorRect in _bands.values():
		var on_screen := to_screen * band.get_rect()
		band.visible = view.intersects(on_screen)
		if band.visible:
			any = true
			var band_shader := band.material as ShaderMaterial
			band_shader.set_shader_parameter(&"rect_screen", on_screen.size / view.size)
	_copy.visible = any
```

`_on_tiles_generated()` makes a band for each tile whose `warp_side` isn't −1, from that tile alone:
- **Its rect** runs between the centreline's points half a tile before the band's first tile's centre and half a tile past its last's, `Iso.cell_centre()` of each moved by half a tile, and is widened on each side by (`WARP_WINDOW_TILES` + `WARP_FADE_TILES`)·`Iso.TILE_W`, 320 px.
- **Its parameters** are set once: where the centreline enters and leaves the rect, in its UV; the shift, `WARP_SHIFT_TILES`·`Iso.TILE_W` over the rect's width, signed by the side's screen x, so right for N and E and left for W and S; and the window and fade, in the same units.
- **Its `mouse_filter`** is `MOUSE_FILTER_IGNORE`.

`_on_tiles_freed()` frees the band with its first tile, which the buffer frees out of view (SLIDE §5.7.3).

The shader is P10's, without the probe's tint:

```glsl
shader_type canvas_item;
// A warp band: each row near the road's centreline reads the screen shifted to one side, by a bump
// that rises and falls along the band (TRICKS_PLAN.md §5.2.2).

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform vec2 entry_uv;  // the centreline at the rect's bottom, in its UV
uniform vec2 exit_uv;  // and at its top
uniform float shift;  // the most that a row moves, in the rect's UV, signed by the side
uniform float window;  // how far from the centreline a row moves fully, in the rect's UV
uniform float fade;  // and over how much more the move fades out
uniform vec2 rect_screen;  // the rect's size over the screen's

void fragment() {
	float bump = pow(sin(PI * UV.y), 2.0);
	float along = (UV.y - exit_uv.y) / (entry_uv.y - exit_uv.y);
	float centre = mix(exit_uv.x, entry_uv.x, along);
	float near = 1.0 - smoothstep(window, window + fade, abs(UV.x - centre));
	vec2 from = SCREEN_UV - vec2(shift * bump * near * rect_screen.x, 0.0);
	from.x = 1.0 - abs(1.0 - abs(from.x));  // mirrored at the screen's sides (X32)
	COLOR = texture(screen, from);
}
```

So the road bends toward the side, back across, and toward the side again, and ends where it started. Every pixel of a row moves alike within the window, so the car keeps its place on the road, and nothing eases as the car nears (X17).

World's `_process()` (world_renderer.gd:136–143) updates it after the headlights:

```gdscript
	_headlights.update(cycle, sim, get_global_transform(), delta)
	_warps.update(get_global_transform_with_canvas(), get_viewport_rect())  # PR 4
```

If Q15's default applies, `Warps` makes no band, and so shows no copy, while its `on_web` is set: `OS.has_feature("web")`, unless a test sets it (`test_no_bands_on_the_web`).

### 5.3 The mirage

#### 5.3.1 Where a mirage lies (PR 5)

A decoy J, heading H, offers straight on, its correct exit, and the opposite of its turn T, a dead end (road_generator.gd:199–208). It has no exit on T, and T leads up the screen (SLIDE X1). A mirage is a strip of 6–9 tiles along T from J, claimed in the occupancy, which draws as road and drives as grass:

```gdscript
## Lays a mirage along the turn that the decoy `junction` doesn't offer, with the area's
## `mirage_chance` (TRICKS_PLAN.md §5.3.1). Draws two rolls at every junction, whatever its kind.
func _plan_mirage(junction: RoadTile, kind: Kind, turn: int) -> void:
	var rolls: Array[float] = [slide_roll(_rng_mirage.randi()), slide_roll(_rng_mirage.randi())]
	if kind != Kind.DECOY or rolls[0] >= current_area.mirage_chance:
		return
	if current_area.min_straight < Tuning.MIRAGE_MIN_STRAIGHT:
		return  # §5.3.2's proof needs the straights on both sides of the decoy this long
	var span := Tuning.DEAD_END_MAX_TILES - Tuning.DEAD_END_MIN_TILES + 1
	var wanted := Tuning.DEAD_END_MIN_TILES + floori(rolls[1] * span)
	var fits := _free_run(junction.cell, turn, wanted)
	if fits < Tuning.MIRAGE_MIN_TILES:
		return
	for k: int in range(1, fits + 1):
		var cell := junction.cell + Heading.VEC[turn] * k
		var tile := RoadTile.new(cell, RoadTile.Type.MIRAGE, turn, 0)
		tile.area_id = junction.area_id
		tile.junction_index = junction.path_index
		occupancy.claim(tile)
		junction.mirage.append(tile)
```

`_junction()` calls it after a junction's dead ends are placed and its type is set, between lines 214 and 215, with its `kind` and `turn`. The junction's exits don't change: the mirage isn't one. `RoadTile.mirage` is an `Array[RoadTile]`, empty but at a junction with a mirage. A mirage tile has no exits, `path_index` −1 and `branch_exit` −1.

`MIRAGE_MIN_TILES` is 2, as the shortest dead end that R5 allows, but §5.3.2 shows that every mirage gets its full length, so it is only a fallback. `MIRAGE_MIN_STRAIGHT`, 3, keeps mirages out of areas whose straights may be shorter, where §5.3.2's proof fails. It is the generator's check, not `validate()`'s, so that a test may set every chance to 1 in every area (`test_no_mirage_where_straights_may_be_short`): the City's `min_straight` is 2, though it has no decoys.

#### 5.3.2 Why the road stays valid (X19)

Measure cells from J by h, along H, and t, along T: H and T are N and W, in either order, and a decoy keeps both. The mirage would lie at h = 0, from t = 1 to L, L from 6 to 9. Three facts:
- **F1.** The path moves only along +H and +T, but for a backward slide, whose step goes one cell back along the other axis. Only straights of at least 6 tiles slide, and the step lies at least 3 tiles from either end (SLIDE §5.2, §5.7.2 (b) and (d)).
- **F2.** The straight into J and the straight out of it are J's area's, as areas change only at turns (road_generator.gd:132, 215–232, 416–419), or the start straight of 4 tiles (tuning.gd:42). So by the check above they are at least 3 tiles long.
- **F3.** Every straight is at least 2 tiles long (area_def.gd:79).

Let Φ = h + t/6. Along a straight, Φ never falls from the junction where it starts to the one where it ends (F1), and none of its cells lies more than 0.5 below the first's Φ or more than 0.5 above the last's. The junction P before J, or the start, lies at h ≤ −4 (F2), so it and every earlier junction have Φ ≤ −4, and every earlier path cell Φ ≤ −3.5, but on the straight into J, whose cells have h ≤ −1. The junction K after J lies at h ≥ 4, so it and every later junction have Φ ≥ 4, and every later path cell Φ ≥ 3.5, but on the straight from J to K, whose cells have h ≥ 1. On the strip, Φ is from 1/6 to 1.5. Then:
1. **Nothing earlier lies on it**, so `_free_run()` gives the full L. A dead end or mirage runs at most 9 tiles from its junction X, so from Φ(X) ≤ −4 it reaches Φ ≥ 1/6 only along +H: as X's dead end straight on, when X heads H and turns, or as X's mirage, when X is a decoy heading T. Then X lies at t from 1 to 9, and at h from −9 to −5. Past X the path heads T to a junction at t ≥ 4 (F3). Only a backward step on a straight heading H lowers t, by 1, and it raises h by 6 or more, while a backward step on a straight heading T, the only kind that lowers h, raises t by 6 or more. So reaching J at t = 0 would raise h by 24 or more, against the 9 at most between X and J. The tutorial's loops lie no farther N or W than its last junction (road_generator.gd:255–261), so at Φ ≤ −4.
2. **The path never meets it:** later path cells at h ≤ 0 lie at t ≥ 21.
3. **No slide is vetoed for it** (SLIDE §5.7.1). A veto reads the slide's cells, which item 2's bounds keep off the strip, and, for a backward slide, the two cells beyond its junction on the step's side. On a straight heading T those are the junction − H and − 2H, at h ≤ 0 only from a junction at h ≤ 2, so at t ≥ 12. On one heading H they share the junction's h, and a junction at h ≤ 0 lies at t ≥ 24. So the path is the same with mirages and without, and `PATH_DIGEST` holds in PR 6.
4. **It cuts only the −H dead ends of later junctions heading T**, from t ≤ L. A ray of at most 9 tiles along +H or +T raises Φ, and one along −T lowers it by at most 1.5, so from a later junction, at Φ ≥ 4, only a −H ray reaches the strip's Φ ≤ 1.5, and it keeps its junction's t. Such a junction X at t ≤ L lies at h ≥ 3, as Φ ≥ 4, so its dead end keeps at least 2 tiles, as R5 asks, and no junction's exits change. The cells that X's dead end loses lie at t = t_X ≤ 9 and h ≤ 0, and no later read meets them. Later path cells and vetoes at h ≤ 0 lie at t ≥ 12 (items 2 and 3), and other rays keep Φ ≥ 2.5. A −H ray at t_X comes from a later junction Y heading T at t_X. Let Ψ = t + h/6: it never falls from junction to junction, as Φ doesn't, and the straight into Y, heading T, raises it by at least 3 (F3). So h_Y ≥ h_X + 18, and Y's ray ends at h ≥ 12.
5. **Freeing it changes nothing.** `_free_below()` frees it with J (§5.3.5), when the car first reaches J's row + `BUFFER_BEHIND` + 1, and the last row generated is then at least `BUFFER_REFILL_AT` rows higher, so at least 58 rows above J's (SLIDE §5.7.3, tuning.gd:30–40). A junction lies above every earlier path tile (SLIDE §5.7.2 (e)), so item 4's junctions, within 18 rows above J's, are laid before then, and those laid after lie more than 58 rows above J's, too high for their dead ends to reach the strip. It rises at most 9 rows, as a dead end straight on does, which `BUFFER_BEHIND` frees out of view.

`test_consecutive_decoys_keep_the_strip_clear` (§5.6) has the generator lay the tightest case of items 2–4, on a schedule of two areas. The first has straights of 3 tiles, decoys at 0.5 and mirages at 1, and T-junctions otherwise. The second, from turn 1, has straights of 6 tiles, decoys at 1, and slides at 1, all backward. The test takes the first seed whose first junction, J, is a decoy and whose second, K, turns. Then, in (h, t), K lies at (4, 0), and four straights heading T, each stepping back along H, reach decoys at (3, 6), (2, 12), (1, 18) and (0, 24), whose dead ends run along −H. The one at (3, 6) keeps (2, 6) and (1, 6), the veto for the straight to (2, 12) reads (1, 12) and (0, 12), past the strip, and the path comes back to h = 0 at (0, 21).

Straights of 2 tiles would put K at h ≥ 3, and break item 3. P8 has no check on `min_straight`, and on SLIDE's wide fixture, of 2–12 tiles, mirages vetoed 238 slides, so the path changed there, though every road stayed valid (§6.5).

#### 5.3.3 What the car meets (E16, X20)

Nothing in `car/` changes. A mirage tile has no exits, so it is off the road: `_follow_road()` takes the car off the road on it (car_sim.gd:321), as on grass. Then:
- **Off the road**, damage and the distance off the road add up as on grass (car_sim.gd:373–391). If the car's health reaches 0, the run ends as a crash, even if that update also reached `offroad_limit_tiles` (line 386). Otherwise, at `offroad_limit_tiles`, it ends as a missed turn if the car left the road near the next junction, as `on_offroad_limit()` fails that junction (lines 388–389, junction_trigger.gd:107–111), and otherwise as a crash off the road (lines 390–391). A car that comes back onto the road first ends neither way (`test_a_rejoin_counts_only_if_the_car_reaches_the_road_within_the_limit`, test_car_sim_offroad.gd:151).
- **Turning in at J**, the car leaves the road on a step that ends within a grid step of J's cell, so it is near J: `_leave_road()` judges by the cell where the step ends, not where it crossed the edge (car_sim.gd:343–354). A step heading N into J at (0, 0), from (0.181, 2.01) to (0.175, 1.98), crosses the edge, `ROAD_HALF_WIDTH` 0.32 from the centreline, at y ≈ 2.005, two grid steps from J, and still is near (`test_a_step_that_ends_beside_the_junction_is_near`). Cutting in from the tile before J is near too. A step that ends farther from J isn't, wherever it crossed the edge.
- **Coming back onto the road** goes through `on_rejoin()` (junction_trigger.gd:90–102): onto J, it decides nothing; onto the path past J, it decides straight on, J's correct exit; onto J's dead end, that wrong exit.
- **Driving back into a passed decoy's mirage** is far from the next junction.
- **No skid marks** are left on it, as `is_on_road()` is false there (skid_marks.gd:70).

#### 5.3.4 The mirage on screen (PR 6)

`GreyboxAtlas.road_coords()` gives `NO_TILE` for a mirage tile (PR 5), so `RoadLayer` draws nothing there (X26). `Mirages` (world/mirages.gd), a `Node2D` right after `RoadLayer`, draws each mirage over the road and under the skids, the shadows and the props:
- On `tiles_generated`, for each junction with a mirage, a `TileMapLayer` with `RoadLayer`'s tile set, in the junction's area's source and row: J's cell drawn with T among its exits, `(J.exits | Heading.bit(T)) - 1`, so that it reads as a crossroads, and each mirage cell as a straight along T, `(Heading.bit(T) | Heading.bit(Heading.opposite(T))) - 1`. The layer sits at `Iso.layer_offset(layer, 1)`, as `RoadLayer` does (world_renderer.gd:90), so its cells lie on the road's (X38).
- Each layer has its own `ShaderMaterial` on world/mirage.gdshader, which World's `Headlights`, given to `Mirages` in `build()`, lights through `add_material()` (X25). On `tiles_freed`, the layer goes with J, and `remove_material()` drops its material.
- `bind(buffer)` follows the buffer as `Warps.bind()` does (§5.2.2): it first frees the last buffer's layers and drops their materials with `remove_material()` (X37).
- `update(to_canvas)`, from World's `_process()` beside the headlights' update and with the same `get_global_transform()` (world_renderer.gd:143), sets each layer's `junction`, its centre in the canvas's pixels, the space of the shader's `MODEL_MATRIX` (X38), and `mirage_along`, the row that turns a canvas offset into tiles along T. It builds that row from `to_canvas` as `Headlights.aim()` builds `along` (headlights.gd:57–62). The cone's own uniforms include an `along`, hence the prefix.

The headlights' cone moves from headlights.gdshader to world/headlights.gdshaderinc: its uniforms, the `canvas` varying, and a function that gives how much the cone lights a point. headlights.gdshader includes it and keeps its `vertex()` and its `COLOR.rgb *= 1.0 + gain * lit`, so the road is lit as today. The mirage's shader:

```glsl
shader_type canvas_item;
// A mirage: road, lit in the headlights' cone as the road is, whose alpha dips in waves rolling
// along it from a tile past its junction, and which fades out at its end (TRICKS_PLAN.md §5.3.4).
#include "res://world/headlights.gdshaderinc"

uniform vec2 junction;  // the junction's centre, in the canvas's pixels
uniform vec2 mirage_along;  // the row that turns a canvas offset into tiles along the mirage
uniform float mirage_length;  // its tiles, and a half
uniform float shimmer;  // the deepest dip (Q17)
uniform float fade_tiles;
uniform float wave_per_px;
uniform float wave_per_second;

void vertex() {
	...  // `canvas`, as headlights.gdshader sets it
}

void fragment() {
	COLOR.rgb *= 1.0 + gain * headlight_lit(canvas);
	float beyond = dot(canvas - junction, mirage_along);
	float past = smoothstep(0.5, 1.5, beyond);
	float wave = 0.5 + 0.5 * sin(canvas.y * wave_per_px + TIME * wave_per_second);
	COLOR.a *= (1.0 - shimmer * past * wave) * clamp((mirage_length - beyond) / fade_tiles, 0.0, 1.0);
}
```

`Headlights` keeps the other materials in step:

```gdscript
const PARAMETERS: Array[StringName] = [
	&"origin", &"along", &"across", &"reach", &"half_width", &"spread", &"dim_from", &"edge", &"gain"
]

## Other materials that the cone lights as it lights `material` (TRICKS_PLAN.md §5.3.4).
var _others: Array[ShaderMaterial] = []


## Lights `other` as the road: it takes every parameter shown now, and each change from now on.
func add_material(other: ShaderMaterial) -> void:
	for parameter_name: StringName in PARAMETERS:
		other.set_shader_parameter(parameter_name, shown(parameter_name))
	_others.append(other)


func remove_material(other: ShaderMaterial) -> void:
	_others.erase(other)


func _show(parameter_name: StringName, value: Variant) -> void:
	if shown(parameter_name) == value:
		return
	material.set_shader_parameter(parameter_name, value)
	for other: ShaderMaterial in _others:
		other.set_shader_parameter(parameter_name, value)
```

#### 5.3.5 The readers of mirage tiles (X27)

Mirage tiles reach every reader of the buffer's tiles through `tiles()`, `tiles_generated` and `tiles_freed`, and of the occupancy:

| Reader | What it does with a mirage tile | Change |
|---|---|---|
| road_buffer.gd: `tiles()`, and SLIDE §5.7.3's `_generate_to()` and `_free_below()` | Would miss it | Take, emit and release `mirage` as `branches` (PR 5) |
| world_renderer.gd:165–174, `_on_tiles_generated()` | Would draw column −1 | `NO_TILE` from `road_coords()` (X26) |
| world_renderer.gd:177–182, `_on_tiles_freed()` | Erases a cell with nothing in it | None |
| world_renderer.gd:254, the ground's bounds | Widens the ground over it | None: it should be ground |
| prop_layout.gd:58, 137, 219–220, 237 | Counts it as road: no prop on it or touching it, and streets face it | None: a prop on a mirage would give it away |
| prop_layout.gd:102–106, `span()` | Never: the tile below is a path tile | None |
| skid_marks.gd:70, 90 | Off the road, so no marks; frees none | None |
| hitchhiker.gd:96–108 | Skips it, as `path_index` < 0 | None |
| kelpie.gd:80 | `has_exit()` is false | None |
| headless_horseman.gd:169 | Off the road | None |
| audio_director.gd:118 | Reads only `set_piece` | None |
| junction_trigger.gd:65, 71 | Skips it, as `path_index` < 0 | None |
| car_sim.gd:191, 288, 308, 399 | 191 only in the tutorial, which lays none; the others read path tiles | None |
| ui/main.gd:197–198 | Passes the signals on to `EventBus`, which nothing else reads | None |

### 5.4 The decoy car

#### 5.4.1 Where it goes (PR 7)

`_junction()` calls `_plan_lure()` right after `_plan_mirage()`, with the wrong exits that it tried to lay:

```gdscript
## Where the decoy car goes at `junction`, if it drives there, with the area's `lure_chance`: the
## correct exit, or at `lure_lie_share` one of the wrong exits laid (TRICKS_PLAN.md §5.4.1). It
## never drives at a mirage (X29). Draws three rolls at every junction, whatever comes of them.
func _plan_lure(junction: RoadTile, wrong: Array[int]) -> void:
	var rolls: Array[float] = []
	for _i: int in 3:
		rolls.append(slide_roll(_rng_lure.randi()))
	if not junction.mirage.is_empty() or rolls[0] >= current_area.lure_chance:
		return
	junction.lure_exit = junction.expected_exit
	var laid: Array[int] = []
	for exit: int in wrong:
		if junction.has_exit(exit):
			laid.append(exit)
	if not laid.is_empty() and rolls[1] < current_area.lure_lie_share:
		junction.lure_exit = laid[floori(rolls[2] * laid.size())]
```

A dead end that `_place_dead_end()` dropped is no exit (road_generator.gd:373–376), so the decoy car never drives into grass. At a decoy, it goes straight on, or lies into the dead end.

#### 5.4.2 Its route (PR 7)

`LureCar` (world/lure_car.gd) is a `RefCounted` that World updates each frame from the player's `CarSim`. It drives at the player's pace, `LURE_LEAD_TILES` ahead along the road, so it reaches its exit while the player is still 2 tiles from the junction, and is gone by the time the player gets there:

```gdscript
class_name LureCar
extends RefCounted
## The decoy car: where it drives, which way it faces, its wheels and its fade, from the player's
## car and the trigger's next junction (TRICKS_PLAN.md §5.4.2).

## Whether it shows; and if so where, in tiles, which way it faces, its wheels' phase and its fade.
var shown := false
var pos := Vector2.ZERO
var forward := Vector2.ZERO
var phase := 0
var fade := 0.0

var _junction: RoadTile = null
## Where it first showed for `_junction`, in tiles from the junction's centre along its route.
var _from := 0.0
## Where its wheels last rolled, and how far they have rolled toward their next phase.
var _at := 0.0
var _rolled := 0.0


func update(sim: CarSim) -> void:
	var next: RoadTile = null
	if sim != null and not sim.is_over():
		next = sim.trigger.next_junction
	shown = next != null and next.lure_exit >= 0
	if not shown:
		_junction = null
		return
	var at := sim.progress + Tuning.LURE_LEAD_TILES - next.path_index
	if next != _junction:
		_junction = next
		_from = maxf(at, -Tuning.LURE_APPROACH_TILES)
		_at = _from
		_rolled = 0.0
		phase = 0
	shown = at >= _from and at <= Tuning.LURE_LEAVE_TILES
	if not shown:
		return
	var into := Vector2(Heading.VEC[next.heading])
	var away := Vector2(Heading.VEC[next.lure_exit])
	if at <= 0.0:
		pos = sim.buffer.centreline_point(next.path_index + at)
	else:
		pos = Vector2(next.cell) + Vector2(0.5, 0.5) + away * at
	var turned := clampf(at / Tuning.LURE_TURN_TILES + 0.5, 0.0, 1.0)
	forward = into.lerp(away, turned).normalized()
	_roll(at)
	fade = (
		clampf((at - _from) / Tuning.LURE_FADE_TILES, 0.0, 1.0)
		* clampf((Tuning.LURE_LEAVE_TILES - at) / Tuning.LURE_FADE_TILES, 0.0, 1.0)
	)


## Rolls the wheels as `CarController._process()` does the player's: as far as the decoy car drove
## since the last frame, but a phase at most (docs/VISUALS.md §5.1, A13).
func _roll(at: float) -> void:
	var drive := minf(at - _at, Tuning.WHEEL_ROLL_TILES)
	_at = at
	if drive <= 0.0:
		return
	_rolled += drive
	if _rolled >= Tuning.WHEEL_ROLL_TILES:
		_rolled -= Tuning.WHEEL_ROLL_TILES
		phase = posmod(phase + 1, CarController.PHASES)
```

`at` is the decoy car's place along its route, in tiles from the junction's centre: −2.5 to 0 on the road in, and 0 to 2 along its exit. Its edge cases:
- **A short straight (X35).** It shows only once its junction is the trigger's next, so on the straight after a junction the trigger has resolved. A straight into a junction is its area's, as in §5.3.2's F2, so in Q12's areas it is at least Rural's 3 tiles (areas/rural.tres:29). After 3 tiles, that is at about `at` = −1.5, and it fades in from there.
- **No slide in its route.** Its route starts at most 2.5 tiles before the junction's centre, and a slide's step lies at least 3 tiles before (F1), so its road in is straight.
- **A warp** bends it with the road, as it bends the player's car (X17).
- **A tunnel** draws over it, as over the player's car, and fades as the player nears (setpieces/tunnel.gd:6–7).
- **A wrong exit** is a dead end of 2–9 tiles, so its 2 tiles along the exit are on road.
- **The end of a run** hides it at once.

#### 5.4.3 Its look (PR 7)

`LureCarSprite` (world/lure_car_sprite.gd) is a `Sprite2D`. World makes one with itself, `var _lure_sprite := LureCarSprite.new()`, and adds it to `%Props` in `build()`, where the player's car is, so that it sorts with the props. `set_car()` (world_renderer.gd:129–133) gives it the car's sheet, `body_texture()` (car_controller.gd:90), or none when the car is cleared, so each run reuses it (X37). Props fade for the player's car and for what a legend stands among them (prop_scatter.gd:318–334), but not for the decoy car, which `actor_rect()` passes over (X36), so a prop may hide it. It updates in World's `_process()` (line 136) after the bands, with the `sim` that the headlights take, which is null until a car is set:

```gdscript
class_name LureCarSprite
extends Sprite2D
## Shows a LureCar on the player's car's sheet, see-through, with no shadow and no lights
## (TRICKS_PLAN.md §5.4.3). World gives it the sheet, and hides it with none.

var car := LureCar.new()


func _init() -> void:
	centered = false
	offset = -Vector2(CarController.FOOT)
	hframes = CarController.FRAMES + 1
	vframes = CarController.PHASES
	visible = false


func update(sim: CarSim) -> void:
	car.update(sim)
	visible = car.shown and texture != null
	if visible:
		position = Iso.tile_to_world(car.pos)
		frame_coords = Vector2i(CarController.frame(car.forward), car.phase)
		self_modulate.a = Tuning.LURE_CAR_ALPHA * car.fade
```

`actor_rect()` gains a branch before the sprites':

```gdscript
	if item is LureCarSprite:
		return Rect2()  # props that faded for it would give it away (X36)
```

It is under the veil, so by night it is as dark as the road around it (X34). It has no shadow, so it reads as a ghost of the player's car, as the phantom bus does at the same alpha (tuning.gd:337).

### 5.5 AreaDef and Tuning

`AreaDef` gains five fields after SLIDE's, each from 0 to 1, with `validate()` (line 75) checking each as lines 83–88 check the kinds' chances:

| Field | Default | PR | Meaning |
|---|---|---|---|
| `warp_chance` | 0 | 4 | How often a straight that may warp does (§5.2.1) |
| `warp_back_share` | 0.5 | 4 | The share of warps that bulge away from the next turn |
| `mirage_chance` | 0 | 5 | How often a decoy lays a mirage, in an area whose `min_straight` is at least `MIRAGE_MIN_STRAIGHT` (§5.3.1) |
| `lure_chance` | 0 | 7 | How often the decoy car drives at a junction (§5.4.1) |
| `lure_lie_share` | 0.5 | 7 | The share of its drives that take a wrong exit, where one is laid |

`Tuning` gains, the band's after `START_STRAIGHT_TILES` beside SLIDE's and `WARP_Z` after `GLOW_Z` (line 260):

| Constant | Value | PR | Meaning |
|---|---|---|---|
| `WARP_BAND_TILES` | 4 | 4 | A band's straight tiles (Q14) |
| `WARP_MARGIN_TILES` | 1 | 4 | Straight tiles before a band and after it |
| `WARP_SHIFT_TILES` | 0.25 | 4 | The most that a row moves, 32 px |
| `WARP_WINDOW_TILES` | 1.5 | 4 | How far from the centreline a row moves fully |
| `WARP_FADE_TILES` | 1.0 | 4 | Over how much farther the move fades out |
| `WARP_Z` | 4 | 4 | Above all that World draws (X22) |
| `MIRAGE_MIN_TILES` | 2 | 5 | The shortest mirage laid (§5.3.1) |
| `MIRAGE_MIN_STRAIGHT` | 3 | 5 | The shortest `min_straight` of an area where decoys lay mirages (§5.3.2) |
| `MIRAGE_SHIMMER` | 0.35 | 6 | The deepest dip of its alpha (Q17) |
| `MIRAGE_FADE_TILES` | 2.0 | 6 | Over how many tiles its end fades |
| `MIRAGE_WAVE_PER_PX`, `MIRAGE_WAVE_PER_SECOND` | 0.35, 5.0 | 6 | Its waves, as P11 drew them |
| `LURE_LEAD_TILES` | 2.0 | 7 | How far the decoy car keeps ahead of the player |
| `LURE_APPROACH_TILES` | 2.5 | 7 | How far before the junction it shows |
| `LURE_LEAVE_TILES` | 2.0 | 7 | How far along its exit it goes |
| `LURE_TURN_TILES` | 0.5 | 7 | Over how much of its route it turns |
| `LURE_FADE_TILES` | 1.0 | 7 | Over how much of its route it fades in and out |
| `LURE_CAR_ALPHA` | 0.7 | 7 | How much of it shows, as `PHANTOM_BUS_ALPHA` |

### 5.6 Tests

`Fixtures.with_chances(schedule, fields)` returns the schedule with each area duplicated and the fields set, so no test changes the cached `.tres`. Each new script has a few constants for its seeds, as the slides' tests do.

**PR 4**, about +20 tests in two new scripts and two old ones:

| File | Tests |
|---|---|
| `tests/unit/test_road_generator_tricks.gd` (new) | <ul><li>`test_straights_that_may_warp_do_at_the_chance` (E11)</li><li>`test_nothing_warps_at_chance_zero`</li><li>`test_the_start_and_the_tutorial_never_warp` (E11)</li><li>`test_a_pit_stop_never_warps` (E11)</li><li>`test_a_slide_never_warps` (E11, N29)</li><li>`test_a_straight_of_five_never_warps` (E11)</li><li>`test_warp_place_keeps_the_margins` (E11, N30)</li><li>`test_the_warp_bulges_to_the_turn_or_back_at_the_share` (E11)</li><li>`test_the_finishing_straight_may_warp` (E11)</li><li>`test_a_warp_changes_nothing_but_warp_side` (E12)</li></ul> |
| `tests/unit/test_warps.gd` (new) | <ul><li>`test_a_band_for_each_warped_straight` (E13)</li><li>`test_the_band_covers_its_tiles_and_the_window`</li><li>`test_the_shift_takes_the_side_of_the_screen` (N32)</li><li>`test_a_band_goes_with_its_first_tile` (N33)</li><li>`test_a_second_bind_drops_the_last_bands` (X37, N50)</li><li>`test_the_copy_shows_only_with_a_band_in_view` (X23, N31)</li><li>`test_bands_are_drawn_above_the_glows` (X22)</li><li>`test_no_bands_on_the_web`, if Q15's default applies</li></ul> |
| `tests/unit/test_area_def.gd` | <ul><li>`test_warp_chances_must_be_shares`</li></ul> |
| `tests/sim/test_drive_to_the_end.gd` | <ul><li>`test_tricks_change_no_drive`, with warps (E20)</li></ul> |

**PR 5**, about +27 tests in one new script and six old ones:

| File | Tests |
|---|---|
| `test_road_generator_tricks.gd` | <ul><li>`test_decoys_lay_mirages_at_the_chance` (E15)</li><li>`test_only_decoys_lay_mirages` (N39)</li><li>`test_a_mirage_runs_along_the_turn` (N41)</li><li>`test_a_mirage_gets_the_length_it_asks` (E15)</li><li>`test_mirage_tiles_are_claimed` (E15, N40)</li><li>`test_the_roads_stay_valid_with_mirages`: seeds 0–199 of the three roads, as E15 says</li><li>`test_the_path_is_the_same_with_mirages` (E15)</li><li>`test_the_tutorial_lays_no_mirage` (E15)</li><li>`test_no_mirage_where_straights_may_be_short`, on SLIDE's wide fixture (§5.3.1, N48)</li><li>`test_consecutive_decoys_keep_the_strip_clear`: §5.3.2's tightest case, laid by the generator (X19)</li><li>`test_the_mirage_stream_moves_nothing_else` (X28)</li><li>`test_the_signature_takes_mirage_tiles` (Q16, N38)</li></ul> |
| `tests/unit/test_car_sim_mirage.gd` (new) | <ul><li>`test_turning_into_a_mirage_misses_the_turn` (E16)</li><li>`test_health_can_run_out_first` (E16)</li><li>`test_cutting_in_from_the_tile_before_is_near` (E16)</li><li>`test_a_step_that_ends_beside_the_junction_is_near` (E16)</li><li>`test_a_step_that_ends_farther_back_crashes` (E16)</li><li>`test_coming_back_onto_the_junction_decides_nothing` (E16)</li><li>`test_coming_back_past_it_decides_straight_on` (E16)</li><li>`test_coming_back_onto_the_dead_end_decides_it` (E16)</li><li>`test_a_passed_mirage_crashes` (E16)</li><li>`test_no_skid_marks_on_a_mirage` (E16)</li></ul> |
| `test_road_buffer.gd` | <ul><li>`test_tiles_include_the_mirages` (E15, N35)</li><li>`test_a_mirage_goes_with_its_junction`, on a backward fixture (E15, N37)</li></ul> |
| `test_greybox_atlas.gd` | <ul><li>`test_a_mirage_has_no_road_tile` (X26, N36)</li></ul> |
| `test_world_renderer.gd` | <ul><li>`test_the_road_layer_draws_nothing_on_a_mirage` (X26)</li></ul> |
| `test_area_def.gd` | <ul><li>`test_mirage_chance_must_be_a_share`</li></ul> |
| `test_drive_to_the_end.gd` | `test_tricks_change_no_drive` lays mirages too |

**PR 6**, about +11 tests in one new script and one old one:

| File | Tests |
|---|---|
| `tests/unit/test_mirages.gd` (new) | <ul><li>`test_a_layer_for_each_mirage` (E17)</li><li>`test_the_junction_shows_the_turn` (E17)</li><li>`test_the_strip_runs_along_the_turn` (E17)</li><li>`test_its_parameters_follow_the_canvas`, with World moved: a point a tile along the strip lies 1 beyond the junction, and one a tile across it 0 (E17, X38, N53)</li><li>`test_a_layer_sits_on_the_road_layer` (X38, N52)</li><li>`test_a_layer_goes_with_its_junction`</li><li>`test_a_second_bind_drops_the_last_layers`: after a rebind, a change of the cone reaches only the new layers' materials (X37, N51)</li><li>`test_the_headlights_light_each_layer` (X25)</li></ul> |
| `test_headlights.gd` | <ul><li>`test_an_added_material_takes_what_is_shown` (X25, N42)</li><li>`test_each_change_reaches_every_material` (X25, N43)</li><li>`test_a_removed_material_is_left_alone`</li></ul> |

**PR 7**, about +20 tests in one new script and five old ones:

| File | Tests |
|---|---|
| `test_road_generator_tricks.gd` | <ul><li>`test_the_decoy_car_drives_at_the_chance` (E18)</li><li>`test_no_decoy_car_in_the_tutorial` (E18)</li><li>`test_no_decoy_car_at_a_mirage` (E18, N44)</li><li>`test_it_lies_at_the_share` (E18)</li><li>`test_it_lies_only_into_laid_exits` (E18, N45): on a fixture without slides, a first pass finds the crossroads, and the second claims the first cell of each one's dead end straight on before it is laid, so `_place_dead_end()` drops it</li><li>`test_the_lure_stream_moves_nothing_else` (E18)</li></ul> |
| `tests/unit/test_lure_car.gd` (new) | <ul><li>`test_it_keeps_ahead_of_the_player` (E19)</li><li>`test_it_takes_its_exit` (E19)</li><li>`test_it_faces_its_way` (E19)</li><li>`test_its_wheels_turn` (E19)</li><li>`test_its_wheels_turn_a_phase_at_most_a_frame` (E19, N54)</li><li>`test_it_fades_in_and_out` (E19)</li><li>`test_it_shows_late_after_a_short_straight` (X35, N46)</li><li>`test_it_hides_when_the_run_is_over` (E19)</li><li>`test_it_hides_where_it_doesnt_drive`</li><li>`test_the_sprite_shows_its_frame_and_fade` (E19)</li><li>`test_its_route_in_is_straight`</li></ul> |
| `test_area_def.gd` | <ul><li>`test_lure_chances_must_be_shares`</li></ul> |
| `test_prop_scatter.gd` | <ul><li>`test_props_dont_fade_for_the_decoy_car` (X36, N49)</li></ul> |
| `test_world_renderer.gd` | <ul><li>`test_a_second_run_reuses_the_sprite` (X37)</li></ul> |
| `test_drive_to_the_end.gd` | `test_tricks_change_no_drive` sends the decoy car too |

### 5.7 Docs (PR 8, E22)

- `plan.md` §3.2: the warp, the mirage and the decoy car beside slides, with the areas each is in.
- `docs/SLIDE.md` and `docs/TRICKS.md`, new, each about 15 KB, replacing both plans (planning.md §5): the findings, the decisions, the design and the measures, with their IDs.
- `docs/ROADGEN.md`: the four streams, and mirage tiles in R5's account.
- `IMPLEMENTATION_PLAN.md` §5.3 and D8: the four streams.
- `docs/README.md`: SL's line.
- `docs/DAYNIGHT.md` P1: the warp's bands at `WARP_Z`, above the glows (X24); and Q5: the headlights light the mirages too (X25).
- `AGENTS.md` §1: SL in the state, X# among the IDs, and the docs. §2's light rule, and `.github/instructions/light.instructions.md:9`, which this plan's PR widens (header), cite docs/TRICKS.md instead of this plan.
- The code's citations of either plan become the docs'.

## 6. Verification

### 6.1 The checks

Not run yet. Each PR's counts go into its body (AGENTS.md §3). Expected, over SLIDE's PR 3: PR 4, three scripts more, two of them test scripts, and about +20 tests; PR 5, one test script and about +27 tests; PR 6, two scripts, one of them a test script, and about +11 tests; PR 7, three scripts, one of them a test script, and about +20 tests; PR 8, none. `PATH_DIGEST` holds throughout. `ROAD_DIGEST` holds but in PR 6, where the Desert's mirages change it (E21). `smoke.sh`'s autopilot line holds: no trick changes the path or the drive (E20).

### 6.2 Negative cases

Each break must fail the tests named, and only for the reason given. A script applies each break, runs the test scripts that it names, and restores the file. With the whole suite, every case runs on the prototype and on each PR's head once its reviews are done (planning.md §4).

| N# | PR | The break | Fails |
|---|---|---|---|
| N28 | 4 | `_sample_straight()` draws the warp's rolls from `_rng_road` | Both digests in `test_road_generator_determinism.gd` |
| N29 | 4 | `_plan_warp()` without its `_slide_at` check | `test_a_slide_never_warps` |
| N30 | 4 | `warp_place()` without its `+ 1` | `test_warp_place_keeps_the_margins`: the last place is never chosen |
| N31 | 4 | `Warps.update()` leaves the copy shown | `test_the_copy_shows_only_with_a_band_in_view` |
| N32 | 4 | The shift is always to the right | `test_the_shift_takes_the_side_of_the_screen` |
| N33 | 4 | `Warps._on_tiles_freed()` keeps the bands | `test_a_band_goes_with_its_first_tile` |
| N34 | 5 | `_plan_mirage()` draws from `_rng_road` | Both digests |
| N35 | 5 | `RoadBuffer.tiles()` leaves out the mirages | `test_tiles_include_the_mirages` |
| N36 | 5 | `road_coords()` without its mirage branch | `test_a_mirage_has_no_road_tile` |
| N37 | 5 | `_free_below()` keeps the mirages | `test_a_mirage_goes_with_its_junction` |
| N38 | 5 | `signature()` leaves out the mirage tiles | `test_the_signature_takes_mirage_tiles` |
| N39 | 5 | `_plan_mirage()` lays at every kind of junction | `test_only_decoys_lay_mirages`, `test_the_roads_stay_valid_with_mirages` |
| N40 | 5 | `_plan_mirage()` claims no cell | `test_mirage_tiles_are_claimed`, `test_the_roads_stay_valid_with_mirages` |
| N41 | 5 | The mirage runs opposite the turn | `test_a_mirage_runs_along_the_turn` |
| N42 | 6 | `add_material()` copies nothing | `test_an_added_material_takes_what_is_shown` |
| N43 | 6 | `_show()` sets only `material` | `test_each_change_reaches_every_material`, `test_the_headlights_light_each_layer` |
| N44 | 7 | `_plan_lure()` without its mirage check | `test_no_decoy_car_at_a_mirage` |
| N45 | 7 | `_plan_lure()` picks from `wrong`, not `laid` | `test_it_lies_only_into_laid_exits` |
| N46 | 7 | `_from` is always −`LURE_APPROACH_TILES` | `test_it_shows_late_after_a_short_straight`: the car shows at once with a fade above 0. A long straight's `_from` is that already, so the other tests pass |
| N47 | 7 | `_plan_lure()` draws from `_rng_road` | Both digests |
| N48 | 5 | `_plan_mirage()` without its `MIRAGE_MIN_STRAIGHT` check | `test_no_mirage_where_straights_may_be_short` |
| N49 | 7 | `actor_rect()` without its `LureCarSprite` branch | `test_props_dont_fade_for_the_decoy_car` |
| N50 | 4 | `Warps.bind()` keeps the last buffer's bands | `test_a_second_bind_drops_the_last_bands` |
| N51 | 6 | `Mirages.bind()` frees the last buffer's layers but doesn't call `remove_material()` | `test_a_second_bind_drops_the_last_layers`: a change of the cone after the rebind reaches the old layers' materials |
| N52 | 6 | A mirage's layer without `Iso.layer_offset()` | `test_a_layer_sits_on_the_road_layer` |
| N53 | 6 | `mirage_along` is a tile along the mirage in the canvas's pixels, over its length squared | `test_its_parameters_follow_the_canvas`: a point a tile across the strip lies 0.6 back |
| N54 | 7 | `LureCar` takes its wheels' phase from the distance alone | `test_its_wheels_turn_a_phase_at_most_a_frame`: a long frame turns them two phases or more, which may read as turning back |

### 6.3 Names

Only the editor warns about shadowing, not CI (docs/agents/checks.md §1). The sketches' names avoid it:
- **RoadGenerator:** the new locals `rolls`, `span`, `wanted`, `fits`, `laid`, `cell`, `tile`, `k` and `exit` are as `_place_dead_end()` and `_junction()` use them, and `_plan_mirage()`'s parameters `kind` and `turn` are `_junction()`'s locals, not members.
- **Warps and Mirages** are `Node2D`s, so no local is named `material`, `position`, `scale` or `visible`: a band's material is `band_shader`.
- **LureCar** is a `RefCounted`. `update()`'s locals are `next`, `at`, `into`, `away` and `turned`, none a member.
- **LureCarSprite** is a `Sprite2D`, which has `frame`, `offset` and `texture`: its own member is `car`, and World's is `_lure_sprite`.
- **Headlights:** `add_material(other)`, as `material` is a member.
- **The shaders** name no variable `out`, `in` or `inout`, which are reserved (X31). The mirage's uniforms that the cone's include would clash with take a `mirage_` prefix.
- **The seed** is `run_seed` (docs/M1.md G13).

### 6.4 Manual checks

- **CI** runs every check on each PR.
- **The Web.** PR 4: P9's measure again on the PR's build, and a run through bands in Chrome and Firefox with no WebGL error; or, if Q15's default applies, a run in both with no band. PR 6: E17's run in both, on a Desert seed with a mirage. PR 7: a run with the decoy car in both.
- **The Fold4**, for PR 8's gathered list, with SLIDE §6.4's (planning.md §5). A device build takes no `--seed`, so each check plays until its trick shows:
  1. A warp in Rural and in the Desert, by day and by night, on the outer screen and unfolded: the road bends and comes back, the car rides it, and nothing streaks at the sides.
  2. The frame rate on a straight with a band in view, against one without (E14).
  3. A mirage in the Desert: the decoy reads as a crossroads, its shimmer shows, and turning in and driving on ends the run as §5.3.3 says.
  4. The decoy car by day and by night: whether it can be seen, and whether its lies read as fair.
  5. The owner's call: whether each trick fools, and whether any is unfair.

### 6.5 Probes and models

The probes run on `sl/prototype` (§4.1):
- **P8. The road with every trick** (E15, E18, X19, X29): done at de34366. The model is below.
- **P9. The warp's cost** (E14, X23): not run yet. On a Web export of the prototype with `Warps` roughly built and a switch that keeps a band in view, against the same build with bands off, `tools/perf/measure.mjs` runs docs/PERF.md E2's scenes in Firefox and Chrome at both ratios (docs/PERF.md §6.5). It passes if E2's floors hold and no scene is more than 1 fps slower. Then the owner checks the Fold4 (§7).
- **P10. The warp's look** (E13, X17, X18, X30, X32): the Desert done; the rest before PR 4 (§4.1 step 3). Movie Maker at 360×640 on llvmpipe: `godot --path . res://tools/sl/probes/trick_probe.tscn -- --autopilot --area=desert --seed=15`, and by night `--seed=23` with a night `--hour`. A band drawn after all that World draws bent the road, the car on it and the props, and by night the headlights' cone bent with the road. No lamp's glow lay in a band (X17), so §4.1 step 3 checks the glows. In frames 150–190 the car rode the bulge on its lane. Cacti leaned (X30). With a rect copy the band read the wrong pixels; with a viewport copy, and with none, it bent the road (X18). Short streaks showed at the left side (X32). Frames took 28.7–31.2 ms on llvmpipe with Movie Maker, which measures nothing of the cost (X23), and no frame caught the car at the band's steepest row.
- **P11. The mirage's look** (E17, X25): done, in the same runs. Seed 15 laid a mirage at a decoy heading N, and seed 23 at one heading W, each at its full length. Drawn on a `TileMapLayer` right after `RoadLayer`, with the headlights' code and their parameters copied each frame, it read as road with a shimmer by day, and by night it was lit in the cone as the road was. A shader variable named `out` didn't compile (X31). The probe also brightened the strip, which Q17 drops.
- **P12. The decoy car's look** (E19, X34, X35): not run yet. Before PR 7, with PR 7's code roughly built: Movie Maker frames by day and by night, on a warp, into a tunnel, and after a straight of 3 tiles.

The models are in Python 3.12.3, in `tools/sl/` on `sl/prototype`.

**The road with every trick** (`tricks_model.py`). It models the road as `slide_model.py` does (SLIDE §6.5), with §5.1's three streams, and places each trick as §5.2.1, §5.3.1 and §5.4.1 say. Like `slide_model.py`, it leaves out the finishing straight, which at Q10 doesn't warp. It builds 1,000 seeds of the pier's road and of the road home, and 250 endless roads of 300 turns in Rural, the Village and the Desert, whose straights the Meadows share, and on SLIDE's wide fixture, with straights of 2–12 tiles. It leaves out the tutorial, which lays no trick, the tiles past the finish, and the freeing of rows behind the car (§5.3.2 item 5). It has no `MIRAGE_MIN_STRAIGHT` check, so it lays mirages on the wide fixture, which the game won't (§5.3.1). Its checks are SLIDE's: overlaps, dropped and short dead ends, and junctions with no wrong exit or a cut one. It adds cells taken from a mirage, and counts the dead ends that mirages cut, each still at R5's length or more:

| Road | Per run | Problems |
|---|---|---|
| The pier, at Q5 and Q10–Q12 | 7.43 slides forward and 7.41 back; 6.57 warps; 12.65 decoys, 1.92 with a mirage; the decoy car at 9.07 of 112.65 junctions, lying at 4.62 | None; 67 dead ends cut in all |
| Home, the same | 7.32 and 7.30; 6.40; 12.25, 1.89; 9.08 of 112.25, lying at 4.67 | None; 93 cut |
| The pier, every trick at 1, Q5's slides | 56.08 warps; 12.65 mirages; the decoy car at 100, all lying | None |
| The pier, every trick at 1, every slide back | 70.92 slides back; no warp, as no straight is left unslid | None |
| The pier, every trick at 1, no slides | 70.92 warps | None |
| Home, the same three | 55.32 warps; 69.94 slides back; 69.94 warps | None |
| Endless Rural, every trick at 1, every slide back | 132.75 slides; 33.38 mirages; 333.38 junctions | None |
| Endless Village, the same | 211.19; 53.29; 353.29 | None |
| Endless Desert, the same | 351.00; 52.00; 352.00 | None |
| Endless wide, the same | 220.30 slides; 4.07 warps; 53.28 mirages | None; 238 slides vetoed for a mirage's cell |
| Endless wide, the same, without SLIDE's veto | 224.38 slides | 836 dead ends too short, in 244 runs |
| Endless wide, no mirages, without the veto | 224.38 slides | 644, in 236 runs |

No mirage lost a cell to an earlier tile, and no dead end was dropped or left short on any road but the wide fixture without its veto, which SLIDE §5.7.1 keeps. `python3 tools/sl/tricks_model.py 1000` prints these in about 28 s.

## 7. Owner actions

This replaces SLIDE §7 (Δ).

| When | Action | How |
|---|---|---|
| Before PR 1 | Answer Q2–Q8 and Q10–Q17 or accept their defaults, and merge `sl/plan`'s PR, which approves both plans | Q1 and Q9 are answered (header) |
| Before PR 4 | P9's Fold4 part: the frame rate through bands, against without (§6.5) | `gh workflow run ci.yml -R pompomon/roadgame --ref sl/prototype -f upload-builds=true`, then `rm -rf /tmp/roadgame-apk && gh run download <run-id> -R pompomon/roadgame -n "android-Android APK" -D /tmp/roadgame-apk && adb install -r /tmp/roadgame-apk/roadgame-debug.apk`, with that run's id (docs/agents/checks.md §4) |
| PR 8's device checks | SLIDE §6.4's and §6.4's Fold4 lists, on the build that PR 8's comment gives with the lists (planning.md §5). In a debug build, the title's Start button picks the area that Play starts in (docs/ZONE_SELECT.md) | The download above, with the run id from that comment |
| Once the device checks pass | Land PR 8, labelled `needs-owner` (§4.7) | Squash it, and remove the label |
| After PR 8 | Tag the prototype, which both plans cite, and delete SL's branches, which GitHub doesn't delete on merge | `git fetch origin sl/prototype && git push origin FETCH_HEAD:refs/tags/archive/sl/prototype`, then `git push origin --delete sl/plan sl/prototype sl/1-slides sl/2-back sl/3-areas sl/4-warp sl/5-mirage sl/6-mirage-look sl/7-decoy-car sl/8-docs`, leaving out the branches that GitHub deleted. Retarget any PR still open on one of them first (stacks.md) |

---

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| The bands cost too much on the Web or the Fold4 | A frame-rate floor fails (docs/PERF.md E2) | P9 before PR 4, and Q15 |
| Leaning sprites look broken | The warp reads as a glitch, not a bend | Q14; P10 in each area; a longer band leans less (X30) |
| Players learn the shimmer | The mirage stops fooling | It is rare (Q11), and a later plan may vary its tell |
| The mirage feels unfair | Players give up in the Desert | Its tell (Q17), its rarity, and the owner's call on the Fold4 (§6.4) |
| Players follow the decoy car blindly at first | Early runs end at its lies | It drives at 1 junction in 10, and lies at half of those (Q12), so players soon learn not to trust it |
| A reader of mirage tiles is missed | An error, or a stray draw | X27's table, and the suite with every trick at 1 (§4.1 step 5) |
| The shader include fails on the Web | No headlights or mirages there | PR 6's Web check (E17) |
| A later area with straights of 2 tiles gets decoys | Its mirages would change the path (§5.3.2) | `_plan_mirage()` lays none where `min_straight` is under `MIRAGE_MIN_STRAIGHT` (§5.3.1, N48) |
| Four tricks at once are too many | Runs feel random | Each has its own chances in each area, which the owner can tune without moving the road (§5.1) |

---

## 9. Notes for later work

- **The signposts** (SLIDE §10.3) are the cheapest trick not built.
- **Lights for the decoy car** (X34), if P12 or the Fold4 finds it lost by night.
- **Mirages elsewhere.** §5.3.2's proof covers decoys in areas whose straights are at least 3 tiles: a mirage at another kind of junction, or in an area with straights of 2, needs a proof of its own.
- **A cheaper warp.** A mesh that bends `RoadLayer` alone would need no copy, but would leave the car and the props where they are (X17).
- **More tricks.** Each stream draws a fixed number of rolls at a fixed place, so a later trick adds its own stream without moving these (X28).
