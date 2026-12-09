# Slides

One deck per module, for the teacher to project. Each deck is a directory
with a `slides.mdx`, an `index.html` and a `main.tsx` that mounts it. The
engine in `engine/` turns the MDX into slides with Vite and React.

```sh
mise run slides:dev     # serve every deck with live reload
mise run slides:build   # write the static site to slides/dist
mise run slides:check   # typecheck the engine and build every deck
```

Every push to master publishes `slides/dist` to
<https://totallynotdavid.github.io/git-bootcamp/> through
`.github/workflows/pages.yml`.

## Presenting

| Key | Action |
| --- | --- |
| → ↓ Space PageDown Enter | next slide |
| ← ↑ PageUp Backspace | previous slide |
| Home End | first or last slide |
| P | open the presenter window |
| F | full screen |

A click on the right half of the slide moves forward, and a click on the left
half moves back.

The presenter window shows the current slide, the next slide, the speaker
notes, a timer and the clock. Click the timer to reset it. The two windows
follow each other: a key pressed in either one moves both. Put the audience
window on the projector and keep the presenter window on the laptop.

The address holds the slide number, so `#7` opens slide 7 and a reload keeps
the place. The PDF button prints one slide per page at 1600×900.

## Writing a deck

A deck is Markdown. A line with `---` starts a new slide. The first slide is
the cover when it opens with a `#` heading. A slide that opens with
`<Section>` is a dark section divider. Every other slide opens with a `##`
heading.

The components need no import:

| Component | Use |
| --- | --- |
| `<Notes>` | Speaker notes. They show only in the presenter window. |
| `<Section>` | The title of a section divider. |
| `<Columns>` and `<Col>` | Side-by-side columns. `<Columns split>` draws a rule between them. |
| `<Callout title="...">` | A boxed remark. |

Leave a blank line after an opening tag and before a closing tag, so the
Markdown inside is parsed.

### Commands that run at build time

A code block whose info string is `sh run` runs when the deck builds, and the
slide shows each command with its real output:

````md
```sh run
git init -q spectra
cd spectra
git status --short
```
````

- Each line is one command. A line that ends in `\` continues on the next,
  and the slide shows the continued line after a `>` prompt.
- A line that starts with `#` is shown and not run.
- A command that starts with `!` must fail. Any other command must succeed.
  An unexpected exit status fails the build, with the file, the line and the
  output.
- All the blocks of one deck run in one shell session, in order. The working
  directory and the files carry over from one block to the next.

The session has a fixed author, date, timezone and locale, so a build gives
the same hashes every time. The default branch is `main`.

### Commit graphs

A `sh graph` block draws the commit graph of the session's current
repository at that point of the deck. Leave the block empty:

````md
```sh graph
```
````

The graph runs left to right, oldest first, and the branch that `HEAD` points
to runs straight along the top.

### Object bytes

A `sh bytes` block shows the bytes git stores for an object, as a hex dump
with the header and its NUL marked. The block holds one revision:

````md
```sh bytes
HEAD:fit.py
```
````

## Adding a deck

1. Copy a deck directory and rename it `NN-name`, after its module.
2. Change the title in `index.html`.
3. Add a link to the deck in the top-level `index.html`.

The build finds every directory that holds a `slides.mdx`.

## Licence

`engine/` started from the slide engine of
[Railly/talks](https://github.com/Railly/talks), which is under the MIT
licence in `engine/LICENSE`.
