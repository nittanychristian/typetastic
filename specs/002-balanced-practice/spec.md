# 002 — Practice the current lesson's keys

## Problem
Later lessons repeatedly fall back to starter F/J drills. A shared bank begins with eight F/J-only tokens, cycles wrap into those tokens, and challenges explicitly inject its first six entries. Before enough words are spellable, new-key exposure can be negligible after the introductory drill.

## User stories
### US1 — Practice what I just learned (P1)
As a child on a new lesson, I spend most of my practice on its new keys, with some earlier keys to help me remember them.
- Given lesson 3 (S/L), when I play any exercise, S and L occur throughout it rather than only at the beginning.
- Given a later lesson, when words need keys I have not learned, those words never appear.
- Given a lesson with too few spellable words, when practice is generated, it uses varied combinations of that lesson's keys with already learned keys.
- Given any lesson after F/J, when I practice, starter-only F/J groups are absent from practice and challenge content. Brief warm-up/review may still use previously learned keys.

### US2 — Keep variety and both-hand practice (P1)
As a child, I see multiple short groups/words and practice every new key, rather than repeating one word or favoring one of the new keys.
- Given a non-instruction exercise, each introduced key occurs at least four times across the target.
- Given word practice or a normal activity/challenge, at least three quarters of tokens exercise a new key; review is interleaved at no more than one token in four.
- Given Bubble Pop, left- and right-hand tokens alternate. A hand with new keys practices them; a hand with none reviews its learned keys. At least half the tokens exercise new keys.
- Given an alphabet/capital, digit or punctuation lesson, coverage still includes every new character.

### US3 — Continue my existing game (P2)
As an existing player, my unlocked levels, settings and saved progress still work.
- Given an existing typetastic.v1 save, loading and completing a new prompt does not reset progress or change completion identifiers.
- Given instruction, warm-up/new-key/practice labels follow their actual content boundaries after prompt lengths change.

## Scope and decisions
Deterministic Elm-only selection and drill generation; short child-friendly real words where available; three focus tokens to one review token for normal word practice. Early lessons use generated groups because the learned alphabet cannot spell useful words yet. These ratios are product acceptance rules, not a claim of externally validated pedagogy. Preserve current game modes, timing/scoring, gates, storage schema and visuals.

## Success criteria
Regression tests measure all 16 lessons and all seven modes: legal keys, repeated coverage of each new key, focus/review ratios and hand-specific Bubble Pop prompts. The S/L regression cannot contain any F/J-only practice token. Browser tests exercise later-level instruction, its true stage labels and a completed challenge; existing learning-loop/persistence checks continue to pass.
