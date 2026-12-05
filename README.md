# Typetastic

An Elm typing adventure for grades 1–4, inspired by Type to Learn 4’s learning loop. Pip, a friendly robot, helps children learn new keys, play five colorful games and finish a Star Challenge to unlock the next level.

## Run

```sh
cd /home/sam/work/ncs/typetastic/master
nix develop -c just dev
# http://localhost:8000
```

A physical US QWERTY keyboard is expected. Elm Live rebuilds when Elm sources change. For a simple server without live rebuilding, use `nix develop -c just serve`. The application has no runtime npm dependencies.

```sh
nix develop -c just check
nix develop -c just browser-test
nix build
nix flake check
```

`just check` builds optimized Elm, runs rule tests, validates JavaScript syntax and checks formatting. `just browser-test` exercises the learning loop in Chromium and saves screenshots under ignored `test-results/`. Use `nix fmt` to format Elm, Nix, CSS, JavaScript and manifests.

`nix build` produces a static site in `result/`; deploy its contents to any static host. The package builds offline using `elm-packages.nix` and `registry.dat`. The development shell may download Elm dependencies on its first build. Like Tick Tock Trivia, this flake currently targets `x86_64-linux`.

## Play

Sixteen levels introduce F/J, the home row, the remaining letters, capitals, numbers and punctuation. Each includes:

1. Guided warm-up, new-key drills and word practice with finger guidance.
2. **Bubble Pop**: pop bubbles while alternating left and right hands.
3. **Treasure Dig**: reveal a crystal through accurate typing.
4. **Happy Delivery**: deliver data along a flight route.
5. **Happy Mail**: transcribe a message.
6. **Rainbow Lights**: light up a rainbow, including Shift practice once introduced.
7. A final challenge without keyboard hints.

Instruction unlocks the five activities. Completing them unlocks the final challenge. Meet both configured speed and accuracy goals to unlock the next mission. Practice rewards completion; the final challenge assesses mastery. Every challenge includes all newly introduced keys, and all prompts use only keys taught so far.

Wrong characters count as mistakes and require retrying the expected character. Backspace cannot erase errors. Held-key repeats, shortcuts and paste cannot complete prompts. Escape pauses an attempt; changing tabs or losing focus also pauses. Resume and type the next character to restart the clock. Leaving an attempt discards that attempt.

Practice emphasizes the current level’s new keys: three focused words or key groups for each review group. Early levels use varied combinations of learned keys until enough real words are available. Bubble Pop alternates hands, practicing new keys on each hand that has them and reviewing learned keys on the other.

WPM = correct characters ÷ 5 ÷ active minutes, with a one-second minimum denominator. Accuracy = correct attempts ÷ all printable attempts. Scores are rounded to whole numbers. Default challenge goals are 8 WPM and 85% accuracy. Completed missions stay completed when goals change.

Create local profiles and adjust goals or sound in Settings. Progress stays in this browser/device under `typetastic.v1` in localStorage. Clearing site data removes it. Invalid or unavailable storage falls back to session-only play with a visible status.

Pip’s original artwork and its generation prompt are in `src/assets/`. The interface uses large type, illustrated games, a compact level trail and a prominent next-step Play button.

## Structure

The repository uses `.bare/`, a parent `.git` pointer and sibling worktrees. The default worktree is `master/`; future features belong in numbered sibling worktrees.

The build follows `../tick-tock-trivia/master`: NixOS 25.11 at the same locked revision, flake-parts, treefmt, `perSystem/`, offline Elm dependencies, source assets in `src/` and `just` recipes. Typetastic is a local browser game, so it does not require Tick Tock Trivia’s Rust backend or its Rust toolchain inputs.

- `src/Main.elm`: application state, mission hub, activity scenes and settings.
- `src/Curriculum.elm`: cumulative keys, original prompts, instruction stages and finger guidance.
- `src/Session.elm`: input, active timing, scoring and error tracking.
- `src/Profile.elm`: mastery gates, local profiles and versioned persistence.
- `src/index.html`, `src/style.css`, `src/bridge.js`: static shell and browser ports.
- `perSystem/`: Nix build, development shell and formatting.
- `flake/nixosModules/typetastic.nix`: optional Nginx hosting module.
- `tests/`: Elm rules and Chromium integration checks.
- `specs/001-typing-academy/`: specification, plan, tasks and validation.

For NixOS hosting, import `inputs.typetastic.nixosModules.default` and configure:

```nix
services.typetastic = {
  enable = true;
  hostName = "typing.example.org";
};
```

This serves the static game through Nginx. Configure TLS and network access in your host configuration.

## Scope

The learning loop follows the publisher’s [Type to Learn level overview](https://www.typetolearn.app/knowledge-base/overview-of-a-level/), with original names, prompts and visuals. This release includes guided instruction, five visual practice activities, challenge gates and local profiles. It does not include Type to Learn 4’s full curriculum, placement assessment, dictation, original-writing grading, teacher dashboard or cloud sync.
