# Bananzee — Checkpoint Plan (20)

**How to use (prompt chaining):** start a new chat and write
`Continue Bananzee at checkpoint <N>`. The assistant should read
`docs/story.md`, `art/README.md`, and this file first, then do only
that checkpoint, tick the checkbox below, and commit.

Each checkpoint is scoped to fit in one session.

## Phase 1 — Art & feel

- [ ] **1. Pencil & paper art pass**
  Rougher pencil-gray strokes, sketchy double lines, paper grain, more stick figures on the page.
  *Done when:* the game looks hand-drawn in pencil, not vector-clean.
- [ ] **2. Stamp library v1**
  Mary, wise men with crowns, cat, mouse, flower, crown — reusable stamps in `art/stamps/` + `code/game.js`.
  *Done when:* every stamp can be placed from the toolbar.
- [ ] **3. Page turns**
  One notebook page per story beat with a flip animation, instead of a single endless page.
- [ ] **4. Pencil sounds**
  Crayon scratch while drawing, page flip, stamp thunk (WebAudio — no audio files needed).
- [ ] **5. Save & resume**
  localStorage auto-save of drawings + story position; "continue" offered on reload.

## Phase 2 — Story & narrative

- [ ] **6. Story bible**
  Finish `docs/story.md`: logline, tone rules, characters, motifs.
- [ ] **7. Act outline**
  Full novella arc in `docs/story.md`: 3 acts, ~15 beats.
- [ ] **8. Write act 1**
  Implement beats 1–5 as a playable chapter.
- [ ] **9. Choice memory**
  Choices persist and change later text and scenes.
- [ ] **10. Multiple endings**
  2–3 endings based on accumulated choices.

## Phase 3 — Drawing gameplay

- [ ] **11. Eraser**
  Drag over strokes to rub them out.
- [ ] **12. Undo/redo history**
  Multi-step undo plus redo.
- [ ] **13. Move & restyle stamps**
  Drag placed figures; flip, resize, recolor.
- [ ] **14. Drawing challenges**
  Beats that require specific drawings (a flower, three wise men…) with tag-based recognition.
- [ ] **15. More tools**
  Full crayon box; pencil / crayon / pen modes with different textures.

## Phase 4 — Polish & release

- [ ] **16. Title screen & how-to-play**
  A cover page for the notebook and simple instructions.
- [ ] **17. Mobile & touch**
  Responsive layout; drawing verified with touch input.
- [ ] **18. Export drawings**
  Download the current page as a PNG.
- [ ] **19. Accessibility**
  Text size toggle, reduced motion, read-aloud option.
- [ ] **20. Publish**
  GitHub Pages hosting, playtest pass, final README.
