# Typetastic

Use the installed `speckit` skill for new features. Follow `.specify/memory/constitution.md` and reuse existing spec/plan/tasks. The first implementation is tracked in `specs/001-typing-academy/` on master. Create future numbered features in verified sibling worktrees based on the committed master baseline.

Use Nix for all development tools. Commands: `nix develop -c just dev`, `nix develop -c just check`, `nix develop -c just browser-test`, `nix build`, `nix flake check`, `nix fmt`.

Elm owns game state and rules. JavaScript is limited to browser ports, storage, audio and the development/test server. Keep student data local and prompts constrained to each lesson’s cumulative keys.

Design for grades 1–4: large readable directions, playful illustrations, simple copy, clear next-step Play buttons and encouraging feedback. Keep Pip artwork and its prompt under `src/assets/`. Preserve the `typetastic.v1` save schema when changing presentation.

Follow the parent bare-plus-worktrees layout. Do not create automatic commits. The Nix/source structure follows `../tick-tock-trivia/master` (read-only reference), using its NixOS 25.11 lock; omit Rust backend tooling because this game is static.
