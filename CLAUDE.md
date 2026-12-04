# CLAUDE.md

Guidance for Claude sessions working in this repository.

## What this repo is

"Wrangling genomics": a Quarto book teaching read quality control, trimming and variant calling
to the TSL MSc cohort, adapted from the
[Data Carpentry wrangling-genomics lesson](https://datacarpentry.org/wrangling-genomics/). It is
delivered each year by qualified Carpentries trainers at TSL, straight after the shell genomics
course. It may become a default course for all of TSL, not only the MSc cohort.

- Published at <https://teammaclean.github.io/tsl-wrangling-genomics/>
- Remotes: `origin` is `TeamMacLean/tsl-wrangling-genomics`; `upstream` is
  `clarajegousse/tsl-wrangling-genomics`
- Sibling course, taught first: `TeamMacLean/tsl-shell-genomics`
- Start page linking all the MSc books: `danmaclean/data_science`

## The Colab conversion

Until 2026 the course ran on the NBI HPC. It was converted to run in Google Colab, so that no HPC
accounts are needed, and the converted course replaced the delivered one on `main` on 2026-12-04.
The delivered version is tagged `delivered-2026`. **`CONVERT_SPEC.md` is the record** of the goal,
the decisions taken (numbered and dated), what was verified and how, and what was left as it is.
Its first section, "Where we are, and what the next session picks up", says what remains. Read it
before changing anything in `colab/`, and add to it when a decision is taken.

Students open a notebook in Colab, run one setup cell, and work in Colab's terminal as a user
called `student`, exactly as in shell genomics. Where shell genomics has a convention (the
`student` user, the notebook's layout and wording, how the book links to the notebook, how example
output looks, how publishing works), this repo follows it. Keep the two in step, but work in this
repo only: if something in shell genomics looks wrong, tell the maintainer.

## How to work with the maintainer

- **Discuss before building.** The work proceeds as: explore, agree the approach, then build. When
  the maintainer chooses an approach ("let's go with X"), that settles a design question. It is not
  a request to implement. Start building only when explicitly asked, and answer the question that
  was actually asked first.
- **No implicit memory.** Do not save anything to Claude's hidden per-project memory directory.
  Anything worth remembering goes in a file in this repo: working conventions here, decisions and
  findings in `CONVERT_SPEC.md`. Add a date to each recorded decision.
- **Say what is verified.** Separate what was checked against a source or by running it from what
  is recalled or inferred. Colab cannot be tested from a Claude session (it needs a Google login),
  so anything about Colab's behaviour is unverified until the maintainer has tried it. When a trial
  is needed, give the maintainer a short numbered list of what to run and what to report back.
  Give commands on one line: several-line commands have picked up stray characters when pasted
  into the Colab terminal.
- **The maintainer supplies screenshots.** Say which ones are wanted and where they will go.
- **Lesson text is Carpentries-derived.** Change it only as far as is needed. Flag unrelated
  problems you notice rather than fixing them unasked.

## Repository layout

| Path | What it is |
|---|---|
| `_quarto.yml` | Book config: chapters and theme. HTML only |
| `index.qmd`, `intro.qmd`, `quality-control.qmd`, `trimming.qmd`, `variant-calling.qmd`, `automation.qmd`, `references.qmd` | The chapters, in book order |
| `colab/` | The Colab notebook, `setup.sh`, the tool list with its lock file, and two tests. See `colab/README.md` |
| `.github/workflows/` | `render.yml`, `publish.yml` and `colab-setup.yml`; see "Building" |
| `images/` | Colab screenshots from the maintainer, FastQC plots, the SAM/BAM diagrams and the IGV walkthrough. All are used |
| `CONVERT_SPEC.md` | The record of the Colab conversion |
| `wrangling-genomics.Rproj` | The RStudio project file. Kept, as in shell genomics |

The lesson data is not in the repo. `colab/setup.sh` fetches it from this repo's `data-v1`
release, which holds unchanged copies of public files; the release notes and `colab/README.md` say
where each came from. To change the data, make a new release and update the address and
checksums in `setup.sh`. Never replace files in an existing release.

## Building

Since 2026-12-04 this book publishes the same way as shell genomics, `danmaclean/database_skills`
and `danmaclean/intro_to_stats`:

- `render.yml` renders on every pull request and non-main push and fails on any error.
- `publish.yml` renders on push to `main` and publishes to the `gh-pages` branch, which GitHub
  Pages serves. The rendered site is not in git.
- `colab-setup.yml` runs `colab/setup.sh` in an `ubuntu:24.04` container, then the lesson
  walkthrough and the notebook's download cells. It runs only when `colab/` changes and takes
  about seven minutes. It is a stand-in for Colab, not Colab.
- HTML only, plain markdown, no R: CI needs only Quarto. This applies to this book; other books
  do need R.
- Locally, `quarto render` writes to `_book/`, which is ignored.

Other facts:

- Code blocks in the chapters are illustrative (` ``` bash ` with a `$ ` prompt). No chapter
  executes code at render time.
- Example output in the chapters comes from the walkthrough's transcript in the `colab-setup.yml`
  log, or from the maintainer's Colab trials. When a tool version changes, expect to refresh it.
- Quarto 1.6.32 is installed locally and is the version pinned in CI.
- The branch name `main` is written in four places: the notebook's setup and reset cells,
  `colab/README.md`, and the notebook link in `quality-control.qmd`. To trial a notebook change
  on Colab from another branch, change the first three, and change them back before merging.
- A browser tab that already has the notebook open keeps the old copy after it changes on GitHub.
  Open the link afresh for every trial.

## Git

- **A push to `main` changes the live site** within a few minutes, through the publish workflow.
  Work on a branch, let the checks pass, and merge or push to `main` only when the maintainer
  says.
- Commit locally in small steps; push only when the maintainer says.
- `gh` may resolve to the `upstream` fork by default in this clone. Pass
  `-R TeamMacLean/tsl-wrangling-genomics`.
- In zsh, write `"${var}:refs/..."`, not `$var:refs/...`: `:r` is a modifier.
