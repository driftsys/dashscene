# Changelog

## 0.2.0 (2026-12-31)

### Features

- **repo:** tag a release after its merge, and check one on Linux and macOS
  ([edc9a13]), closes [#938], refs [#1233]
- **unity:** measure memory and load time beside the Canvas ([d4cf5c9]), refs
  [#1525]
- **unity:** the Canvas baseline reports GPU frame time for both renderers
  ([e64fdd0]), refs [#1451], [#1488]
- **unity:** -pulse holds a showcase scene at rest or in a transition
  ([9237323]), refs [#1451], [#1488]
- **dashscene-core:** DS_ABI_VERSION 3 — the commit hands both painters
  occlusion pieces ([f776e75]), refs [#1450], [#1441], [#1296]
- **unity:** the overlay and text classes draw in document order through a
  render-graph pass ([60b118a]), refs [#1448]
- **measure:** CPU per presented frame, one compositor window per entry per
  sweep ([b8f6278]), closes [#1457]
- **unity:** dirty rects repack into their spans and upload as ranges (R-T4)
  ([616c9fa]), refs [#1306]
- **dashpaint:** a plain fill path, a baked gradient strip, and pipelines by
  kind set ([71ef0a3]), refs [#1449], [#1413], [#1441], [#1476], [#1477],
  [#1478]
- **unity:** the host idles when the tick reports no advance, and the heap binds
  on change ([bbef546]), refs [#1441], [#1306], [#1465], [#1467], [#1468],
  [#1472]
- **unity:** the faithful Canvas entries beside the painter, one player, one key
  ([8ef2b3b]), refs [#1441], [#1347], closes [#1444]
- **measure:** a thread-time line beside the frame-cost line, and the URP floor
  pinned ([6eb6bad]), refs [#1443], [#1441], [#1347], [#1379], [#1380]
- **unity:** an order gate for the painter, and the keys measured to order the
  picture ([9094401]), refs [#1402], [#1389], [#1404]
- **goldens:** a per-channel threshold, and a binary a shell harness can call
  ([421f2d7])
- **unity:** the showcase takes the shared vocabulary, touch, and capture mode
  ([ab932f8])
- **demo:** the showcase is drivable by hand, at the full display extent
  ([14f99dc])
- **demo:** the shared vocabulary, the scene walk and capture mode ([ebd1cf0])
- **goldens:** compare two images, with the bounds a fraction cannot see
  ([ce1ac10])
- **unity:** the scene's signal crosses the demo ABI ([1b0fb99])
- **measure:** a bundle records the core count, and the spec records the target
  ([78b4dbd]), refs [#1270]
- **unity:** the Unity host on a device — lifecycle, frame cost, and the
  recipe that drives it ([7bda7c7]), refs [#1236], [#1329], [#1346], [#1347],
  [#1369]
- **unity:** an Android player build path, and R-E7/E8/E9 acquire a check
  ([e4092bc]), refs [#1367]
- **unity:** the demo draws the showcase scenes, driven by a native producer
  ([a21a110]), refs [#1342], [#1308]
- **unity:** the package carries its native libraries, and a player resolves
  them as installed ([7102b3b]), refs [#1107]
- **unity:** a showcase demo, and a recipe that builds and runs it ([9164563]),
  refs [#1329]
- **dashscene-ffi:** the glyph atlas crosses the C ABI, and Unity draws text
  ([5a5a9d9]), refs [#1106], closes [#1123]
- **unity:** the painter draws, and a player-build gate proves it ([75e20ef]),
  refs [#1298], [#1313], [#1307], [#1315]
- **dashscene-ffi:** map a document where it is packed, not copied out first
  ([7836ddb]), refs [#1124]
- **dashscene-gpu:** layer 2's expectations are a portable probe table
  ([c8b9c8b]), refs [#828]
- **unity:** the BatchRendererGroup painter, and HLSL generated from the WGSL
  ([b52defd]), refs [#1122]
- **unity:** the C# host on the C ABI, and a gate that executes it ([2277124]),
  refs [#1106]
- **dashscene-ffi:** the committed frame crosses the C ABI under a lease
  ([f1ba218]), closes [#859], refs [#1106]
- **dashscene-validator:** a fourth gate names an unfilled placeholder and an
  undeclared overload ([3589f8d]), refs [#851], closes [#1127]
- **dashscene-ffi:** the runtime handle becomes a generational integer
  ([7982d1d]), closes [#1226]
- **dashbuf:** the placeholder surface node replacement binds to ([60b0c59]),
  closes [#1126]
- **unity:** site the C# package at unity/, and rename the boundary-B gate
  ([a23a74d]), refs [#1106], closes [#1239]
- **dashscene-gpu:** GPU execution time from the device's own timestamps
  ([70289b0]), refs [#1107]
- **repo:** the Android measurement apparatus, before the device arrives
  ([8460a21]), refs [#1107], [#1191], [#1058], closes [#1229]
- **dashscene-ffi:** assert the panic rule, move the CSS weight range to one
  place ([03068df]), refs [#979], closes [#1190], [#1206], [#1213]
- **dashscene-android:** a mapped, root-bounded load, and the harness on it
  ([2d45798]), refs [#925]
- **dashscene-gpu:** count payloads admitted to residency, share the frosted
  scene ([34233cf]), refs [#1165]
- **ci:** a merge group gets a ci check, and a shaping order that cannot revert
  a lane ([ffbccf5]), refs [#1038], [#1168]
- **repo:** run the doc-link gate in CI and on all three triples ([407be61]),
  refs [#1046], [#1116], closes [#1108], [#1109], [#1117]
- **repo:** lint the Android triple, and correct two harness claims ([c1c2a12]),
  refs [#1086]
- **dashscene-android:** check DsFace's field names against the JNI half
  ([ae3a46c]), refs [#1089]
- **ci:** package both Android APKs, the only gate that compiles their Java
  ([4a56492]), refs [#1057], closes [#1030]
- **dashscene-ffi:** a mapped document load bounded by the shown root
  ([79c97ac]), refs [#945], closes [#925]
- **dashscene-ffi:** the document load receives fonts, so text draws through the
  C ABI ([076aeba]), refs [#863], closes [#947]
- **repo:** exercise D4's split-screen case, gated on the painter drawing
  ([b8ab54e]), refs [#874]
- **repo:** a recipe that stages the split-screen exercise for [#874]
  ([07cd584]), refs [#874]
- **dashscene-desktop:** a loaded document draws its text, when the host
  supplies fonts ([16e8568]), refs [#379], closes [#863]
- **dashscene-core:** the solve, the committed table and the paint follow the
  shown root ([c29aa08]), refs [#822], closes [#838]
- **dashbuf:** a host names the shown root by its ordinal ([e8b2d1c]), refs
  [#837]
- **ci:** a manual trigger that forces the path-filtered gates ([b2c50da])
- **dashscene-desktop:** let the ordinary embedder reach the adapter
  ([215527c]), closes [#902]
- **dashc:** the Figma variant table, and the prototype reactions on it
  ([d0c4b72]), refs [#773], [#891], [#242], [#771]
- **dashscene-desktop:** expose the adapter as types, not only as a line
  ([e0bdab1]), closes [#819]
- **dashscene-web:** expose the adapter as types, not only as a line
  ([99e9c23]), closes [#815]
- **dashscene-gpu:** re-export the wgpu types its accessors hand back
  ([dcff67b]), refs [#815]
- **demo:** the showcase on Android, and one frame loop for both scene sources
  ([1360c92]), refs [#833]
- **dashscene-android:** layer 0 — the surface, the vsync loop and the
  handshake ([c79422b]), refs [#714]
- **dashscene-ffi:** the draw call, so layer 0 can put a pixel on screen
  ([bdc4449])
- **dashscene-ffi:** the C ABI every platform host sits on ([69fe861])
- **importers:** capture Figma's prototype interactions, and pin their shapes
  ([01fad33]), refs [#773]
- **dashcue:** loop tracks, the ambient animation class ([cfa75d4]), refs
  [#772], [#769]
- **dashbuf:** motion is data in the document, and a loaded file animates
  ([c7050a9]), closes [#617], refs [#771], [#255], [#625], [#626], [#852]
- **dashscene-desktop:** reach the rebind from the failure it answers
  ([ea3226f]), refs [#818]
- **dashscene-web:** recover a lost device, and let the loop be stopped
  ([d82e957]), refs [#813]
- **dashscene-gpu:** say which frame failures a host can recover from
  ([447e8b8]), refs [#813]
- **dashcue:** a step is a pair of keyframes ([4a08c72]), refs [#771], [#769]
- **dashscene-gpu:** the lean painter draws rotation ([44cd4b6]), refs [#769],
  [#770]
- **dashscene-core:** a node can rotate, in the document and through the painter
  ([974f3cb]), refs [#769], [#832], [#845]
- **repo:** give every crate the metadata its registry page is built from
  ([55d27d8]), refs [#793]
- **measure:** weigh the embeddable runtime, and defer the gate deliberately
  ([c287436]), refs [#793]
- **repo:** make the workspace publishable, and check that it stays so
  ([75c2529]), refs [#793]
- **dashscene-web:** bound the browser load by the root that is shown
  ([40b385a]), refs [#594]
- **dashscene-desktop:** the desktop integration surface, extracted from demo
  ([f457647]), refs [#793]
- **dashscene-web:** the web integration crate, extracted from demo-web
  ([b04d337]), refs [#741]
- **dashlang:** the frame clamp and the generation gate get one owner
  ([9560f41]), refs [#810]
- **goldens:** measure the startup-scaling criterion on the path a host takes
  ([57da2bf]), refs [#598]
- **dashbuf:** verify a blob when it is made resident, not when the file is
  opened ([e455fc9]), refs [#597]
- **dashpaint:** let the image table point into a mapping instead of copying
  into its own pool ([c936511]), refs [#596]
- **dashbuf:** map the .dsb rather than reading it, and give the native host a
  file to map ([e70a7ab]), refs [#595]
- **goldens:** layer 4, the perceptual band measured on a real GPU ([352ff9a]),
  refs [#586]
- **goldens:** compare the two painters offscreen, with a flat-region control
  ([bbe834f]), refs [#746]
- **dashscene-gpu:** draw the backdrop blur ([e116102]), refs [#733]
- **demo:** name the drawing painter on screen ([ff92422])
- **demo:** the web target, and lazy .dsb section loading ([8eab729]), refs
  [#569]
- **corpus:** load the showcase resources without a filesystem ([4535705]), refs
  [#587]
- **dashscene-gpu:** draw the two shadow kinds ([b61bba6]), refs [#584]
- **dashscene-gpu:** draw render-target group opacity ([a6c101a]), refs [#583]
- **dashscene-gpu:** draw gradient fills ([b76bd65]), refs [#715]
- **dashscene-gpu:** draw text and baked vector fields ([73d7682]), refs [#582]
- **dashscene-gpu:** atlas residency, and the image fills it exists for
  ([beede61]), refs [#581]
- **dashpaint:** carry the image extent on the boundary-B row ([14bca59]), refs
  [#716]
- **dashpaint:** admit baked texel payloads at boundary B ([da98960]), refs
  [#640]
- **dashscene-gpu:** draw the outline stroke ([feadf7e]), refs [#569]
- **dashscene-gpu:** present to a window, and hold the frame path's buffers
  ([8aad621]), refs [#585]
- **dashscene-gpu:** pipelines, bind groups and the first pixels ([f13490d]),
  refs [#580]
- **dashscene-gpu:** the SDF shader library and layer-2 conformance ([1111a70]),
  refs [#579]
- **dashscene-gpu:** pack boundary B into one ordered instance buffer
  ([a7bb0ce]), refs [#578]
- **dashscene-validator:** name a fill binding on a non-solid fill ([b322fb2]),
  refs [#667], [#666], [#693]
- **dashlang:** give the builder the paint vocabulary ([f585ffc])
- **ci:** assert E1 to E7 together, as the v0 exit gate ([e6c8350]), refs [#49],
  [#47]
- **dashscene-unity:** hold boundary B to a C representation, enforced by the
  compiler ([2af9fe8]), refs [#600], [#578], [#596], [#569]
- **dashscene-gpu:** reserve the crate, compile the seam, record the strategy
  ([ef7c828]), refs [#577], [#569], [#588], [#445]
- **demo:** load a compiled .dsb document instead of the placeholder scene
  ([57be5e2]), refs [#575], [#568]
- **demo:** drive a scene's own signal and variant switch from input
  ([366d9c0]), refs [#568], [#574], [#630]
- **demo:** play every showcase scene in turn, so the checklist is one run
  ([98ed6d5]), closes [#628]
- **corpus:** add the showcase scenes the demonstration draws ([18eac9c]), refs
  [#568]
- **demo:** add the frame loop, the dt clamp, and the clock invariant
  ([dd1f275]), refs [#568]
- **demo:** add the Present seam and the Skia blit behind it ([eb9fbd5]), refs
  [#571], [#568]
- **dashscene-core:** commit produces the glyph-run table ([3506c49]), closes
  [#542]
- **dashpack:** end HiFi's image-fill walk at the finest lossy rung ([dfa69d0]),
  refs [#553]
- **dashscene-validator:** check the MSDF 14 px/em floor against the reachable
  size ([792b2e5]), refs [#373]
- **dashscene-validator:** the R4 binding-containment check ([55ce234]), refs
  [#257]
- **corpus:** capture the cross-file library pair, and replay it ([43c9302]),
  refs [#265]
- **corpus:** capture grid-fr-overflow, answering the [#271] open question
  ([f2f4ba7]), refs [#271]
- **importers:** add the grid-fr-overflow fixture-author command ([7ab3530]),
  refs [#271]
- **corpus:** capture the real-file and trim-demo fixtures ([9e32314]), refs
  [#265]
- **goldens:** render every quality profile through the reference painter
  ([ac2ab46]), closes [#435]
- **dashbuf:** bind canonical hashes to derived payloads through a manifest
  section ([8deb048]), closes [#434]
- **dashpack:** choose an encoding by measured band, and give a distance field
  no lossy rung ([6f8198d]), closes [#432]
- **dashbuf:** assemble the RAW cold bank through one path, moving zero bytes
  ([825e52b]), closes [#433]
- **dashpack:** write KTX2, and check it against an independent reader
  ([99db780]), closes [#431]
- **dashscene-validator:** cross-check an asset entry against the payload it
  names ([94f93eb]), closes [#416]
- **dashpack:** encode and decode ASTC through a vendored astcenc ([28f0778]),
  refs [#430], [#345]
- **dashpack:** the packer crate, and its name registered ([dd197d7]), refs
  [#345]
- **importers:** script the baked-vector backdrop-blur fixture ([8739932]), refs
  [#413]
- **dashbuf:** assets become a content-addressed table with blob payloads
  ([e59f453]), closes [#107]
- **dashc:** identify and header-parse image bytes at the compile gate
  ([a0facd0]), closes [#400]
- **dashc:** a .dsb file becomes a sectioned container ([a4ffeb3]), closes
  [#401]
- **dashbuf:** add the .dsb sectioned-container envelope ([6ef7e73]), closes
  [#399]
- **dashscene-skia:** render backdrop blur, and settle what it samples
  ([185d42f]), refs [#393]
- **dashpaint:** declare backdrop sampling and narrow the reordering licence
  ([7836ff9]), refs [#393], [#344]
- **dashbuf:** lower backdrop blur into the schema as core vocabulary
  ([2c6b37f]), refs [#393], [#344]
- **corpus:** capture the backdrop-blur fixture ([3fd9580]), refs [#344]
- **importers:** add the backdrop-blur command to the fixture-author plugin
  ([779e36f]), refs [#344]
- **dashscene-typeset:** match a document's font family against the pinned
  cascade ([16f4d55]), closes [#385]
- **corpus:** ship Inter at weights 400/500/600/700 with its four atlases
  ([b26710b]), refs [#385]
- **dashscene-typeset:** select a font face by CSS weight ([0033227]), closes
  [#368]
- **dashbuf:** express stacked fills end to end (C1, [#146]) ([0c3dfe6])
- **dashc:** lower Figma node opacity, mask nodes, and hidden nodes ([2491bd4])
- **dashc:** lower Figma VECTOR nodes to baked MSDF fields ([#340]) ([f23a7ac])
- **dashc:** lower Figma standard-ligatures-off to a ligatures_off text axis
  ([f0f69d6])
- **dashbuf:** accept JPEG and static GIF image fills end to end ([df8a756])
- **importers:** add six v0.10 fixture-author plugin commands ([4194629])
- **goldens:** commit the import-fidelity oracle on self-authored fixtures
  ([af20de5])
- **dashscene-engine:** honor the lowered text axes in measure and render
  ([a9e1c2e])
- **goldens:** add render_dsb and the just render recipe for live imports
  ([662cfed])
- **dashc:** lower Figma text line-height, letter-spacing, and alignment
  ([69538f9])
- **importers:** auto-pull local component masters and warn on the unplaceable
  ([ef8ecae])
- **dashc:** add a partial-emit mode so a real Figma file emits despite gaps
  ([e7ac9de])
- **repo:** add reprobe harness for real-file import probing ([e8f771b])
- **importers:** add the text-baseline fixture-author command for the E7 oracle
  ([c7e9ba4])
- **dashc:** lower RECTANGLE, SECTION, and GROUP Figma node types ([#309])
  ([ba13941])
- **goldens:** wire the shadow and Noto text fixtures into the E7 oracle
  ([4af6637]), refs [#265], [#49], [#303], [#304], [#314]
- **importers:** fixture-author commands for E7 text/shadow frames ([125727a]),
  refs [#304], [#265]
- **goldens:** render text in the E7 design-source oracle ([2962109]), refs
  [#303]
- **goldens:** render the imported fixture as the E7 oracle reference
  ([f93bae8]), refs [#265], [#49]
- **dashscene-core:** add VariantValue::Visible for variant topology change
  ([23d23fe])
- **goldens:** design-source render oracle tooling (E7) ([058e5a6]), refs [#284]
- **dashlang:** DSL-generated stress corpus for E3 ([b49f2c5])
- **dashscene-skia:** render drop and inner shadows live (v0.8) ([0b1048e])
- **dashc:** un-pin the GRID/WRAP/BASELINE Figma refusals (v0.8) ([f237103]),
  closes [#264]
- **dashscene-core:** resolve shape masks and group opacity at commit
  ([000e616])
- **dashscene-engine:** solve wrap, grid spans, and baseline (v0.8) ([6e59f06])
- **importers:** join the sidecar against the vartable into binding rows
  ([ea1cb99])
- **dashc:** lower joined Figma variable bindings into the document ([eeddc80])
- **dashbuf:** serialize the binding tables; load and validate them ([300152b])
- **dashlang:** complete the channel set, stage bindings, add attach_live
  ([52b441e])
- **dashscene-engine:** own one decodable PropKey packing ([028ad89])
- **dashscene-core:** add the signal and binding tables to the arena ([824ceaa])
- **importers:** resolve cross-file library components by declared key
  ([2c2804e])
- **importers:** build the annotator plugin — roles and token export
  ([7b62fc9])
- **importers:** trim design-time layers before the export closure ([6a009ca])
- **importers:** bump the refs contract and extend the drift oracle ([1c93329])
- **dashc:** lower local components, instances, and declared roots ([d08e766])
- **dashscene-validator:** full diagnostic rule set and waivers ([c1fb4e7])
- **dashc:** lower full-circle ellipses to the rounded-rect vocabulary
  ([6b5fc77])
- **importers:** token resolution phase 1 — resolved-literal sidecar
  ([75886b8])
- **dashc:** lower Figma TEXT nodes into the document text vocabulary
  ([1617af2]), closes [#224]
- **importers:** declared-roots export closure ([c3a87e3])
- **dashc:** lower Figma auto-layout into the flex vocabulary ([c9b547f])
- **dashscene-typeset:** multi-font fallback cascade ([f018347])
- **goldens:** render the E2 Arabic screen golden ([95b7478])
- **dashscene-typeset:** shape Arabic runs with contextual forms and digit
  shapes ([1816636])
- **dashscene-typeset:** compute GSUB charset closure for Arabic ([48b721b])
- **corpus:** add Noto Sans Arabic v2.013 fixture font ([3987ce2])
- **dashscene-typeset:** split text into bidi level runs and place RTL
  ([1e3e850])
- **dashscene-skia:** render glyph runs as MSDF atlas quads ([9412e7a]), closes
  [#30]
- **dashscene-engine:** minimal FLIP for variant-switch layout deltas
  ([22c8602])
- **dashlang:** add the reactive layer — signals, bindings, transforms,
  per-frame flush ([dedcdd4])
- **dashscene-core:** incremental commit that scales with the change ([65beda7])
- **dashlang:** add Built and Scene::build_with(solver) ([7a075c7])
- **dashlang:** add the v0.2 flex vocabulary to Node ([c6ae730])
- **dashscene-core:** add variant table + set_variant commit-time resolution
  ([f3d8b31]), closes [#20]
- **dashscene-core:** add Prop::Visible, lowered to Taffy Display::None
  ([c91faa2]), closes [#165]
- **dashpaint:** carry the dirty set across boundary B ([7f668aa]), closes
  [#163]
- **dashscene-engine:** measure callback so text drives hug sizing ([95c9d6f]),
  closes [#29]
- **importers:** the Deno importer that drives dashc.wasm ([2fb98de])
- **dashc:** a callable wasm ABI, and the golden that pins it ([c05ab28])
- **dashc:** lower Figma REST JSON into a .dsb ([ce387aa])
- **dashscene-validator:** let a producer assemble a Report ([1ecf11b])
- **repo:** capture the tier-1 Figma fixture corpus ([dc201bf])
- **repo:** add the v03-paint fixture-author command and register the fixture
  ([8ade679])
- **dashc:** the SCD compile pipeline — model, deterministic emitter, load
  path ([f881265]), closes [#130], [#131]
- **dashscene-core:** resolve subtree clips into per-rect clip regions
  ([9d355bf]), closes [#97]
- **dashscene-validator:** three named-diagnostic gates for the v0.3 vocabulary
  ([184691b]), closes [#15], [#63], [#100]
- **dashscene-engine:** map child margin into the Taffy style ([8986e91])
- **dashscene-core:** child margin intent and the negative-gap lowering
  ([459514e])
- **dashbuf:** add child margin to LayoutConstraints ([cd991a9])
- **goldens:** per-family v0.3 paint goldens (bisect-by-construction)
  ([8b3c683])
- **goldens:** golden-test the v0.3 paint vocabulary ([9f7bb7f])
- **dashscene-skia:** paint the v0.3 vocabulary ([25d36e8])
- **dashpaint:** image assets cross boundary B (ImageTable; paint widened)
  ([2d2ff76])
- **dashbuf:** image-fill transform and tile scale (v0.3 crop/tile) ([03577fe])
- **dashscene-engine:** Taffy solve over the LayoutSolver seam ([2c03dbd])
- **dashscene-core:** pluggable LayoutSolver seam for commit ([3d1eae3])
- **dashscene-typeset:** add the Latin layout pipeline — greedy wrap,
  baselines, run cache ([b6d6813])
- **dashscene-typeset:** add Font and liga-off rustybuzz shaping ([060f163])
- **goldens:** golden-test the v0.1 walking-skeleton scene ([0834a8b])
- **goldens:** add the golden diff tooling crate ([a922a17])
- **dashscene-core:** mirror the flex layout vocabulary in the intent model
  ([477308e])
- **dashbuf:** add the v0.2 flex layout vocabulary ([96e84be])
- **dashcue:** define mid-flight retarget and variant-transition stagger
  ([cef584a])
- **dashcue:** add the caller-advanced scheduler with tween tracks ([6bd5c65])
- **dashcue:** add the descriptive animation vocabulary types ([eb7b299])
- **dashscene-core:** add text content + style intent (Prop::Text,
  Prop::TextStyle) ([29823dd])
- **dashbuf:** add the text vocabulary — strings pool, text style pool, node
  refs ([4d6591c])
- **dashscene-skia:** CPU-raster Painter over skia-safe (boundary B end to end)
  ([187649c])
- **dashscene-core:** consume dashpaint's boundary-B types; drop the NO_PAINT
  sentinel ([4bb8025])
- **dashpaint:** type the paint index (PaintIndex newtype) ([1716bb0])
- **dashscene-typeset:** commit the ASCII fixture atlas + regeneration example
  ([f19da60])
- **dashscene-typeset:** assemble the atlas pipeline — generate() + bundle IO
  ([477d5a4])
- **dashscene-typeset:** wrap msdf-atlas-gen — discovery, version gate,
  canonical args ([47ebccd])
- **dashscene-typeset:** add the atlas metrics blob (postcard, canonical)
  ([9ed0e0a])
- **dashscene-typeset:** add cmap charset→glyph-id closure + Noto Sans fixture
  font ([84f5c60])
- **dashlang:** minimal value-tree builder over dashscene-core ([99fb8a1])
- **dashpaint:** grow the paint table to the v0.3 vocabulary ([bf50832])
- **dashbuf:** grow the schema to the v0.3 paint vocabulary ([9c4e352])
- **dashscene-core:** arena with staged open/set_prop/commit ([08475dc])
- **dashscene-core:** committed-output types (boundary-B shapes) ([9d42490])
- **dashbuf:** add authored x/y offset to FixedSizeLayout ([ae3f60c])
- **repo:** add Figma fixture capture tool (record-and-replay) ([aefe5a7])
- **dashpaint:** add the Painter trait (boundary B) ([245e7b0])
- **dashpaint:** add boundary-B value types and the paint table ([5099d1c])
- **dashbuf:** minimal .dsb schema — node tree, fixed-size layout, solid fill
  ([097554f])

[edc9a13]: https://github.com/driftsys/dashscene/commit/edc9a13
[#938]: https://github.com/driftsys/dashscene/issues/938
[#1233]: https://github.com/driftsys/dashscene/issues/1233
[d4cf5c9]: https://github.com/driftsys/dashscene/commit/d4cf5c9
[#1525]: https://github.com/driftsys/dashscene/issues/1525
[e64fdd0]: https://github.com/driftsys/dashscene/commit/e64fdd0
[#1451]: https://github.com/driftsys/dashscene/issues/1451
[#1488]: https://github.com/driftsys/dashscene/issues/1488
[9237323]: https://github.com/driftsys/dashscene/commit/9237323
[f776e75]: https://github.com/driftsys/dashscene/commit/f776e75
[#1450]: https://github.com/driftsys/dashscene/issues/1450
[#1441]: https://github.com/driftsys/dashscene/issues/1441
[#1296]: https://github.com/driftsys/dashscene/issues/1296
[60b118a]: https://github.com/driftsys/dashscene/commit/60b118a
[#1448]: https://github.com/driftsys/dashscene/issues/1448
[b8f6278]: https://github.com/driftsys/dashscene/commit/b8f6278
[#1457]: https://github.com/driftsys/dashscene/issues/1457
[616c9fa]: https://github.com/driftsys/dashscene/commit/616c9fa
[#1306]: https://github.com/driftsys/dashscene/issues/1306
[71ef0a3]: https://github.com/driftsys/dashscene/commit/71ef0a3
[#1449]: https://github.com/driftsys/dashscene/issues/1449
[#1413]: https://github.com/driftsys/dashscene/issues/1413
[#1476]: https://github.com/driftsys/dashscene/issues/1476
[#1477]: https://github.com/driftsys/dashscene/issues/1477
[#1478]: https://github.com/driftsys/dashscene/issues/1478
[bbef546]: https://github.com/driftsys/dashscene/commit/bbef546
[#1465]: https://github.com/driftsys/dashscene/issues/1465
[#1467]: https://github.com/driftsys/dashscene/issues/1467
[#1468]: https://github.com/driftsys/dashscene/issues/1468
[#1472]: https://github.com/driftsys/dashscene/issues/1472
[8ef2b3b]: https://github.com/driftsys/dashscene/commit/8ef2b3b
[#1347]: https://github.com/driftsys/dashscene/issues/1347
[#1444]: https://github.com/driftsys/dashscene/issues/1444
[6eb6bad]: https://github.com/driftsys/dashscene/commit/6eb6bad
[#1443]: https://github.com/driftsys/dashscene/issues/1443
[#1379]: https://github.com/driftsys/dashscene/issues/1379
[#1380]: https://github.com/driftsys/dashscene/issues/1380
[9094401]: https://github.com/driftsys/dashscene/commit/9094401
[#1402]: https://github.com/driftsys/dashscene/issues/1402
[#1389]: https://github.com/driftsys/dashscene/issues/1389
[#1404]: https://github.com/driftsys/dashscene/issues/1404
[421f2d7]: https://github.com/driftsys/dashscene/commit/421f2d7
[ab932f8]: https://github.com/driftsys/dashscene/commit/ab932f8
[14f99dc]: https://github.com/driftsys/dashscene/commit/14f99dc
[ebd1cf0]: https://github.com/driftsys/dashscene/commit/ebd1cf0
[ce1ac10]: https://github.com/driftsys/dashscene/commit/ce1ac10
[1b0fb99]: https://github.com/driftsys/dashscene/commit/1b0fb99
[78b4dbd]: https://github.com/driftsys/dashscene/commit/78b4dbd
[#1270]: https://github.com/driftsys/dashscene/issues/1270
[7bda7c7]: https://github.com/driftsys/dashscene/commit/7bda7c7
[#1236]: https://github.com/driftsys/dashscene/issues/1236
[#1329]: https://github.com/driftsys/dashscene/issues/1329
[#1346]: https://github.com/driftsys/dashscene/issues/1346
[#1369]: https://github.com/driftsys/dashscene/issues/1369
[e4092bc]: https://github.com/driftsys/dashscene/commit/e4092bc
[#1367]: https://github.com/driftsys/dashscene/issues/1367
[a21a110]: https://github.com/driftsys/dashscene/commit/a21a110
[#1342]: https://github.com/driftsys/dashscene/issues/1342
[#1308]: https://github.com/driftsys/dashscene/issues/1308
[7102b3b]: https://github.com/driftsys/dashscene/commit/7102b3b
[#1107]: https://github.com/driftsys/dashscene/issues/1107
[9164563]: https://github.com/driftsys/dashscene/commit/9164563
[5a5a9d9]: https://github.com/driftsys/dashscene/commit/5a5a9d9
[#1106]: https://github.com/driftsys/dashscene/issues/1106
[#1123]: https://github.com/driftsys/dashscene/issues/1123
[75e20ef]: https://github.com/driftsys/dashscene/commit/75e20ef
[#1298]: https://github.com/driftsys/dashscene/issues/1298
[#1313]: https://github.com/driftsys/dashscene/issues/1313
[#1307]: https://github.com/driftsys/dashscene/issues/1307
[#1315]: https://github.com/driftsys/dashscene/issues/1315
[7836ddb]: https://github.com/driftsys/dashscene/commit/7836ddb
[#1124]: https://github.com/driftsys/dashscene/issues/1124
[c8b9c8b]: https://github.com/driftsys/dashscene/commit/c8b9c8b
[#828]: https://github.com/driftsys/dashscene/issues/828
[b52defd]: https://github.com/driftsys/dashscene/commit/b52defd
[#1122]: https://github.com/driftsys/dashscene/issues/1122
[2277124]: https://github.com/driftsys/dashscene/commit/2277124
[f1ba218]: https://github.com/driftsys/dashscene/commit/f1ba218
[#859]: https://github.com/driftsys/dashscene/issues/859
[3589f8d]: https://github.com/driftsys/dashscene/commit/3589f8d
[#851]: https://github.com/driftsys/dashscene/issues/851
[#1127]: https://github.com/driftsys/dashscene/issues/1127
[7982d1d]: https://github.com/driftsys/dashscene/commit/7982d1d
[#1226]: https://github.com/driftsys/dashscene/issues/1226
[60b0c59]: https://github.com/driftsys/dashscene/commit/60b0c59
[#1126]: https://github.com/driftsys/dashscene/issues/1126
[a23a74d]: https://github.com/driftsys/dashscene/commit/a23a74d
[#1239]: https://github.com/driftsys/dashscene/issues/1239
[70289b0]: https://github.com/driftsys/dashscene/commit/70289b0
[8460a21]: https://github.com/driftsys/dashscene/commit/8460a21
[#1191]: https://github.com/driftsys/dashscene/issues/1191
[#1058]: https://github.com/driftsys/dashscene/issues/1058
[#1229]: https://github.com/driftsys/dashscene/issues/1229
[03068df]: https://github.com/driftsys/dashscene/commit/03068df
[#979]: https://github.com/driftsys/dashscene/issues/979
[#1190]: https://github.com/driftsys/dashscene/issues/1190
[#1206]: https://github.com/driftsys/dashscene/issues/1206
[#1213]: https://github.com/driftsys/dashscene/issues/1213
[2d45798]: https://github.com/driftsys/dashscene/commit/2d45798
[#925]: https://github.com/driftsys/dashscene/issues/925
[34233cf]: https://github.com/driftsys/dashscene/commit/34233cf
[#1165]: https://github.com/driftsys/dashscene/issues/1165
[ffbccf5]: https://github.com/driftsys/dashscene/commit/ffbccf5
[#1038]: https://github.com/driftsys/dashscene/issues/1038
[#1168]: https://github.com/driftsys/dashscene/issues/1168
[407be61]: https://github.com/driftsys/dashscene/commit/407be61
[#1046]: https://github.com/driftsys/dashscene/issues/1046
[#1116]: https://github.com/driftsys/dashscene/issues/1116
[#1108]: https://github.com/driftsys/dashscene/issues/1108
[#1109]: https://github.com/driftsys/dashscene/issues/1109
[#1117]: https://github.com/driftsys/dashscene/issues/1117
[c1c2a12]: https://github.com/driftsys/dashscene/commit/c1c2a12
[#1086]: https://github.com/driftsys/dashscene/issues/1086
[ae3a46c]: https://github.com/driftsys/dashscene/commit/ae3a46c
[#1089]: https://github.com/driftsys/dashscene/issues/1089
[4a56492]: https://github.com/driftsys/dashscene/commit/4a56492
[#1057]: https://github.com/driftsys/dashscene/issues/1057
[#1030]: https://github.com/driftsys/dashscene/issues/1030
[79c97ac]: https://github.com/driftsys/dashscene/commit/79c97ac
[#945]: https://github.com/driftsys/dashscene/issues/945
[076aeba]: https://github.com/driftsys/dashscene/commit/076aeba
[#863]: https://github.com/driftsys/dashscene/issues/863
[#947]: https://github.com/driftsys/dashscene/issues/947
[b8ab54e]: https://github.com/driftsys/dashscene/commit/b8ab54e
[#874]: https://github.com/driftsys/dashscene/issues/874
[07cd584]: https://github.com/driftsys/dashscene/commit/07cd584
[16e8568]: https://github.com/driftsys/dashscene/commit/16e8568
[#379]: https://github.com/driftsys/dashscene/issues/379
[c29aa08]: https://github.com/driftsys/dashscene/commit/c29aa08
[#822]: https://github.com/driftsys/dashscene/issues/822
[#838]: https://github.com/driftsys/dashscene/issues/838
[e8b2d1c]: https://github.com/driftsys/dashscene/commit/e8b2d1c
[#837]: https://github.com/driftsys/dashscene/issues/837
[b2c50da]: https://github.com/driftsys/dashscene/commit/b2c50da
[215527c]: https://github.com/driftsys/dashscene/commit/215527c
[#902]: https://github.com/driftsys/dashscene/issues/902
[d0c4b72]: https://github.com/driftsys/dashscene/commit/d0c4b72
[#773]: https://github.com/driftsys/dashscene/issues/773
[#891]: https://github.com/driftsys/dashscene/issues/891
[#242]: https://github.com/driftsys/dashscene/issues/242
[#771]: https://github.com/driftsys/dashscene/issues/771
[e0bdab1]: https://github.com/driftsys/dashscene/commit/e0bdab1
[#819]: https://github.com/driftsys/dashscene/issues/819
[99e9c23]: https://github.com/driftsys/dashscene/commit/99e9c23
[#815]: https://github.com/driftsys/dashscene/issues/815
[dcff67b]: https://github.com/driftsys/dashscene/commit/dcff67b
[1360c92]: https://github.com/driftsys/dashscene/commit/1360c92
[#833]: https://github.com/driftsys/dashscene/issues/833
[c79422b]: https://github.com/driftsys/dashscene/commit/c79422b
[#714]: https://github.com/driftsys/dashscene/issues/714
[bdc4449]: https://github.com/driftsys/dashscene/commit/bdc4449
[69fe861]: https://github.com/driftsys/dashscene/commit/69fe861
[01fad33]: https://github.com/driftsys/dashscene/commit/01fad33
[cfa75d4]: https://github.com/driftsys/dashscene/commit/cfa75d4
[#772]: https://github.com/driftsys/dashscene/issues/772
[#769]: https://github.com/driftsys/dashscene/issues/769
[c7050a9]: https://github.com/driftsys/dashscene/commit/c7050a9
[#617]: https://github.com/driftsys/dashscene/issues/617
[#255]: https://github.com/driftsys/dashscene/issues/255
[#625]: https://github.com/driftsys/dashscene/issues/625
[#626]: https://github.com/driftsys/dashscene/issues/626
[#852]: https://github.com/driftsys/dashscene/issues/852
[ea3226f]: https://github.com/driftsys/dashscene/commit/ea3226f
[#818]: https://github.com/driftsys/dashscene/issues/818
[d82e957]: https://github.com/driftsys/dashscene/commit/d82e957
[#813]: https://github.com/driftsys/dashscene/issues/813
[447e8b8]: https://github.com/driftsys/dashscene/commit/447e8b8
[4a08c72]: https://github.com/driftsys/dashscene/commit/4a08c72
[44cd4b6]: https://github.com/driftsys/dashscene/commit/44cd4b6
[#770]: https://github.com/driftsys/dashscene/issues/770
[974f3cb]: https://github.com/driftsys/dashscene/commit/974f3cb
[#832]: https://github.com/driftsys/dashscene/issues/832
[#845]: https://github.com/driftsys/dashscene/issues/845
[55d27d8]: https://github.com/driftsys/dashscene/commit/55d27d8
[#793]: https://github.com/driftsys/dashscene/issues/793
[c287436]: https://github.com/driftsys/dashscene/commit/c287436
[75c2529]: https://github.com/driftsys/dashscene/commit/75c2529
[40b385a]: https://github.com/driftsys/dashscene/commit/40b385a
[#594]: https://github.com/driftsys/dashscene/issues/594
[f457647]: https://github.com/driftsys/dashscene/commit/f457647
[b04d337]: https://github.com/driftsys/dashscene/commit/b04d337
[#741]: https://github.com/driftsys/dashscene/issues/741
[9560f41]: https://github.com/driftsys/dashscene/commit/9560f41
[#810]: https://github.com/driftsys/dashscene/issues/810
[57da2bf]: https://github.com/driftsys/dashscene/commit/57da2bf
[#598]: https://github.com/driftsys/dashscene/issues/598
[e455fc9]: https://github.com/driftsys/dashscene/commit/e455fc9
[#597]: https://github.com/driftsys/dashscene/issues/597
[c936511]: https://github.com/driftsys/dashscene/commit/c936511
[#596]: https://github.com/driftsys/dashscene/issues/596
[e70a7ab]: https://github.com/driftsys/dashscene/commit/e70a7ab
[#595]: https://github.com/driftsys/dashscene/issues/595
[352ff9a]: https://github.com/driftsys/dashscene/commit/352ff9a
[#586]: https://github.com/driftsys/dashscene/issues/586
[bbe834f]: https://github.com/driftsys/dashscene/commit/bbe834f
[#746]: https://github.com/driftsys/dashscene/issues/746
[e116102]: https://github.com/driftsys/dashscene/commit/e116102
[#733]: https://github.com/driftsys/dashscene/issues/733
[ff92422]: https://github.com/driftsys/dashscene/commit/ff92422
[8eab729]: https://github.com/driftsys/dashscene/commit/8eab729
[#569]: https://github.com/driftsys/dashscene/issues/569
[4535705]: https://github.com/driftsys/dashscene/commit/4535705
[#587]: https://github.com/driftsys/dashscene/issues/587
[b61bba6]: https://github.com/driftsys/dashscene/commit/b61bba6
[#584]: https://github.com/driftsys/dashscene/issues/584
[a6c101a]: https://github.com/driftsys/dashscene/commit/a6c101a
[#583]: https://github.com/driftsys/dashscene/issues/583
[b76bd65]: https://github.com/driftsys/dashscene/commit/b76bd65
[#715]: https://github.com/driftsys/dashscene/issues/715
[73d7682]: https://github.com/driftsys/dashscene/commit/73d7682
[#582]: https://github.com/driftsys/dashscene/issues/582
[beede61]: https://github.com/driftsys/dashscene/commit/beede61
[#581]: https://github.com/driftsys/dashscene/issues/581
[14bca59]: https://github.com/driftsys/dashscene/commit/14bca59
[#716]: https://github.com/driftsys/dashscene/issues/716
[da98960]: https://github.com/driftsys/dashscene/commit/da98960
[#640]: https://github.com/driftsys/dashscene/issues/640
[feadf7e]: https://github.com/driftsys/dashscene/commit/feadf7e
[8aad621]: https://github.com/driftsys/dashscene/commit/8aad621
[#585]: https://github.com/driftsys/dashscene/issues/585
[f13490d]: https://github.com/driftsys/dashscene/commit/f13490d
[#580]: https://github.com/driftsys/dashscene/issues/580
[1111a70]: https://github.com/driftsys/dashscene/commit/1111a70
[#579]: https://github.com/driftsys/dashscene/issues/579
[a7bb0ce]: https://github.com/driftsys/dashscene/commit/a7bb0ce
[#578]: https://github.com/driftsys/dashscene/issues/578
[b322fb2]: https://github.com/driftsys/dashscene/commit/b322fb2
[#667]: https://github.com/driftsys/dashscene/issues/667
[#666]: https://github.com/driftsys/dashscene/issues/666
[#693]: https://github.com/driftsys/dashscene/issues/693
[f585ffc]: https://github.com/driftsys/dashscene/commit/f585ffc
[e6c8350]: https://github.com/driftsys/dashscene/commit/e6c8350
[#49]: https://github.com/driftsys/dashscene/issues/49
[#47]: https://github.com/driftsys/dashscene/issues/47
[2af9fe8]: https://github.com/driftsys/dashscene/commit/2af9fe8
[#600]: https://github.com/driftsys/dashscene/issues/600
[ef7c828]: https://github.com/driftsys/dashscene/commit/ef7c828
[#577]: https://github.com/driftsys/dashscene/issues/577
[#588]: https://github.com/driftsys/dashscene/issues/588
[#445]: https://github.com/driftsys/dashscene/issues/445
[57be5e2]: https://github.com/driftsys/dashscene/commit/57be5e2
[#575]: https://github.com/driftsys/dashscene/issues/575
[#568]: https://github.com/driftsys/dashscene/issues/568
[366d9c0]: https://github.com/driftsys/dashscene/commit/366d9c0
[#574]: https://github.com/driftsys/dashscene/issues/574
[#630]: https://github.com/driftsys/dashscene/issues/630
[98ed6d5]: https://github.com/driftsys/dashscene/commit/98ed6d5
[#628]: https://github.com/driftsys/dashscene/issues/628
[18eac9c]: https://github.com/driftsys/dashscene/commit/18eac9c
[dd1f275]: https://github.com/driftsys/dashscene/commit/dd1f275
[eb9fbd5]: https://github.com/driftsys/dashscene/commit/eb9fbd5
[#571]: https://github.com/driftsys/dashscene/issues/571
[3506c49]: https://github.com/driftsys/dashscene/commit/3506c49
[#542]: https://github.com/driftsys/dashscene/issues/542
[dfa69d0]: https://github.com/driftsys/dashscene/commit/dfa69d0
[#553]: https://github.com/driftsys/dashscene/issues/553
[792b2e5]: https://github.com/driftsys/dashscene/commit/792b2e5
[#373]: https://github.com/driftsys/dashscene/issues/373
[55ce234]: https://github.com/driftsys/dashscene/commit/55ce234
[#257]: https://github.com/driftsys/dashscene/issues/257
[43c9302]: https://github.com/driftsys/dashscene/commit/43c9302
[#265]: https://github.com/driftsys/dashscene/issues/265
[f2f4ba7]: https://github.com/driftsys/dashscene/commit/f2f4ba7
[#271]: https://github.com/driftsys/dashscene/issues/271
[7ab3530]: https://github.com/driftsys/dashscene/commit/7ab3530
[9e32314]: https://github.com/driftsys/dashscene/commit/9e32314
[ac2ab46]: https://github.com/driftsys/dashscene/commit/ac2ab46
[#435]: https://github.com/driftsys/dashscene/issues/435
[8deb048]: https://github.com/driftsys/dashscene/commit/8deb048
[#434]: https://github.com/driftsys/dashscene/issues/434
[6f8198d]: https://github.com/driftsys/dashscene/commit/6f8198d
[#432]: https://github.com/driftsys/dashscene/issues/432
[825e52b]: https://github.com/driftsys/dashscene/commit/825e52b
[#433]: https://github.com/driftsys/dashscene/issues/433
[99db780]: https://github.com/driftsys/dashscene/commit/99db780
[#431]: https://github.com/driftsys/dashscene/issues/431
[94f93eb]: https://github.com/driftsys/dashscene/commit/94f93eb
[#416]: https://github.com/driftsys/dashscene/issues/416
[28f0778]: https://github.com/driftsys/dashscene/commit/28f0778
[#430]: https://github.com/driftsys/dashscene/issues/430
[#345]: https://github.com/driftsys/dashscene/issues/345
[dd197d7]: https://github.com/driftsys/dashscene/commit/dd197d7
[8739932]: https://github.com/driftsys/dashscene/commit/8739932
[#413]: https://github.com/driftsys/dashscene/issues/413
[e59f453]: https://github.com/driftsys/dashscene/commit/e59f453
[#107]: https://github.com/driftsys/dashscene/issues/107
[a0facd0]: https://github.com/driftsys/dashscene/commit/a0facd0
[#400]: https://github.com/driftsys/dashscene/issues/400
[a4ffeb3]: https://github.com/driftsys/dashscene/commit/a4ffeb3
[#401]: https://github.com/driftsys/dashscene/issues/401
[6ef7e73]: https://github.com/driftsys/dashscene/commit/6ef7e73
[#399]: https://github.com/driftsys/dashscene/issues/399
[185d42f]: https://github.com/driftsys/dashscene/commit/185d42f
[#393]: https://github.com/driftsys/dashscene/issues/393
[7836ff9]: https://github.com/driftsys/dashscene/commit/7836ff9
[#344]: https://github.com/driftsys/dashscene/issues/344
[2c6b37f]: https://github.com/driftsys/dashscene/commit/2c6b37f
[3fd9580]: https://github.com/driftsys/dashscene/commit/3fd9580
[779e36f]: https://github.com/driftsys/dashscene/commit/779e36f
[16f4d55]: https://github.com/driftsys/dashscene/commit/16f4d55
[#385]: https://github.com/driftsys/dashscene/issues/385
[b26710b]: https://github.com/driftsys/dashscene/commit/b26710b
[0033227]: https://github.com/driftsys/dashscene/commit/0033227
[#368]: https://github.com/driftsys/dashscene/issues/368
[0c3dfe6]: https://github.com/driftsys/dashscene/commit/0c3dfe6
[#146]: https://github.com/driftsys/dashscene/issues/146
[2491bd4]: https://github.com/driftsys/dashscene/commit/2491bd4
[f23a7ac]: https://github.com/driftsys/dashscene/commit/f23a7ac
[#340]: https://github.com/driftsys/dashscene/issues/340
[f0f69d6]: https://github.com/driftsys/dashscene/commit/f0f69d6
[df8a756]: https://github.com/driftsys/dashscene/commit/df8a756
[4194629]: https://github.com/driftsys/dashscene/commit/4194629
[af20de5]: https://github.com/driftsys/dashscene/commit/af20de5
[a9e1c2e]: https://github.com/driftsys/dashscene/commit/a9e1c2e
[662cfed]: https://github.com/driftsys/dashscene/commit/662cfed
[69538f9]: https://github.com/driftsys/dashscene/commit/69538f9
[ef8ecae]: https://github.com/driftsys/dashscene/commit/ef8ecae
[e7ac9de]: https://github.com/driftsys/dashscene/commit/e7ac9de
[e8f771b]: https://github.com/driftsys/dashscene/commit/e8f771b
[c7e9ba4]: https://github.com/driftsys/dashscene/commit/c7e9ba4
[ba13941]: https://github.com/driftsys/dashscene/commit/ba13941
[#309]: https://github.com/driftsys/dashscene/issues/309
[4af6637]: https://github.com/driftsys/dashscene/commit/4af6637
[#303]: https://github.com/driftsys/dashscene/issues/303
[#304]: https://github.com/driftsys/dashscene/issues/304
[#314]: https://github.com/driftsys/dashscene/issues/314
[125727a]: https://github.com/driftsys/dashscene/commit/125727a
[2962109]: https://github.com/driftsys/dashscene/commit/2962109
[f93bae8]: https://github.com/driftsys/dashscene/commit/f93bae8
[23d23fe]: https://github.com/driftsys/dashscene/commit/23d23fe
[058e5a6]: https://github.com/driftsys/dashscene/commit/058e5a6
[#284]: https://github.com/driftsys/dashscene/issues/284
[b49f2c5]: https://github.com/driftsys/dashscene/commit/b49f2c5
[0b1048e]: https://github.com/driftsys/dashscene/commit/0b1048e
[f237103]: https://github.com/driftsys/dashscene/commit/f237103
[#264]: https://github.com/driftsys/dashscene/issues/264
[000e616]: https://github.com/driftsys/dashscene/commit/000e616
[6e59f06]: https://github.com/driftsys/dashscene/commit/6e59f06
[ea1cb99]: https://github.com/driftsys/dashscene/commit/ea1cb99
[eeddc80]: https://github.com/driftsys/dashscene/commit/eeddc80
[300152b]: https://github.com/driftsys/dashscene/commit/300152b
[52b441e]: https://github.com/driftsys/dashscene/commit/52b441e
[028ad89]: https://github.com/driftsys/dashscene/commit/028ad89
[824ceaa]: https://github.com/driftsys/dashscene/commit/824ceaa
[2c2804e]: https://github.com/driftsys/dashscene/commit/2c2804e
[7b62fc9]: https://github.com/driftsys/dashscene/commit/7b62fc9
[6a009ca]: https://github.com/driftsys/dashscene/commit/6a009ca
[1c93329]: https://github.com/driftsys/dashscene/commit/1c93329
[d08e766]: https://github.com/driftsys/dashscene/commit/d08e766
[c1fb4e7]: https://github.com/driftsys/dashscene/commit/c1fb4e7
[6b5fc77]: https://github.com/driftsys/dashscene/commit/6b5fc77
[75886b8]: https://github.com/driftsys/dashscene/commit/75886b8
[1617af2]: https://github.com/driftsys/dashscene/commit/1617af2
[#224]: https://github.com/driftsys/dashscene/issues/224
[c3a87e3]: https://github.com/driftsys/dashscene/commit/c3a87e3
[c9b547f]: https://github.com/driftsys/dashscene/commit/c9b547f
[f018347]: https://github.com/driftsys/dashscene/commit/f018347
[95b7478]: https://github.com/driftsys/dashscene/commit/95b7478
[1816636]: https://github.com/driftsys/dashscene/commit/1816636
[48b721b]: https://github.com/driftsys/dashscene/commit/48b721b
[3987ce2]: https://github.com/driftsys/dashscene/commit/3987ce2
[1e3e850]: https://github.com/driftsys/dashscene/commit/1e3e850
[9412e7a]: https://github.com/driftsys/dashscene/commit/9412e7a
[#30]: https://github.com/driftsys/dashscene/issues/30
[22c8602]: https://github.com/driftsys/dashscene/commit/22c8602
[dedcdd4]: https://github.com/driftsys/dashscene/commit/dedcdd4
[65beda7]: https://github.com/driftsys/dashscene/commit/65beda7
[7a075c7]: https://github.com/driftsys/dashscene/commit/7a075c7
[c6ae730]: https://github.com/driftsys/dashscene/commit/c6ae730
[f3d8b31]: https://github.com/driftsys/dashscene/commit/f3d8b31
[#20]: https://github.com/driftsys/dashscene/issues/20
[c91faa2]: https://github.com/driftsys/dashscene/commit/c91faa2
[#165]: https://github.com/driftsys/dashscene/issues/165
[7f668aa]: https://github.com/driftsys/dashscene/commit/7f668aa
[#163]: https://github.com/driftsys/dashscene/issues/163
[95c9d6f]: https://github.com/driftsys/dashscene/commit/95c9d6f
[#29]: https://github.com/driftsys/dashscene/issues/29
[2fb98de]: https://github.com/driftsys/dashscene/commit/2fb98de
[c05ab28]: https://github.com/driftsys/dashscene/commit/c05ab28
[ce387aa]: https://github.com/driftsys/dashscene/commit/ce387aa
[1ecf11b]: https://github.com/driftsys/dashscene/commit/1ecf11b
[dc201bf]: https://github.com/driftsys/dashscene/commit/dc201bf
[8ade679]: https://github.com/driftsys/dashscene/commit/8ade679
[f881265]: https://github.com/driftsys/dashscene/commit/f881265
[#130]: https://github.com/driftsys/dashscene/issues/130
[#131]: https://github.com/driftsys/dashscene/issues/131
[9d355bf]: https://github.com/driftsys/dashscene/commit/9d355bf
[#97]: https://github.com/driftsys/dashscene/issues/97
[184691b]: https://github.com/driftsys/dashscene/commit/184691b
[#15]: https://github.com/driftsys/dashscene/issues/15
[#63]: https://github.com/driftsys/dashscene/issues/63
[#100]: https://github.com/driftsys/dashscene/issues/100
[8986e91]: https://github.com/driftsys/dashscene/commit/8986e91
[459514e]: https://github.com/driftsys/dashscene/commit/459514e
[cd991a9]: https://github.com/driftsys/dashscene/commit/cd991a9
[8b3c683]: https://github.com/driftsys/dashscene/commit/8b3c683
[9f7bb7f]: https://github.com/driftsys/dashscene/commit/9f7bb7f
[25d36e8]: https://github.com/driftsys/dashscene/commit/25d36e8
[2d2ff76]: https://github.com/driftsys/dashscene/commit/2d2ff76
[03577fe]: https://github.com/driftsys/dashscene/commit/03577fe
[2c03dbd]: https://github.com/driftsys/dashscene/commit/2c03dbd
[3d1eae3]: https://github.com/driftsys/dashscene/commit/3d1eae3
[b6d6813]: https://github.com/driftsys/dashscene/commit/b6d6813
[060f163]: https://github.com/driftsys/dashscene/commit/060f163
[0834a8b]: https://github.com/driftsys/dashscene/commit/0834a8b
[a922a17]: https://github.com/driftsys/dashscene/commit/a922a17
[477308e]: https://github.com/driftsys/dashscene/commit/477308e
[96e84be]: https://github.com/driftsys/dashscene/commit/96e84be
[cef584a]: https://github.com/driftsys/dashscene/commit/cef584a
[6bd5c65]: https://github.com/driftsys/dashscene/commit/6bd5c65
[eb7b299]: https://github.com/driftsys/dashscene/commit/eb7b299
[29823dd]: https://github.com/driftsys/dashscene/commit/29823dd
[4d6591c]: https://github.com/driftsys/dashscene/commit/4d6591c
[187649c]: https://github.com/driftsys/dashscene/commit/187649c
[4bb8025]: https://github.com/driftsys/dashscene/commit/4bb8025
[1716bb0]: https://github.com/driftsys/dashscene/commit/1716bb0
[f19da60]: https://github.com/driftsys/dashscene/commit/f19da60
[477d5a4]: https://github.com/driftsys/dashscene/commit/477d5a4
[47ebccd]: https://github.com/driftsys/dashscene/commit/47ebccd
[9ed0e0a]: https://github.com/driftsys/dashscene/commit/9ed0e0a
[84f5c60]: https://github.com/driftsys/dashscene/commit/84f5c60
[99fb8a1]: https://github.com/driftsys/dashscene/commit/99fb8a1
[bf50832]: https://github.com/driftsys/dashscene/commit/bf50832
[9c4e352]: https://github.com/driftsys/dashscene/commit/9c4e352
[08475dc]: https://github.com/driftsys/dashscene/commit/08475dc
[9d42490]: https://github.com/driftsys/dashscene/commit/9d42490
[ae3f60c]: https://github.com/driftsys/dashscene/commit/ae3f60c
[aefe5a7]: https://github.com/driftsys/dashscene/commit/aefe5a7
[245e7b0]: https://github.com/driftsys/dashscene/commit/245e7b0
[5099d1c]: https://github.com/driftsys/dashscene/commit/5099d1c
[097554f]: https://github.com/driftsys/dashscene/commit/097554f
