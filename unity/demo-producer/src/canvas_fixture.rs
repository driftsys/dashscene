//! The scene that drives the paths of the Canvas baseline that no showcase
//! scene and no committed document reaches.
//!
//! `just unity-demo <version> compare` judges it beside the showcase scenes,
//! and nothing else shows it: [`CANVAS_FIXTURE`] is past
//! `ds_demo_scene_count`, so no host lists it.
//!
//! It is built at 640x480 whatever the drawable is, so its picture holds every
//! node at both judged extents. Its text has the colour of what is under it,
//! because the painter and the Canvas typeset differently: the strings are
//! compared and the clips are counted, and the picture does not change. Its
//! [`step`] changes colours, positions and
//! sizes in later commits, which a document cannot do: the baseline treats an
//! element's first change and the ones after it differently.

use std::sync::OnceLock;

use dashlang::{LiveScene, Node, Scene, node};
use dashpaint::{GradientKind, Stroke, StrokeAlign};
use dashscene_core::{
    Arena, Channel, Easing, PropTransition, TransitionSpec, VariantMember, VariantSetId,
    VariantTransition, VariantValue,
};
use showcase::resources::LATIN_FAMILY;
use showcase::vocabulary::{Painting, gradient, palette, text_style};
use showcase::{Showcase, resources};

/// The index `ds_demo_build` takes for this scene.
pub const CANVAS_FIXTURE: u32 = 1000;

pub static FIXTURE: Showcase = Showcase {
    name: "canvas fixture",
    summary: "what clip boxes cut, and what changes after the first commit",
    build,
    pulse,
    signal: "",
    action: Some(step),
};

/// The set [`step`] switches. A `VariantSetId` is an index in declaration
/// order, so the first build's addresses every later one.
static STEPS: OnceLock<VariantSetId> = OnceLock::new();
const MEMBERS: usize = 3;

/// Which of three strings each text of the fixture shows.
const WORDS: &str = "fixture.words";

/// The first string at pulse 0, which the host sends when it shows a scene, the
/// second on an odd pulse and the third on an even one. So the two pulses that a
/// judged run stops at, the first and the fourth, show the other two.
fn pulse(live: &mut LiveScene, index: u64) {
    if let Some(words) = live.signal_named(WORDS) {
        let state = match index {
            0 => 0.0,
            _ if index % 2 == 1 => 1.0,
            _ => 2.0,
        };
        live.set(words, state);
    }
}

/// A clipping container that draws nothing itself.
fn clip(name: &str, x: f32, y: f32, w: f32, h: f32, radius: f32) -> Node {
    node(name).at(x, y).size(w, h).corners(radius).clip(true)
}

fn stroke(width: f32, align: StrokeAlign) -> Stroke {
    Stroke {
        width,
        align,
        color: palette::NEAR_WHITE,
    }
}

