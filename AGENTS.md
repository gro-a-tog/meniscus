# Working in this repository

meniscus is the Meniscus design language written as CSS for zui
(https://github.com/gro-a-tog/zui): its tokens, its materials (glass, paper,
the droplet, frost), its type, spacing and motion, in light and dark. Any zui
program can take it. The Matrix client Akroma
(https://github.com/gro-a-tog/akroma) is its first user. This file
holds the rules the code cannot tell you.

## Where Meniscus comes from

Meniscus is a design language at
`https://github.com/retblast/rshell/tree/main/docs/design/meniscus`, a
working draft, cleared for use here on 2026-12-16. A mockup that is not
published, "rcodE & rterm · Meniscus", is newer than the rshell documents,
and where the two differ it wins: the sheets take its materials, tokens,
controls and motion, not the layout of its editor and terminal.

## Standard CSS, drawn by zui's engine

Meniscus is a product of zui's CSS engine and not a thing forced into it,
general enough for any program to use. So the sheets here are standard CSS,
as their specifications define it, and zui compiles them as it compiles any
sheet. zui's code never names Meniscus. When a sheet needs something zui
cannot draw, the gap goes into `.audit/probes/<lane>/zui-gaps.md`, under the
lane (the branch of work) that met it, with the file of zui that shows it,
and the maintainer decides whether zui builds the general feature. This
repository edits nothing in zui.

## Zig master is the only Zig

What Zig the package holds, such as its `build.zig`, follows Zig master, as
zui does. zui's `AGENTS.md`, under "Zig master is the only Zig", lists what
remembered Zig gets wrong. Study the installed std before every write to a
Zig file, and name the std file your code follows.

## Comments

Comments follow std's. A doc comment states the contract in one to three
lines: what the declaration does or returns, who owns memory, what its
errors mean. An inline comment says why when the code cannot: a
specification section, a constraint of a platform or library, an
invariant. History, dates, incidents and the paths of notes outside the
code belong in commit messages, since a reader of the code cannot use
them.

## Proof

A change is done when you have run it and seen it work. A window runs only
inside the isolated compositor of zui's `verify-zui` skill
(`../zui/.claude/skills/verify-zui/`), never on the user's own desktop.
Evidence goes under `.verify/`, which git ignores.

## Commits

Write the subject in the imperative and the body as whole sentences in
active voice, saying why. Leave out AI attribution lines. The hooks in
`.githooks/` refuse a message that breaks the last rule, and a branch, a tag
or a message that holds a private word of the clone, one that
`git config hooks.privateword` lists. Git runs them once `core.hooksPath`
points at `.githooks`. The branch is `master`. Never push.
