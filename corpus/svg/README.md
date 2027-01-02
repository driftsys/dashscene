# SVG test corpora

Three sets of SVG files for the SVG import census (story #1243, Refs #774, Refs
#848). Nothing imports them yet.

**No file of these sets is committed.** `manifest.json` pins each archive, and
`fetch.py` downloads, verifies, unpacks and counts them:

```sh
just svg-corpora
```

The output is `target/svg-corpora/`, about 100 MB with the downloaded archives.
The recipe needs the network, `curl` and `python3`, and no gate runs it.
`just harness-tests` runs `fetch-test.sh`, which tests the script without the
network.

## What each set is for

| set               | use                                                |
| ----------------- | -------------------------------------------------- |
| W3C SVG 1.1 suite | Refusal by name: much of it is outside the profile |
| resvg tests       | Fidelity: each test checks one issue               |
| Four icon sets    | The content the importer is expected to receive    |

## Pins and counts

The URL, size and SHA-256 of each archive are in `manifest.json`.

| archive           | version                   | SVG files counted                      |
| ----------------- | ------------------------- | -------------------------------------- |
| `w3c-svg11`       | 2011-08-16                | 525 in `svg/` (and 544 PNGs in `png/`) |
| `resvg-0.50.0`    | v0.50.0, commit `5bdbae6` | 1780 in `crates/resvg/tests/tests/`    |
| `lucide-static`   | 1.30.0                    | 2022 in `package/icons/`               |
| `bootstrap-icons` | 1.13.1                    | 2078 in `package/icons/`               |
| `heroicons`       | 2.2.0                     | 1288 in `package/16`, `20` and `24`    |
| `feather-icons`   | 4.29.2                    | 287 in `package/dist/icons/`           |

The icon directories do not include the sprite sheets and the SVG font files
that some packages also carry.

The resvg tests are in [linebender/resvg](https://github.com/linebender/resvg)
under `crates/resvg/tests`. The separate repository
`linebender/resvg-test-suite` is not archived, and its last push was on
2024-10-29. Story #848 adds `usvg` 0.50, and the pin follows it: v0.50.0.
The archive is the release asset `resvg-0.50.0.tar.xz`, an uploaded file, whose
`crates/resvg/tests` is the same as that of the tagged commit.

## Licences

| set               | licence                            | source                |
| ----------------- | ---------------------------------- | --------------------- |
| W3C suite         | W3C Document License               | [SVG WG wiki][wiki]   |
| resvg tests       | Apache-2.0 OR MIT, fonts apart     | [resvg README][resvg] |
| `lucide-static`   | ISC, and MIT for the Feather icons | `package/LICENSE`     |
| `bootstrap-icons` | MIT                                | `package/LICENSE`     |
| `heroicons`       | MIT                                | `package/LICENSE`     |
| `feather-icons`   | MIT                                | `package/LICENSE`     |

[wiki]: https://www.w3.org/Graphics/SVG/WG/wiki/Test_Suite_Overview
[resvg]: https://github.com/linebender/resvg/blob/v0.50.0/README.md#license

**The W3C files must not be committed.** The wiki says the tests' "copyright and
test suite distribution are governed by the W3C Document License and the W3C
Member agreement". The [Document License][doc] says "No right to create
modifications or derivatives of W3C documents is granted pursuant to this
license", with an exception for implementing a specification that this
repository does not rely on. W3C also offers some test suites under a BSD
licence, and this ruling does not rely on it. `resources/testharness.js` names
that licence in its header, which covers that file; no test file names it. The
[policy page][policy] says the policy does not affect existing suites until they
are modified to include it.

[doc]: https://www.w3.org/copyright/document-license-2023/
[policy]: https://www.w3.org/copyright/test-suites-licenses/

The other sets allow redistribution with their notices. They are fetched too, so
that one method serves every set and the repository does not carry about 7,500
third-party SVG files and their reference images. The fonts under the resvg
`tests/fonts/` have their own licences. The directory holds licence files by
font family, and none is named for `NotoColorEmojiCOLR.subset.ttf`.

## Counts against the design capture

The script prints figures beside those of
`docs/wip/2026-08-09-svg-as-a-second-producer.md`. `manifest.json` holds these
in the top-level `capture` object (W3C categories and icon elements), and in
each archive's `counts[].capture` (file counts) and `capture_stroked`. A
difference from them is printed and does not fail the run. A difference from a
pinned file count (`counts[].expected`) fails it.

- **resvg: 1780, against "roughly 1600".** The capture names the separate
  repository, whose `main` holds 1679 SVG files under `tests/`. The pinned tag
  holds 1780.
- **W3C categories, icon elements and stroked icons: no difference.** The script
  applies the capture's classifier and its two textual tests, `<name` for an
  element and `fill="none"` for a stroked icon.

Three statements about the W3C archive that the script does not check:

- `svg/` also holds `conform-viewers-01-t.svgz`, which is not counted.
- 536 of the 544 PNGs are 480 x 360 RGBA. The capture says that all are.
- The SVG WG wiki says the release has 445 tests. The archive holds 525 SVG
  files.