fn build(arena: &mut Arena, _width: u32, _height: u32) -> LiveScene {
    let at = |name: &str, x: f32, y: f32, w: f32, h: f32| node(name).at(x, y).size(w, h);
    let kind = |name: &str, kind, x: f32| {
        clip(&format!("{name}-clip"), x, 144.0, 80.0, 80.0, 20.0).child(
            at(name, -10.0, -10.0, 100.0, 100.0).fill_with(gradient(
                kind,
                palette::AMBER,
                palette::VIOLET,
            )),
        )
    };

    let mut scene = Scene::new();
    let words = scene.signal_named(WORDS, 0.0);
    let text = |name: &str, x: f32, y: f32, strings: [&'static str; MEMBERS]| {
        node(name)
            .at(x, y)
            .size(130.0, 14.0)
            .text_style(text_style(LATIN_FAMILY, 10.0, 400, palette::NAVY))
            .bind_text(words.map(move |value| strings[value as usize].to_owned()))
    };

    let root = node("fixture")
        .size(640.0, 480.0)
        .fill(palette::NAVY)
        // Straight edges, and two siblings under one box.
        .child(
            clip("rect-clip", 16.0, 16.0, 112.0, 96.0, 0.0)
                .child(at("rect-a", -10.0, -10.0, 60.0, 60.0).fill(palette::CRIMSON))
                .child(at("rect-b", 40.0, 40.0, 100.0, 80.0).fill(palette::SKY)),
        )
        // A rounded box over solids, which are not baked per node.
        .child(
            clip("round-clip", 144.0, 16.0, 112.0, 96.0, 28.0)
                .child(at("round-a", 0.0, 0.0, 56.0, 96.0).fill(palette::AMBER))
                .child(at("round-b", 60.0, 0.0, 52.0, 96.0).fill(palette::MOSS)),
        )
        // The inner box is inside the outer one.
        .child(
            clip("cover-outer", 272.0, 16.0, 112.0, 96.0, 0.0).child(
                clip("cover-inner", 12.0, 12.0, 88.0, 72.0, 20.0)
                    .child(at("cover", 0.0, 0.0, 130.0, 100.0).fill(palette::VIOLET)),
            ),
        )
        // Each box cuts an edge that the other does not.
        .child(
            clip("cross-outer", 400.0, 16.0, 112.0, 96.0, 0.0).child(
                clip("cross-inner", 56.0, 48.0, 100.0, 80.0, 0.0)
                    .child(at("cross", -20.0, -20.0, 150.0, 130.0).fill(palette::TEAL)),
            ),
        )
        // A radius larger than the box: 20 once it is clamped, which leaves this
        // child uncut.
        .child(
            clip("pill-clip", 528.0, 16.0, 96.0, 40.0, 999.0)
                .child(at("pill", 20.0, 0.0, 56.0, 40.0).fill(palette::CRIMSON)),
        )
        // The box cuts it because it is turned, and would not otherwise.
        .child(
            clip("turned-clip", 16.0, 144.0, 96.0, 80.0, 16.0).child(
                at("turned", 4.0, 10.0, 88.0, 60.0)
                    .rotation(0.4, (44.0, 30.0))
                    .fill(palette::SKY),
            ),
        )
        .child(
            clip("turned-free-clip", 128.0, 144.0, 96.0, 80.0, 0.0).child(
                at("turned-free", 28.0, 25.0, 40.0, 30.0)
                    .rotation(0.4, (20.0, 15.0))
                    .fill(palette::MOSS),
            ),
        )
        .child(kind("linear", GradientKind::Linear, 240.0))
        .child(kind("radial", GradientKind::Radial, 336.0))
        .child(kind("angular", GradientKind::Angular, 432.0))
        .child(kind("diamond", GradientKind::Diamond, 528.0))
        // A gradient with a stroke, which is not baked at its clipped shape.
        .child(
            clip("stroked-clip", 16.0, 240.0, 96.0, 80.0, 24.0).child(
                at("stroked", -8.0, 10.0, 90.0, 90.0)
                    .fill_with(gradient(
                        GradientKind::Linear,
                        palette::TEAL,
                        palette::CRIMSON,
                    ))
                    .stroke(stroke(6.0, StrokeAlign::Inside)),
            ),
        )
        // Wholly outside the box that clips it, so neither draws, until the solid
        // moves into the box.
        .child(
            clip("outside-clip", 128.0, 240.0, 96.0, 80.0, 0.0)
                .child(at("outside", 110.0, 0.0, 40.0, 40.0).fill_with(gradient(
                    GradientKind::Linear,
                    palette::AMBER,
                    palette::SKY,
                )))
                .child(at("outside-solid", 110.0, 44.0, 40.0, 30.0).fill(palette::AMBER)),
        )
        .child(
            at("recoloured", 304.0, 240.0, 80.0, 80.0)
                .fill(palette::CRIMSON)
                .stroke(stroke(8.0, StrokeAlign::Inside)),
        )
        .child(
            at("hidden", 400.0, 240.0, 80.0, 80.0)
                .fill(palette::MOSS)
                .corners(12.0)
                .stroke(stroke(4.0, StrokeAlign::Center)),
        )
        .child(clip("outline-clip", 496.0, 240.0, 128.0, 80.0, 0.0).child(
            at("outline", 20.0, 10.0, 140.0, 100.0).stroke(stroke(10.0, StrokeAlign::Inside)),
        ))
        // The box moves and narrows over two siblings.
        .child(
            clip("moving-clip", 16.0, 336.0, 120.0, 100.0, 24.0)
                .child(at("moving-a", 0.0, 0.0, 60.0, 140.0).fill(palette::AMBER))
                .child(at("moving-b", 60.0, 0.0, 90.0, 140.0).fill(palette::VIOLET)),
        )
        // The gradient moves under the box.
        .child(
            clip("drifting-clip", 216.0, 336.0, 112.0, 100.0, 20.0).child(
                at("drifting", -10.0, -10.0, 100.0, 90.0).fill_with(gradient(
                    GradientKind::Radial,
                    palette::SKY,
                    palette::CRIMSON,
                )),
            ),
        )
        // The gradient and the box move together.
        .child(clip("riding-clip", 344.0, 336.0, 100.0, 100.0, 50.0).child(
            at("riding", -20.0, -20.0, 140.0, 140.0).fill_with(gradient(
                GradientKind::Angular,
                palette::MOSS,
                palette::AMBER,
            )),
        ))
        // Three siblings that overlap, and the middle one stops being cut.
        .child(
            clip("leaving-clip", 496.0, 336.0, 128.0, 100.0, 0.0)
                .child(at("leaving-a", 0.0, 0.0, 60.0, 120.0).fill(palette::TEAL))
                .child(at("leaving-b", 35.0, 10.0, 60.0, 120.0).fill(palette::CRIMSON))
                .child(at("leaving-c", 70.0, 20.0, 80.0, 120.0).fill(palette::SKY)),
        )
        // The outer box narrows until it cuts the first sibling and not the
        // second, which the inner box cuts alone all the time.
        .child(
            clip("parting-outer", 16.0, 446.0, 120.0, 28.0, 0.0).child(
                clip("parting-inner", 8.0, 4.0, 90.0, 20.0, 0.0)
                    .child(at("parting-a", 0.0, -4.0, 90.0, 20.0).fill(palette::MOSS))
                    .child(at("parting-b", 0.0, 10.0, 40.0, 20.0).fill(palette::AMBER)),
            ),
        )
        // The outer box cuts the right edge and the inner one the others.
        .child(
            clip("nest-outer", 152.0, 446.0, 60.0, 28.0, 0.0).child(
                clip("nest-inner", 10.0, 2.0, 80.0, 24.0, 10.0)
                    .child(at("nest", -6.0, -6.0, 100.0, 40.0).fill(palette::SKY)),
            ),
        )
        // The first of two siblings that overlap stops being cut.
        .child(
            clip("lead-clip", 256.0, 446.0, 80.0, 28.0, 0.0)
                .child(at("lead-a", 0.0, 4.0, 50.0, 40.0).fill(palette::CRIMSON))
                .child(at("lead-b", 30.0, 10.0, 70.0, 40.0).fill(palette::TEAL)),
        )
        // The only node under its box stops being cut.
        .child(
            clip("freed-clip", 352.0, 446.0, 60.0, 28.0, 0.0)
                .child(at("freed", 4.0, 4.0, 52.0, 40.0).fill(palette::VIOLET)),
        )
        // Corner radii larger than the node.
        .child(
            at("capsule", 428.0, 450.0, 60.0, 20.0)
                .corners(20.0)
                .fill(palette::AMBER),
        )
        // A string that its box cuts only once it has changed.
        .child(
            clip("words-clip", 500.0, 444.0, 40.0, 14.0, 0.0).child(text(
                "words-cut",
                0.0,
                0.0,
                ["on", "longer than its box", "on"],
            )),
        )
        // No string at load, none after the first change, and equal glyphs in
        // another arrangement.
        .child(text("words-late", 500.0, 460.0, ["", "late", "later"]))
        .child(text("words-gone", 560.0, 460.0, ["gone", "", "gone"]))
        .child(text("words-broken", 600.0, 444.0, ["AB", "A\nB", "AB"]));

    scene.roots([root]);
    let live = scene.build_live(arena, Box::new(resources::solver()));
    let set = declare_steps(arena);
    let _ = STEPS.set(set);
    live
}

