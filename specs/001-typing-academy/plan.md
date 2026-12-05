# Implementation plan

## Context and constitution check
Elm 0.19.1 browser application with static HTML/CSS and small JavaScript ports for localStorage, keyboard timestamps, focus interruption and optional synthesized feedback tones. Match `../tick-tock-trivia/master` infrastructure: the same NixOS 25.11 lock, flake-parts, modular `perSystem/`, treefmt, `just`, source assets in `src/` and offline Elm dependencies. The optional NixOS module hosts the static package through Nginx. No application backend is needed for local profiles, so Rust backend/toolchain inputs are omitted.

The initial master worktree has no base commit. Select 001 artifacts with `SPECIFY_FEATURE`; do not manufacture a commit or numbered branch. All constitution principles are satisfied.

## Structure
- `src/Main.elm`: mission hub, settings, lesson session, activity scenes, results and persistence ports.
- `src/Curriculum.elm`: 16 ordered lessons, actual instructional stage boundaries, hand-specific activity words and original content constrained to cumulative keys.
- `src/Session.elm`: pure input/timing/scoring.
- `src/Profile.elm`: versioned persistence codecs, settings and completion gates.
- `src/index.html`, `src/style.css`, `src/bridge.js`: shell, visual system and browser integration.
- `tests/RulesTest.elm`, `tests/browser.mjs`: rule tests and integrated browser workflow.
- `flake.nix`, `perSystem/`, `flake/nixosModules/`: reproducible build, dev shell, formatting and optional hosting.
- `elm-packages.nix`, `registry.dat`: pinned archives and registry for sandboxed builds. The registry includes test dependencies absent from the reference project's minimal snapshot.

## Model and behavior
A profile stores identity, speed/accuracy goals, sound preference, completed stage keys and best WPM. The active session stores the prompt, cursor, correct/wrong attempts, per-key errors, active elapsed milliseconds and pause/completion state. A result displays the session's accuracy, WPM, active time and weak keys. Detailed attempt history is not persisted. The next unmastered lesson is selected after reload.

The clock starts with the first printable attempt. Blur/visibility changes pause the session; timing restarts with the first character after Resume. Scores use a one-second minimum duration. Wrong attempts retain the cursor and remain in the accuracy denominator. Instruction unlocks practice, all five activities unlock the challenge, and passing both goals unlocks the next lesson.

## Activity design
A shared typing engine drives five original visual objectives. Bubble Pop alternates hand-exclusive words; Treasure Dig removes layers; Happy Delivery advances along a delivery route; Happy Mail counts transmitted characters; Rainbow Lights lights connection nodes and includes Shift/symbol practice where learned. Practice completion is forgiving; mastery is assessed in the final challenge. Instruction contains warm-up, new-key drills and word practice. Every challenge includes every newly introduced key. Challenge keyboard hints are hidden.

## Validation
Elm tests cover incorrect input, repeats/modifiers, completion, scoring, pause accounting, gates, serialization and curriculum constraints. Browser checks use physical key events across instruction, activities, failed/passed challenges, separate accuracy/speed gates, pause/resume, Shift/symbols, profiles, settings, reload, blocked/corrupt storage and phone-width layout. Nix builds the optimized static site offline; flake checks verify the package and formatting. NixOS module configuration is evaluated independently. See validation.md for actual outcomes and scope limits.

## Grades 1–4 presentation revision
Retain the Elm state machine, session engine and persistence schema. Rebuild the hub with a prominent next-activity action, compact level trail and colorful illustrated activity cards. Add original robot mascot artwork under `src/assets/`, bundle it in the offline Nix site and use CSS/SVG-native scenery for interactive game feedback. Replace adult terminology with short child-friendly copy, increase text/control sizes and create cheerful success states. Update browser selectors for intentional copy changes and verify the full learning loop, desktop/phone layouts, contrast-oriented type sizing and packaged asset loading.
