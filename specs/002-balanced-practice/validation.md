# Validation — balanced practice

Date: 2026-12-05
Base: signed master commit 6e6d122b0c182d49c8f7665fcd873786f21885d7.
Worktree: /home/sam/work/ncs/typetastic/002-balanced-practice.

## Passed checks
- `nix develop -c just check`: optimized Elm build, all 18 Elm tests, JS syntax and formatting.
- Regression checks evaluate every lesson/mode combination (16 × 7 = 112 prompts) for legal keys and at least four appearances of every newly introduced character. Activity focus-token ratios, absence of later F/J-only starters, S/L variety and Bubble Pop hand alternation also pass.
- `nix develop -c just browser-test`: existing learning loop, independent speed/accuracy gates, profiles, settings, pause/repeats, reload/storage recovery, Shift/symbols and mobile layout passed.
- Added browser reproduction: enter S/L with prior levels completed, verify actual warm-up/new-key/practice boundaries, complete instruction, all five games and challenge, then reload into the newly unlocked next level.
- `nix build`: sandboxed static site builds successfully.
- `nix flake check`: frontend and formatting checks pass.
- Master remains clean. No commit, merge, push or production deployment performed.

## Measured S/L activity output

| Activity | S presses | L presses | Tokens containing S or L |
| --- | ---: | ---: | ---: |
| Bubble Pop | 15 | 15 | 100% |
| Treasure Dig | 14 | 14 | 79% |
| Happy Delivery | 16 | 19 | 78% |
| Happy Mail | 16 | 20 | 78% |
| Rainbow Lights | 12 | 16 | 79% |
| Star Challenge | 20 | 22 | 77% |

These activities contain zero F/J-only tokens. The short instruction warm-up still reviews previously learned home keys once.

Example S/L challenge:

```text
sdsls lklsl ssd llk sls kdk lll sds lkl dkd dss kll ssd kdk llk sls lll dkd sds lkl dss kdk
```

The first variety run caught a cycling prefix in Bubble Pop; changing that prefix lookup to stop at its end lets subsequent tokens use varied practice, and all tests now pass. Ratios are product rules rather than an external pedagogical claim. Browser checks ran in Chromium; the complete S/L and first-level flows plus a late symbol exercise were played, rather than every level physically.