/// Three states. The judged run steps through 1, 2, 0 and 1.
fn declare_steps(arena: &mut Arena) -> VariantSetId {
    let mut painting = Painting::open(arena);
    // A tween moves one node's committed rect and not its children's, so what
    // moves with its clip box has a track of its own.
    let moved = [
        ("moving-clip", Channel::X, [16.0, 60.0, 36.0]),
        ("moving-clip", Channel::Width, [120.0, 96.0, 108.0]),
        ("moving-a", Channel::X, [0.0; MEMBERS]),
        ("moving-b", Channel::X, [60.0; MEMBERS]),
        ("drifting", Channel::X, [-10.0, 30.0, 10.0]),
        ("riding-clip", Channel::X, [344.0, 380.0, 360.0]),
        ("riding", Channel::X, [-20.0; MEMBERS]),
        ("leaving-b", Channel::Height, [120.0, 60.0, 90.0]),
        ("parting-outer", Channel::Width, [120.0, 60.0, 90.0]),
        ("outside-solid", Channel::X, [110.0, 40.0, 110.0]),
        ("lead-a", Channel::Height, [40.0, 20.0, 30.0]),
        ("freed", Channel::Height, [40.0, 20.0, 40.0]),
    ]
    .map(|(name, channel, to)| (painting.node(name), channel, to));
    let recoloured = painting.node("recoloured");
    let hidden = painting.node("hidden");

    let members = (0..MEMBERS)
        .map(|m| {
            let mut overrides: Vec<_> = moved
                .iter()
                .map(|&(id, channel, to)| {
                    let value = match channel {
                        Channel::X => VariantValue::X(to[m]),
                        Channel::Width => VariantValue::Width(to[m]),
                        _ => VariantValue::Height(to[m]),
                    };
                    (id, value)
                })
                .collect();
            overrides.push((hidden, VariantValue::Visible(m != 2)));
            if m > 0 {
                overrides.push((recoloured, VariantValue::Fill(palette::SKY)));
            }
            VariantMember {
                name: None,
                overrides,
            }
        })
        .collect();
    let set = painting.add_variant_set(members);
    painting.commit(&mut resources::solver());

    // The moves take several frames each.
    let mut txn = arena.open();
    for member in 0..MEMBERS {
        let tracks = moved
            .iter()
            .map(|&(id, channel, _)| PropTransition {
                node: id,
                channel,
                spec: TransitionSpec::Tween {
                    duration: 0.4,
                    easing: Easing::Linear,
                },
            })
            .collect();
        txn.set_variant_transition(
            set,
            member,
            VariantTransition {
                tracks,
                stagger: 0.0,
            },
        );
    }
    txn.commit_with(&mut resources::solver());
    set
}

