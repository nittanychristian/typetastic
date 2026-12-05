# Validation — 001 typing academy

Date: 2026-12-05

## Reference setup
Read-only reference: `/home/sam/work/ncs/tick-tock-trivia/master`, HEAD `587335d47dd22a3f38ae5a20f85e5113e8bd98b0`.

Reused its Nixpkgs `b6018f87da91d19d0ab4cf979885689b469cdd41` (NixOS 25.11), flake-parts and treefmt locks. Matched `perSystem/`, source assets in `src/`, `just` commands, pinned Elm archives/registry and a frontend package. Typetastic's profiles are local, so no Rust application backend is included.

## Passed
- `nix develop -c just check`: optimized Elm 0.19.1 compilation, 13 Elm rule tests, JavaScript syntax checks and treefmt validation.
- `nix develop -c just browser-test`: Chromium completed instruction and all five activities; verified failed accuracy and speed gates independently, successful challenge and unlock, pause/repeat handling, hidden challenge hints, Shift/symbol input, profile separation, settings/reload persistence, corrupt/blocked storage and 390px layout without horizontal page overflow.
- `nix build`: sandboxed optimized static site with pinned dependencies and no registry network access.
- `nix flake check`: frontend package and treefmt checks passed.
- NixOS module evaluation: enabling `services.typetastic` enabled Nginx and resolved the virtual host root to the frontend package.
- Desktop hub, activity and mobile screenshots inspected. Captures are in ignored `test-results/`.

## Limits
Browser checks ran in Chromium on x86_64 Linux. The tests complete the full first-mission loop and a late-mission symbol exercise; they do not physically play every lesson. Other browser engines, audible tones and Nginx deployment have not been manually exercised. This is a 16-mission curriculum with five visual practice activities; dictation, placement testing, writing assessment, teacher administration and cloud sync are outside scope.

## Grades 1–4 redesign

- Default HEAD and worktree renamed to `master`; verified absolute path `/home/sam/work/ncs/typetastic/master`. The permanent master-only convention is recorded in the personal working agreements.
- Added original transparent Pip robot art (built-in imagegen; final prompt in `src/assets/README.md`), colorful CSS game illustrations, a prominent next-step Play action, compact level trail, child-friendly activity names and larger text/buttons.
- Local progress schema and stage identifiers remain unchanged.
- `nix develop -c just check`: all 13 Elm tests, optimized build, JS syntax and formatting passed.
- `nix flake check` and `nix build` passed with the artwork bundled in the static output.
- Ran the complete Chromium workflow against `result/` using `TYPETASTIC_STATIC_DIR`: gameplay, speed/accuracy gates, persistence, profiles, pause, Shift/symbols and storage recovery passed. Also verified primary/next-game actions, decoded mascot artwork, directions/body text at least 16px, primary control height at least 44px, reduced-motion handling and phone layout without horizontal overflow.
- Inspected desktop, phone and celebration screenshots under `test-results/`; checked the live preview's mascot response is `200 image/png`.
