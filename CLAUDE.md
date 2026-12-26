## Task board

Tasks are tracked in docs/BOARD.md; the human views and edits it in docs/board.html. BOARD.md and DONE-ARCHIVE.md below always mean the files in docs/. BOARD.md holds task state only. Goals, architecture and decisions belong in PLAN.md (if the project has one), referencing task IDs.

### BOARD.md format

- `# ` heading: the board title. Text between the title and the first column is a preamble; leave it alone.
- `## ` headings: columns, in display order. A heading may carry a role marker and a WIP limit, in either order: `## In Progress [doing] (WIP 2)`. A `[collapsed]` marker (`## Incubate [collapsed]`) and a `[width N]` marker (`## Backlog [width 3]`, N from 1 to 4: cards shown side by side) are viewer settings, not roles. Keep them when editing a heading.
- `### ` headings: cards, as `### T-012 Short title`. The card body is everything up to the next `###` or `##` heading.
- Card IDs are `T-` plus a zero-padded number, unique across BOARD.md and DONE-ARCHIVE.md. For a new card, take the highest ID found in either file and add one.
- Card body, in this order:
  - `Tags: #api #auth` on the first line (optional)
  - a short description
  - `Acceptance criteria:` followed by a `- [ ]` checkbox list (required for cards in `[ready]` or later)
  - `Notes:` followed by free text, added when work is done
- Keep one blank line between cards and before each heading.
- DONE-ARCHIVE.md holds archived cards. Do not edit it unless asked.

### Column roles

Column names differ per project. Columns are identified by role markers in their headings. Always go by the role, not the name.

| Role       | Meaning                                                    |
| ---------- | ---------------------------------------------------------- |
| `[ready]`  | Specified well enough to pick up (has acceptance criteria) |
| `[doing]`  | Being worked on                                            |
| `[review]` | Finished by the agent; not yet checked by the human        |
| `[done]`   | Checked and accepted by the human                          |

If no heading has a role marker, the columns named Ready, In Progress, Review and Done (any case) have those roles. Columns without a role are plain columns (e.g. Backlog, Blocked); do not move cards into or out of them unless asked.

### Workflow

- Before starting work, read BOARD.md. Only pick tasks from the `[ready]` column unless told otherwise. Work on one task at a time.
- If a task in `[ready]` lacks clear acceptance criteria, ask before starting.
- When you start a task, move its card to the `[doing]` column. Respect its WIP limit.
- When finished, tick the acceptance criteria you met, add a short Notes section (what changed, anything surprising, follow-ups) and move the card to the `[review]` column. Never move a card to `[done]` when a `[review]` column exists; only the human does that. If the board has no `[review]` column, move it to `[done]`.
- If you discover new work, add it as a new card with the next free ID to the first column on the board (usually the backlog). Do not expand the current task's scope.
- Do not add, rename, reorder or remove columns unless asked.
- The human may change BOARD.md in the browser at any time: re-read it right before editing it.
- Move cards by cutting and pasting the whole card block. Do not reformat other cards or reorder anything you are not moving.
- Reference the task ID in commit messages, e.g. "T-012: add token refresh endpoint". Commit board changes together with the code they relate to.