/// Switches to the next state. Stages, as `layout::switch_variant` does; the
/// next tick commits.
fn step(_live: &mut LiveScene, arena: &mut Arena) {
    let set = *STEPS.get().expect("a build declared the set");
    let next = (arena.active_variant(set) + 1) % MEMBERS;
    arena.open().set_variant(set, next);
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Each node that a step moves, resizes or hides, at rest in each state.
    #[test]
    fn a_step_moves_each_node_to_where_its_state_has_it() {
        let mut arena = Arena::new();
        let mut live = build(&mut arena, 640, 480);
        let ids = showcase::vocabulary::nodes_by_name(&arena);

        // Name, then x, width and height in each state.
        let states = [
            (
                "moving-clip",
                [
                    (16.0, 120.0, 100.0),
                    (60.0, 96.0, 100.0),
                    (36.0, 108.0, 100.0),
                ],
            ),
            (
                "moving-a",
                [
                    (16.0, 60.0, 140.0),
                    (60.0, 60.0, 140.0),
                    (36.0, 60.0, 140.0),
                ],
            ),
            (
                "moving-b",
                [
                    (76.0, 90.0, 140.0),
                    (120.0, 90.0, 140.0),
                    (96.0, 90.0, 140.0),
                ],
            ),
            (
                "drifting",
                [
                    (206.0, 100.0, 90.0),
                    (246.0, 100.0, 90.0),
                    (226.0, 100.0, 90.0),
                ],
            ),
            (
                "riding-clip",
                [
                    (344.0, 100.0, 100.0),
                    (380.0, 100.0, 100.0),
                    (360.0, 100.0, 100.0),
                ],
            ),
            (
                "riding",
                [
                    (324.0, 140.0, 140.0),
                    (360.0, 140.0, 140.0),
                    (340.0, 140.0, 140.0),
                ],
            ),
            (
                "leaving-b",
                [
                    (531.0, 60.0, 120.0),
                    (531.0, 60.0, 60.0),
                    (531.0, 60.0, 90.0),
                ],
            ),
            (
                "parting-outer",
                [(16.0, 120.0, 28.0), (16.0, 60.0, 28.0), (16.0, 90.0, 28.0)],
            ),
            (
                "outside-solid",
                [
                    (238.0, 40.0, 30.0),
                    (168.0, 40.0, 30.0),
                    (238.0, 40.0, 30.0),
                ],
            ),
            (
                "lead-a",
                [
                    (256.0, 50.0, 40.0),
                    (256.0, 50.0, 20.0),
                    (256.0, 50.0, 30.0),
                ],
            ),
            (
                "freed",
                [
                    (356.0, 52.0, 40.0),
                    (356.0, 52.0, 20.0),
                    (356.0, 52.0, 40.0),
                ],
            ),
        ];
        for state in 0..MEMBERS {
            if state > 0 {
                step(&mut live, &mut arena);
            }
            for _ in 0..60 {
                live.tick(1.0 / 60.0, &mut arena);
            }
            let frame = arena.committed();
            let rect = |name: &str| {
                let row = frame.rect_index_of(ids[name]).expect(name);
                frame.rects()[row as usize]
            };
            for (name, at) in &states {
                let (now, (x, w, h)) = (rect(name), at[state]);
                assert!(
                    (now.x - x).abs() + (now.w - w).abs() + (now.h - h).abs() < 0.01,
                    "{name} in state {state}: x {} w {} h {}, not {x} {w} {h}",
                    now.x,
                    now.w,
                    now.h
                );
            }
            // A hidden node keeps its row and has no size.
            assert_eq!(rect("hidden").w > 0.0, state != 2, "state {state}");
        }
    }

    /// What each text shows at rest and at the two pulses a judged run stops at.
    #[test]
    fn a_pulse_changes_each_string() {
        let mut arena = Arena::new();
        let mut live = build(&mut arena, 640, 480);
        let ids = showcase::vocabulary::nodes_by_name(&arena);
        let mut broken = Vec::new();
        for (pulses, words) in [
            (0, ["on", "", "gone", "AB"]),
            (1, ["longer than its box", "late", "", "A\nB"]),
            (4, ["on", "later", "gone", "AB"]),
        ] {
            pulse(&mut live, pulses);
            live.tick(1.0 / 60.0, &mut arena);
            let names = ["words-cut", "words-late", "words-gone", "words-broken"];
            for (name, word) in names.into_iter().zip(words) {
                assert_eq!(
                    arena.text(ids[name]).unwrap_or_default(),
                    word,
                    "{name} after {pulses} pulse(s)"
                );
            }

            let frame = arena.committed();
            let row = frame.rect_index_of(ids["words-broken"]).expect("a rect");
            let glyphs: Vec<_> = frame
                .glyphs()
                .runs()
                .iter()
                .filter(|run| run.rect == row)
                .flat_map(|run| frame.glyphs().quads(run))
                .copied()
                .collect();
            broken.push(glyphs);
        }

        // The line break moves a glyph and changes no id.
        let ids_of =
            |glyphs: &[dashpaint::GlyphQuad]| glyphs.iter().map(|g| g.glyph_id).collect::<Vec<_>>();
        let drop = |glyphs: &[dashpaint::GlyphQuad]| glyphs[1].y - glyphs[0].y;
        assert_eq!(ids_of(&broken[0]).len(), 2);
        assert_eq!(ids_of(&broken[0]), ids_of(&broken[1]));
        assert!(drop(&broken[0]).abs() < 0.01 && drop(&broken[1]) > 5.0);
    }
}
