# 001 — Typetastic typing academy

## Intent
An Elm touch-typing game with the lesson → practice activities → final challenge progression of Type to Learn 4, original playful robot-guide presentation for grades 1–4 and locally saved student progress. Reuse Tick Tock Trivia's Nix and project conventions once accessible.

## Assumptions and scope
Desktop physical US QWERTY keyboard; single-browser local student profiles; no backend or account service. The initial release offers a progressive curriculum from home row through letters, capitals, numbers and punctuation. Activities use original names and artwork. Teacher administration, cloud sync, dictation and free-writing assessment are outside this initial release.

## User stories
### US1 — Learn keys (P1)
As a beginning typist I select a mission, see its new keys and finger instructions, and complete guided warm-up, new-key drills and word practice.
- Given a fresh profile, when I enter the academy, lesson one is available and later lessons are locked.
- Given an active exercise, when I type a wrong key, it counts as an error and the cursor remains on the expected character.
- Given a correct character, when I type it, the cursor advances once and the keyboard highlights the next key and finger.
- Given a paused or unfocused game, when time passes, it does not contribute to active typing time.

### US2 — Practice in games (P1)
As a student I reinforce the lesson's keys in five activities: Bubble Pop (hand coordination), Treasure Dig (accuracy), Happy Delivery (speed), Happy Mail (transcription), and Rainbow Lights (precision and shift practice where introduced).
- Given completed instruction, when I choose an activity, I receive a distinct visual objective and lesson-appropriate text.
- Given incomplete practice, when I inspect the final challenge, it remains locked.
- Given an activity result, when I return to the hub, completion is visible and saved.

### US3 — Demonstrate mastery (P1)
As a student I complete a final challenge against my speed and accuracy goals to unlock the next lesson.
- Given all required practice is complete, when I start the challenge, keyboard hints are hidden.
- Given a completed challenge, when both goals are met, the next lesson unlocks.
- Given a missed goal, when I see my results, I can retry and see which keys need practice.
- WPM is correct characters / 5 / active minutes. Accuracy is correct key attempts / all printable key attempts. Wrong attempts never disappear from accuracy.

### US4 — Return and personalize (P2)
As a household/classroom user I can create/select local profiles, set goals, toggle sound and review progress.
- Given a reload, when storage is available, completed activities, unlocked lessons and settings survive.
- Given corrupt/blocked storage, when the game loads, play still works and a storage status is visible.
- Given multiple profiles, when I switch profiles, their progress remains separate.

## Requirements
- R01: At least 12 progressive lessons covering letters, shift/capitals, digits and punctuation; use only introduced keys in each lesson.
- R02: A mission hub shows lesson instruction, all five activities, challenge, goals and progress.
- R03: Input ignores shortcuts, modifier-only keys and held-key repeats; pasted text cannot complete drills. Wrong characters require retry, not backspacing.
- R04: Each exercise has instructions, per-character feedback, progress, live WPM/accuracy and pause/resume.
- R05: Space and shift have visible keyboard cues; finger guidance distinguishes left/right hands.
- R06: Results record attempts, elapsed active time, accuracy, WPM and weak keys; prevent zero-duration inflated scores.
- R07: Goals are editable within sensible bounds, default 8 WPM and 85% accuracy; mastery requires both.
- R08: Use responsive, readable, keyboard-accessible navigation and reduced-motion support.
- R09: Local persistence is versioned and validated. Storage failures do not crash Elm.
- R10: Provide Nix build/dev/check commands and documentation.

## Edge cases
No keystrokes before clock starts; rapid first/last keystrokes; hidden tab; repeated keydown; Ctrl/Cmd shortcuts; space scrolling; input in profile/settings fields; corrupt storage; no localStorage; already completed lesson replay; switching profiles; goal changes between attempts; challenge failure.

## Success criteria
A new student can finish instruction and all five activities, pass a challenge and unlock a lesson. Reload preserves progress and profile separation. Wrong input reduces accuracy without advancing. Pauses do not lower WPM. The optimized Elm build succeeds and automated checks cover scoring, locking, persistence and the integrated learning loop.

## Reference
Type to Learn publisher's level overview: https://www.typetolearn.app/knowledge-base/overview-of-a-level/ . It describes instruction, five skill-specific activities and a gated final challenge. Typetastic uses its own content and design.

## Presentation revision — grades 1–4 (2026-12-05)
The initial academy dashboard felt too adult. Use a bright, friendly typing adventure with a robot guide, illustrated game cards, short directions, large type and generous play buttons. Replace formal agent/clearance language with everyday words. Show one clear next action and a compact level trail. Keep existing local profiles, lesson gates, scores and save keys compatible.

- R11: Primary body/directions text is at least 16px; activity names and targets are larger. Buttons have targets at least 44px high.
- R12: The hub has a prominent next-step Play button, recognizable visual activity cards, a friendly mascot and a compact 16-level trail.
- R13: Each exercise has a playful illustrated scene with immediate correct/wrong-key feedback; success celebrates effort and shows a simple next action.
- R14: Preserve reduced-motion support, readable contrast, keyboard access, mobile layout and existing saved progress.
- R15: Use `master` for the default branch/worktree; never `main` for new projects.
