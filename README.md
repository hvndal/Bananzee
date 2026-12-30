# Bananzee — My Picture Book

A browser game where the gameplay is hand-drawn kids art: crayon and
pencil tools, stick-figure stamps, and a typewritten first-person
report narrative (novella style).

## Play
Open `index.html` in a browser — no build step, no dependencies except
Google Fonts. Or paste the file into [codepen.io/pen](https://codepen.io/pen).

## Structure
- `index.html` — entry point
- `code/` — game code (`style.css`, `game.js`)
- `art/` — hand-drawn assets and references (see `art/README.md`)
- `docs/` — planning: `checkpoints.md` (20 checkpoints), `story.md` (story bible)

## Checkpoint workflow
We build by checkpoints, one per chat. Start a new chat with:
`Continue Bananzee at checkpoint <N>`
The assistant reads `docs/checkpoints.md` and `docs/story.md` first.

## Tech
Vanilla HTML/CSS/JS + SVG filters (hand-drawn wobble). No build tools.
