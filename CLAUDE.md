# CLAUDE.md

Guidance for Claude sessions working in this repository.

## What this repo is

"Wrangling genomics": a Quarto book teaching read quality control, trimming and variant calling
to the TSL MSc cohort, adapted from the
[Data Carpentry wrangling-genomics lesson](https://datacarpentry.org/wrangling-genomics/). It is
delivered each year by qualified Carpentries trainers at TSL, straight after the shell genomics
course.

- Published at <https://teammaclean.github.io/tsl-wrangling-genomics/>
- Remotes: `origin` is `TeamMacLean/tsl-wrangling-genomics`; `upstream` is
  `clarajegousse/tsl-wrangling-genomics`
- Sibling course, taught first: `TeamMacLean/tsl-shell-genomics`
- Start page linking all the MSc books: `danmaclean/data_science`

## Current work: removing the HPC dependency

The course currently runs on the NBI HPC. It is being converted to run in Google Colab so that no
HPC accounts are needed. **`CONVERT_SPEC.md` is the source of truth** for the goal, the decisions
taken, the open questions and what has and has not been verified. Read it before doing anything on
the conversion. Its first section, "Where we are, and what the next session picks up", says what
to do next. Keep that section current: rewrite it at the end of each session as a hand-over note.

The sibling course, shell genomics, has already been converted the same way and went live on
2026-12-04. It is the pattern for this one:

- Read `colab/`, `.github/workflows/`, `CLAUDE.md` and `CONVERT_SPEC.md` in
  `TeamMacLean/tsl-shell-genomics` (on `main`) before designing anything here. Section 5 of this
  repo's spec summarises what it built and what it learned.
- Where shell genomics has settled a convention (the `student` user, the notebook's layout and
  wording, how the book links to the notebook, how example output looks, how publishing works),
  follow it. Students arrive from that course and should find the same thing.
- Work in this repo only. Do not edit the shell genomics repo from here. If something there
  looks wrong, tell the maintainer.

## How to work with the maintainer

- **Discuss before building.** The work proceeds as: explore, agree the approach, then build. When
  the maintainer chooses an approach ("let's go with X"), that settles a design question. It is not
  a request to implement. Start building only when explicitly asked, and answer the question that
  was actually asked first.
- **No implicit memory.** Do not save anything to Claude's hidden per-project memory directory.
  Anything worth remembering goes in a file in this repo: working conventions here, conversion
  decisions and findings in `CONVERT_SPEC.md`. Add a date to each recorded decision.
- **Say what is verified.** Separate what was checked against a source or by running it from what
  is recalled or inferred. Colab in particular cannot be tested from a Claude session (it needs a
  Google login), so anything about Colab's behaviour is unverified until the maintainer has tried
  it. When a trial is needed, give the maintainer a short numbered list of what to run and what to
  report back.
- **The maintainer supplies screenshots.** Say which ones are wanted and where they will go.
- **Lesson text is Carpentries-derived.** Change it only as far as the conversion needs. Flag
  unrelated problems you notice rather than fixing them unasked.

## Repository layout

On the `colab-conversion` branch, as of 2026-12-04. Update this table as the conversion goes on. (`main` also still has `renv/`, `renv.lock`, `.Rprofile`, `cover.png`,
`variant-calling.ipynb` and six unused images, all removed on the branch.)

| Path | What it is |
|---|---|
| `_quarto.yml` | Book config: chapters and theme. HTML only. Still has `output-dir: docs`, which goes at switch-over |
| `index.qmd`, `intro.qmd`, `quality-control.qmd`, `trimming.qmd`, `variant-calling.qmd`, `automation.qmd`, `references.qmd` | The chapters, in book order |
| `.github/workflows/` | `render.yml` (render check on pull requests and non-main pushes), `publish.yml` (render and publish to `gh-pages` on push to `main`) and `colab-setup.yml` (runs `setup.sh` and the tests in a container when `colab/` changes; about a quarter of an hour) |
| `colab/` | The Colab notebook, `setup.sh`, the tool list with its lock file, and two tests. See `colab/README.md`. The lesson data is not here: it is in the repo's `data-v1` release |
| `images/` | Screenshots: FastQC output, the IGV walkthrough, and some of the HPC terminal and the mapped Windows drive that chapters still use (see "Images" in section 6 of the spec) |
| `docs/` | The rendered site, committed to git and served by GitHub Pages until switch-over |
| `wrangling-genomics.Rproj` | The RStudio project file. Kept, as in shell genomics |

There is no lesson data in the repo. On the HPC it is copied from `/tsl/data/dc_workshop/`. For
Colab, `setup.sh` fetches it from the `data-v1` release of this repo, which holds copies of the
public files listed in section 6 of `CONVERT_SPEC.md`.

## Building

**On `main`, as delivered:** `quarto render` writes the site to `docs/`, which is committed and
pushed by hand. There is no CI.

**On the conversion branch** (see `CONVERT_SPEC.md`, decisions 7–9 and section 5):

- The same publishing convention as shell genomics, `danmaclean/database_skills` and
  `danmaclean/intro_to_stats`. Built 2026-12-04: `render.yml` renders on every pull request and
  non-main push and fails on any error; `publish.yml` renders on push to `main` and publishes to
  `gh-pages`, so it does nothing until switch-over. `docs/` leaves git at switch-over.
- `colab-setup.yml` checks the Colab setup script, as in shell genomics. Built 2026-12-04.
- At switch-over the order matters, because Pages serves `docs/` from `main` until the maintainer
  changes the Pages source in the repo settings. Follow the sequence in section 5 of the spec,
  which includes two steps that are easy to miss: push an empty `gh-pages` branch before the
  first merge to `main`, and remove `output-dir: docs` from `_quarto.yml` when `docs/` is deleted.

**HTML only, Quarto alone, no R** (decisions 25 and 26, 2026-12-04). No `.qmd` file has an
executable code chunk, and the CI render check passes on a runner with no R (2026-12-04).

Other facts:

- Code blocks in the chapters are illustrative (` ``` bash ` with a `$ ` prompt).
- Quarto 1.6.32 is installed locally and is the version the sibling books pin in CI.
- To render locally without touching `docs/`, use `quarto render --output-dir _book`. `_book/` is
  already in `.gitignore`.

## Git

- **All conversion work happens on a branch, never on `main`.** People may still be referring to
  the published site. GitHub Pages serves `docs/` from `main`, so anything merged or pushed to
  `main` changes what they see. `main` stays as delivered until the maintainer says the converted
  course is ready to replace it.
- For the same reason, do not re-render `docs/` on `main`.
- The conversion branch is `colab-conversion`. Commit there locally in small steps; push only
  when the maintainer says. The render check and any Colab trial need the branch pushed, so say
  when a push is needed.
- `gh` may resolve to the `upstream` fork by default in this clone, as it did in shell genomics.
  Pass `-R TeamMacLean/tsl-wrangling-genomics`.
- Once the switch-over is done, rewrite this file to describe the repo as it then is: every push
  to `main` will republish the live site.
