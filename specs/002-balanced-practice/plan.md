# Plan

## Design
Keep curriculum definitions and state/persistence unchanged. Replace positional slices of the global bank with lesson-specific focus and review pools. Remove synthetic F/J starters from the real-word bank. Generate short varied key groups from cumulative keys when focus words are unavailable; explicitly cover every introduced key with repeated, varied groups. Compose each normal exercise from three focus tokens to one review token. Alternate hand-filtered pools for Bubble Pop, guaranteeing introduced keys on their own hand and reviewing varied known keys on the other hand. Keep instruction's brief prior-key warm-up separate from new-key/practice coverage.

Use deterministic offsets to vary activity order without wrapping into unrelated starter content. Keep upper/lower case and punctuation exact. Stage labels must use the actual resulting string lengths.

## Files
- src/Curriculum.elm: word pools, generated key groups, coverage and prompt composition.
- tests/RulesTest.elm: quantitative whole-curriculum coverage and specific S/L regression.
- tests/browser.mjs: play a later lesson with focused prompts; confirm stage transitions and existing progression/persistence.
- specs/002-balanced-practice/: requirements, plan, tasks and validation evidence.

## Constitution check
Elm owns behavior; no dependency or persistence changes. Tools/checks run through the existing Nix shell. Worktree is the verified host sibling 002-balanced-practice based on committed master. No automatic commits, pushes or deployment.

## Checks
Run Elm tests, optimized build, JS/format validation, existing plus targeted Chromium workflow, nix build and nix flake check. Inspect S/L examples and measured distributions, not just whether new keys appear once.
