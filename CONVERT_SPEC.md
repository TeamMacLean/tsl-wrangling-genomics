# Conversion spec: moving wrangling genomics off the HPC

Status: converted. The Colab version replaced the delivered one on `main` and on the live
site on 2026-12-04. Shell genomics, the course taught just before this one, was converted and
went live the same day; this spec carries over everything that conversion decided and learned.
First written 2026-12-04 by the shell genomics session, then kept by this repo's session.

This spec stands alone. The shell genomics repo has its own `CONVERT_SPEC.md`, which is the full
record of that conversion; it is finished and no longer needs to be kept in step with this one.
Section and decision numbers here match it, so cross-references still work.

| Repo | Course | State |
|---|---|---|
| `TeamMacLean/tsl-shell-genomics` | Shell genomics (taught first) | Converted, live since 2026-12-04 |
| `TeamMacLean/tsl-wrangling-genomics` | Wrangling genomics (taught second) | **This repo.** Converted, live since 2026-12-04 |

A session works only in its own repo. Read the shell genomics repo freely; do not edit it.

## Where we are, and what the next session picks up

Hand-over note, rewritten 2026-12-04 at the end of the first session's review.

`main` is as delivered and GitHub Pages serves `docs/` from it. The branch `colab-conversion`
is pushed to `origin`. Section 10 is done as far as step 3: the render check passed on GitHub
on 2026-12-04 (run 47326535985), on a runner with no R, which confirms decision 26.

Done on 2026-12-04:

- The spec and `CLAUDE.md` were checked against the repo, and against `colab/`, the workflows
  and `CLAUDE.md` in shell genomics.
- The maintainer took decisions 20–27 (section 2), which settle questions 13–16 apart from
  the six unused images, and confirmed that section 10 is the order of work.
- Corrections from the review went into section 6; two new questions, 18 and 19, into
  section 7.
- Built on the branch: `_quarto.yml` lost the PDF format and the chatbot link (`output-dir:
  docs` stays until switch-over); the files in decision 27 and the six unused images were
  removed (the maintainer gave the go-ahead for the images too); `render.yml` and `publish.yml`
  were copied unchanged from shell genomics.
- Built for the trial (decision 29): `colab/setup.sh`, `colab/wrangling_genomics.ipynb`,
  `colab/environment.yml`, `colab/wrangling-linux-64.lock`, `colab/make-lock.sh` and
  `colab/README.md`. Four things differ from what decision 29 said or left open:
  - **The tools get launchers in `/usr/local/bin`, not a line in `/etc/profile.d/`.** The
    old samtools pulls in an old `curl`, Python 3.8 and ncurses 6.1; putting the tools'
    directory on `student`'s path would have put those ahead of the system's in the terminal.
    Each launcher puts that directory first for the one program only.
  - **`environment.yml` also asks for `python>=3.8`.** Without it the solver chose Python 1.6,
    which would not run Trimmomatic's launcher. With it: Python 3.8.5, OpenJDK 11.0.8,
    87 packages.
  - **`NexteraPE-PE.fa` comes from the Trimmomatic repository at tag `v0.39`**, not `main`
    (the two differ), so its checksum cannot change under us. Setup also installs `unzip`.
  - Re-running setup follows the rule suggested in question 19 (each data folder left alone
    if it exists), provisionally.
- Tested locally on 2026-12-04, not as root: the data step of `setup.sh`. A first run stopped
  when ENA refused a file; a second kept the file that had arrived and fetched the rest, all
  checksums matching, in 235 seconds; a third left all three folders alone. **Not tested
  anywhere:** the program install, the user, the tool install and the launchers, which need
  root on Linux. The Colab trial is their first run.
- Decision 30: the `data-v1` release was created and `setup.sh` now fetches everything from
  it. Tested locally: a reset run fetched all nine files, checksums matching, in 56 seconds,
  against 235 from the original sources.
- A local `quarto render --output-dir _book` with R hidden from Quarto (`QUARTO_R` pointed at
  a path that does not exist) succeeded for all seven chapters.
- Fixed on the maintainer's say-so: in `quality-control.qmd`, `@andrews2010fastqcto` was
  missing a space before "to", so the FastQC citation did not appear and the render warned
  about it.

**Switch-over is under way** (the maintainer said go on 2026-12-04). Steps are those of the
sequence in section 5.

Done and checked on 2026-12-04:

1. `main` as delivered (`20db7a0`) is tagged `delivered-2026`; the tag is pushed.
2. An empty `gh-pages` branch was pushed before anything else.
3. The branch name became `main` in the notebook's setup and reset cells, `colab/README.md`
   and the notebook link in `quality-control.qmd` (commit `fdfcbd7`).
4. The render check and the setup check both passed on that commit.
5. `main` was fast-forwarded to `fdfcbd7` and pushed. The publish workflow succeeded first
   time and `gh-pages` holds the converted book. Checked: its `quality-control.html` links to
   the notebook on `main` and has no `source package`; `setup.sh`, the lock file and the
   notebook are reachable at their `main` addresses; the live site still serves the
   delivered book from `main:/docs`.

6. The maintainer changed the Pages source to `gh-pages`. Checked: the live site serves the
   converted quality control chapter, with the notebook link on `main` and the four Colab
   screenshots.
7. `docs/` deleted from git; `output-dir: docs` removed from `_quarto.yml`, so a local
   `quarto render` writes to `_book/`; `CLAUDE.md` rewritten to describe the repo as it now
   is.

After that push the publish workflow succeeded again. Checked: all five chapter pages are
live, and the stale `Wrangling-genomics.pdf` that the first publish had copied from the old
`docs/` is gone from `gh-pages` and from the live site.

9. The `colab-conversion` branch was deleted, locally and on GitHub, after checking that
   `main` held everything on it.

8. The maintainer ran the setup cell from the notebook on `main`: it works.

Closing off, the same day: `README.md` was rewritten to describe the converted repo. The
maintainer accepted that the Colab screenshots show `colab-conversion` in the setup cell.

**Nothing remains for the conversion.** One thing to remember: when the notebook changes, a
browser tab that already has it open keeps the old copy, so tell students to open the link
afresh.

From now on every push to `main` republishes the live site.

Lesson text edited on 2026-12-04 (section 10, step 8; decision 36):

- `quality-control.qmd`: the `ssh`, `interactive` and `cp` section became "Get set up on the
  remote computer", in shell genomics' words, with three screenshots and a note that Colab
  computers are temporary; `source package` removed; the reports are downloaded with the
  notebook's cell (one screenshot); FastQC's time is "about three minutes"; listings now
  include `NexteraPE-PE.fa`, which the HPC listings did not show.
- `trimming.qmd`: `source package` removed; a sentence says setup put `NexteraPE-PE.fa`
  beside the reads; "two to three minutes"; listing refreshed.
- `variant-calling.qmd`: the "Option 1" heading is gone; three `source package` blocks
  removed; `bwa index` output is the maintainer's from Colab; 766 variants; bcftools 1.9 in
  the VCF header; IGV files come from the notebook's cell; the IGV tip is the callout in
  decision 21.
- `automation.qmd`: seven `source package` lines removed from the scripts as printed; the
  `~/.solutions` mentions removed; the solution's sentence corrected.
- `trimming.qmd`, `variant-calling.qmd` and `automation.qmd` each open with a reminder to
  re-run setup after a disconnect. The one in `automation.qmd` also says to unzip the
  reference genome again, which `run_variant_calling.sh` needs.
- Example output is from the CI walkthrough (run 47339599956) or the maintainer's trial.
  The Trimmomatic and `samtools flagstat` output already in the lesson matched it exactly.
- The book renders locally with no warnings.

Left as they are, by the maintainer's decision on 2026-12-04:

- Timings in the text are not chased. The book's "a few minutes" for setup, the notebook's
  "about two minutes" and the Trimmomatic loop's "about 12 minutes" all stay: the
  differences make no practical difference.
- The bonus exercise in `automation.qmd` stays. Students can edit the script in `nano` to
  point it at the full-size trimmed reads.
- The example VCF header in `variant-calling.qmd` stays the Carpentries' own, with only the
  version numbers changed.

`colab-setup.yml` and the render check both pass. First passing setup run: 47339599956.

Built on 2026-12-04 after decisions 31–35:

- `colab/setup.sh` finished: the trial's timings are gone apart from one total at the end.
- `colab/wrangling_genomics.ipynb`: a section "3. Download results to your own computer"
  with a cell for the FastQC reports (`fastqc_reports.zip`) and one for the IGV files
  (`igv_files.zip`). Each says what is missing if run too early.
- `colab/tests/lesson-walkthrough.sh` and `colab/tests/check-download-cells.py`.
- `.github/workflows/colab-setup.yml`, in an `ubuntu:24.04` container. Beyond what shell
  genomics checks, it checks tool versions as `student`, that the tools' directory is not on
  `student`'s path, and that setup fills in a `dc_workshop` left by shell genomics.

The maintainer's raw terminal output from the trial is in a file called `pastes` at the top
of the working copy. It is not in git.

Explore, agree, then build: when the maintainer chooses an approach, that settles a design
question. It is not a request to implement.

## 1. Goal

The course runs on the NBI HPC, which means creating an HPC account for every MSc student. The
goal is that students need no HPC account and no software installed: they follow a link from the
book to a Google Colab notebook, run one setup cell, and work in Colab's terminal, exactly as
they have just done in shell genomics.

## 2. Decisions

Taken by the maintainer. Decisions 1–14 date from 2026-12-03 and applied to both courses; 15–19
were taken on 2026-12-04 during the shell genomics switch-over.

1. **Google Colab for both courses.** A notebook with a setup cell that runs a setup script, then
   the Colab terminal.
2. **HPC induction content is dropped.** Students who need the HPC later go through the normal
   channels. Nothing needs relocating.
3. **No accounts generated by us.** Students sign in to Colab with a Google account of their own.
4. Superseded by decision 14.
5. **IGV files come out of Colab by download.** Students then use IGV on the desktop as now. This
   replaces mapping `\\tsl-hpc-data\HPC-Home` as a Windows drive. See section 6.
6. **Work on a branch; `main` stays as delivered** until the maintainer says the converted course
   is ready. GitHub Pages serves `docs/` from `main`, so anything pushed there changes the live
   site.
7. **Publish the way the upgraded sibling books do** (`danmaclean/database_skills`,
   `danmaclean/intro_to_stats`, and now shell genomics): one workflow renders on every pull
   request and non-main push and fails on any error; one renders on push to `main` and publishes
   to `gh-pages`. The rendered `docs/` folder leaves git.
8. **Switch-over order for publishing.** Merge to `main` with `docs/` still present; let the
   publish workflow build `gh-pages`; the maintainer changes the Pages source to `gh-pages`;
   only then delete `docs/`. The full sequence that worked is in section 5.
9. **CI also checks the Colab setup script**, by running it in a container and checking that the
   tools and data land where the lesson expects. It is a stand-in for Colab, not Colab.
10. **The setup script and notebook live in this repo**, in a `colab/` folder. No shared repo.
    While the work is on a branch, the notebook link and the setup script address name that
    branch, and change to `main` at switch-over.
11. **Setup puts the data straight into the home directory.** Students do not copy it from a
    shared location, so the lesson's `cp -r /tsl/data/dc_workshop/ ~` step is removed.
12. **Across sessions, students re-run setup and accept the loss.** A fresh Colab machine gets a
    fresh copy of the data; files made earlier are gone. No Google Drive, no checkpoints. Setup
    must not overwrite existing work when re-run on the same machine. Decided for shell
    genomics; **to be confirmed here** (question 3), because this course's outputs are larger
    and slower to recreate.
13. **Git on the conversion branch:** commit locally in small steps; push only when the
    maintainer says. The render check and any Colab trial need the branch pushed.
14. **Students work as an ordinary user called `student`**, home directory `/home/student`, and
    Colab's terminal logs in as that user. Notebook cells still run as root. Students arrive
    from shell genomics expecting exactly this.
15. **Students without a personal Google account** are told to sign up for one with their
    institutional email address, as in `database_skills`. No other fallback. Shell genomics
    words it: "You need a Google account to use it. If you would rather not use a personal one,
    you can sign up with your institutional email address." Use the same sentence here.
16. **No `naquiz` quizzes.** The books keep the Carpentries-style drop-down exercises and
    solutions.
17. **Tag the delivered version before switch-over.** Shell genomics used `delivered-2026`; use
    the same name here. The tag keeps the source and its rendered `docs/`; it does not keep the
    old site online.
18. **Screenshots come from the maintainer.** Claude cannot take them. In shell genomics the
    maintainer supplied full-window Colab screenshots and accepted that they show a profile
    photo and, in the setup cell, the conversion branch's address.
19. **Leftovers are removed on the conversion branch**: files that only served the old setup,
    and images no chapter uses. Confirm the list with the maintainer first (question 16).

Taken on 2026-12-04 in this repo's first session:

20. **The sidebar link to the genomics chatbot is removed** from `_quarto.yml`. The chatbot no
    longer exists; shell genomics removed its link too. Do it with the other `_quarto.yml`
    changes in section 10, step 3.
21. **The IGV "already installed" tip becomes a callout for a wider audience.** The courses may
    become the default for all of TSL, not only the MSc cohort. The callout says: on an MSc
    machine IGV should already be installed; otherwise, here is the download link.
22. **The HPC terminal screenshots that chapters still use stay for now.** When the lesson text
    is edited (section 10, step 8), ask the maintainer for replacements where they are needed.
    Unused images and other leftovers are reviewed and deleted together with the maintainer
    (decision 19, question 16).
23. **Section 10 is the order of work**, and this spec and `CLAUDE.md` are committed on
    `colab-conversion`, not on `main`.
24. **This repo's `setup.sh` repeats the base steps** (create `student`, install `nano`, `less`
    and the manual pages, set the terminal login). It does not fetch shell genomics' script, so
    a change there cannot break this course. Settles question 13.
25. **The PDF format is dropped**; the book is HTML only, as in shell genomics. Settles
    question 14.
26. **The book renders with Quarto alone, no R.** R was a holdover from first writing the book
    in RStudio. Still to be confirmed by the first CI render, since R is installed on the
    machine used so far. Settles question 15.
27. **Remove `renv/`, `renv.lock`, `.Rprofile`, `variant-calling.ipynb` and `cover.png`.** The
    notebook is thought to be a mistaken render of the chapter; `cover.png` was a marker graphic
    for a PDF long gone. No `.qmd`, `_quarto.yml` or `README.md` refers to any of them (checked
    2026-12-04). The `.Rproj` file stays, as in shell genomics. The six unused images are not
    covered by this decision. Settles question 16 except for the images.
28. **Tool versions: the nearest to the HPC set that bioconda has.** FastQC 0.11.8, Trimmomatic
    0.39, bwa 0.7.8 (in place of 0.7.5, which bioconda lacks; the maintainer expects no
    difference at this scale), samtools 1.9, bcftools 1.9. The maintainer said "bwa 0.7.8 is
    fine"; that the other four stay at the HPC versions is this session's reading of it.
    Settles question 6, provided the trial shows these old builds run on Colab. If they do
    not, fall back to current versions.
29. **Design of the minimal trial** (section 10, step 4), agreed: `colab/setup.sh` repeats the
    shell genomics base steps, installs the tools with micromamba from a lock file as
    `databases_colab` does, puts them on `student`'s path through `/etc/profile.d/`, fetches
    the full-size reads from ENA with MD5 checks plus the reference genome, the subsampled
    reads and `NexteraPE-PE.fa`, and prints how long each step took.
    `colab/wrangling_genomics.ipynb` follows the shell genomics layout with one setup cell
    naming `colab-conversion`. No CI check and no download cells until the trial has settled
    questions 5, 18 and 19.
30. **The data is hosted in a GitHub release of this repo, and setup fetches all of it from
    there.** Release `data-v1`, created 2026-12-04, holds unchanged copies of the six read
    files, `ecoli_rel606.fasta.gz`, `sub.tar.gz` and `NexteraPE-PE.fa`; its notes give each
    file's original source and checksum. Reasons: ENA was slow and refused a request during
    testing, and one source that setup already depends on is better than four. The chapter
    text can still say the data come from ENA. No fallback to the original sources: this
    session's choice, as a second path would only ever run on a bad day; the maintainer has
    not ruled on it. New data means a new release (`data-v2`), never changed files in an old
    one.

Taken on 2026-12-04 after the Colab trial (section 8):

31. **Full-size reads for quality control and trimming.** Settles question 5.
32. **Loss of work across sessions is accepted**, as in shell genomics: decision 12 is
    confirmed for this course. Settles question 3.
33. **FastQC reports leave Colab the way the IGV files do**: a notebook cell zips the six HTML
    reports and downloads the zip file. Settles question 4.
34. **Re-running setup leaves each of the three data folders alone if it exists**; the reset
    cell replaces all three. Nothing else in `dc_workshop` is touched either way. Settles
    question 19.
35. **The CI check fetches all the data from the release each time**, and its walkthrough runs
    FastQC on all six files, Trimmomatic on one sample (not the loop), the whole variant
    calling chapter, and `run_variant_calling.sh` on the small reads. It runs only when
    `colab/` changes. Settles question 18.
36. **Lesson text** (2026-12-04): the HPC terminal screenshots are replaced by text output,
    not by new screenshots; both mentions of `~/.solutions/wrangling-solutions/` in
    `automation.qmd` are removed; and the garbled sentence in that chapter's solution
    ("SRR2584866 from generation 766 mutations") is corrected.

## 3. Design principles

- **Change the lesson text as little as possible.** It is Carpentries-derived. The commands
  students type stay the same wherever the platform allows. Only "how to get to a shell", "how
  to get the data", "how to load the tools" and "how to get files out" change. Flag unrelated
  problems rather than fixing them unasked.
- **One setup step.** Open the notebook, run one cell, open the terminal. Setup is safe to
  re-run.
- **Reproducible installs.** Tools come from an exact lock file, as in
  `danmaclean/databases_colab` (micromamba plus a lock file), with checksums on downloads.
- **Feel like the same course as shell genomics**: same user, same notebook layout and wording,
  same way of linking from the book, same style of example output.
- **The live site is not disturbed** until switch-over.
- **Record what is verified.** Colab cannot be tested from a Claude session (it needs a Google
  login). Anything about its behaviour stays in section 8 until the maintainer has tried it.
  Add a date to each recorded decision.

## 4. Options considered and set aside

| Option | Why not |
|---|---|
| v86 (Linux emulated in the web page) | 32-bit, 3–10x slower than native, unsuited to these tools and data |
| sandbox.bio | Someone else's content and uptime; no bwa, FastQC or Trimmomatic |
| WebVM / CheerpX | Proprietary engine; academic use needs a paid licence |
| JupyterLite terminal | "bash-like", not bash |
| biowasm | Runs individual tools, not a shell |
| webR / `quarto-live` | Runs R and Python, not bash |
| Replacing FastQC or Trimmomatic with other tools | Only needed for the browser-emulator route |
| Showing IGV inside the notebook | Would replace the desktop IGV walkthrough and its screenshots; the widget's Colab support is unchecked |

## 5. What shell genomics built, and what it taught us

All of this is in `TeamMacLean/tsl-shell-genomics` on `main`. Copy the pattern; adapt the
content.

### The pieces

| File there | What it does |
|---|---|
| `colab/setup.sh` | Installs `nano`, `less` and the manual pages; creates `student`; fetches the data into the home directory with SHA-256 checks; leaves an existing copy alone unless a reset variable is set; makes the terminal log in as `student` |
| `colab/shell_genomics.ipynb` | Short introduction; "1. Run the setup" with one code cell; "2. Open the terminal"; "If something goes wrong" with a reset cell |
| `colab/tests/lesson-walkthrough.sh` | Runs the lesson's non-interactive commands as `student` and checks the results. Its transcript was the source of the example output in the chapters |
| `colab/README.md` | What the folder is, the notebook link, where the branch name appears |
| `.github/workflows/render.yml` | Render check on pull requests and non-main pushes. Quarto 1.6.32 |
| `.github/workflows/publish.yml` | Render and publish to `gh-pages` on push to `main` |
| `.github/workflows/colab-setup.yml` | Runs `setup.sh` as root in an `ubuntu:22.04` container, then the walkthrough as `student`. Only triggers when `colab/` or the data change |

### How the setup script works (read it before writing this one)

- The cell is `!curl -fsSL <raw GitHub address of setup.sh> | SHELLGEN_REF=<branch> bash`.
  The reset cell adds `SHELLGEN_RESET=1`.
- It prints four numbered steps, then `Ready:` and a list of what it found. The book tells
  students setup is finished when they see `Ready`.
- The terminal logs in as `student` through a line in root's `~/.bashrc`: an interactive root
  shell does `exec su - student`. Confirmed on Colab.
- **`su - student` resets `PATH`.** Tools installed for this course must be on the path of a
  login shell for `student`, for example through `/etc/profile.d/`, not only on root's. The same
  goes for anything `micromamba` needs activated.
- Minimised Ubuntu images tell dpkg to leave out manual pages and replace `man` with a stub
  that exits 0 without finding a page. The script undoes both; the CI check tests for the page
  file itself, not `man`'s exit status.
- When not run as root it skips the root-only steps, so the data step can be tested locally.

### Confirmed on Colab by the maintainer (2026-12-03 and 2026-12-04)

- The terminal is available on a free account, opened from a **Terminal** button at the bottom
  left. It opens as a panel beside the notebook.
- With the setup above, the prompt is `student@<id>:~$` and `pwd` shows `/home/student`.
- Tab completion, `history`, `!N`, `nano`, `less` and `man` work in the terminal.
- File permissions behave normally for `student`.
- `wget` is at `/usr/bin/wget`; an 8 MB file from `ftp://ftp.ensemblgenomes.org/` downloaded in
  about a second.
- The warning for a notebook loaded from GitHub offers "Run anyway".
- Colab's file browser can reach `/home/student`, and files can be downloaded from it.
- Setup for shell genomics took 44 seconds in the maintainer's screenshot.
- **A browser tab that already has the notebook open keeps the old copy** after the notebook
  changes on GitHub. Open the link afresh for every trial, and tell students to do so.

### The switch-over sequence that worked (2026-12-04)

1. Tag `main` as `delivered-2026` and push the tag.
2. **Push an empty `gh-pages` branch.** `quarto publish gh-pages` will not create it; in shell
   genomics the first publish run failed for this reason.
3. Change the branch name to `main` in the notebook's code cells, `colab/README.md` and the
   notebook link in the book. From this commit until step 5 the notebook on the branch does
   not work.
4. Push the branch; wait for the checks.
5. Fast-forward `main` to the branch and push. The publish workflow builds `gh-pages`. The live
   site still shows the old book.
6. The maintainer changes Settings → Pages to `gh-pages`, `/ (root)`.
7. Check the live site. Then delete `docs/` from git **and remove `output-dir: docs` from
   `_quarto.yml`**, so a local render writes to `_book/` (already in `.gitignore`) and does not
   recreate `docs/`.
8. The maintainer runs the notebook once from the live link.
9. Update `CLAUDE.md` to describe the repo as it now is; delete the conversion branch.

### Working notes

- In the shell genomics clone, `gh` resolved to the `upstream` fork by default. This clone has
  the same two remotes (`origin` TeamMacLean, `upstream` clarajegousse), so pass
  `-R TeamMacLean/tsl-wrangling-genomics` to `gh`.
- In zsh, write `"${var}:refs/..."`, not `$var:refs/...`: `:r` is a modifier.

## 6. Wrangling genomics: this repo's scope

### As it stands

Checked on 2026-12-04 by reading the repo and its GitHub settings, unless marked otherwise.

- Quarto book, about 1,900 lines. Chapters: `index`, `intro`, `quality-control`, `trimming`,
  `variant-calling`, `automation`, `references`.
- `_quarto.yml`: `output-dir: docs`, an HTML and a `pdf` format, `editor: visual`. No `engine`
  line.
- **No chapter has an executable code chunk** (no ```` ```{ ```` fence in any `.qmd`). So the book
  should render with Quarto alone, as shell genomics does. Not yet confirmed by rendering
  without R.
- `variant-calling.ipynb` sits beside `variant-calling.qmd` and is not in the chapter list.
  What it is for is not known.
- `renv/`, `renv.lock` (377 bytes) and `.Rprofile` are present. With no executable chunks they
  are probably leftovers.
- No lesson data in the repo. No CI. Only a `main` branch; no tags. Pages serves `main:/docs`.
  Actions has write permission, so the publish workflow will be able to push.
- Tools, loaded with `source package …` inside an `interactive` session: FastQC 0.11.8,
  Trimmomatic 0.39, bwa 0.7.5, samtools 1.9 (including `tview`), bcftools 1.9, `vcfutils.pl`.
  There are twelve `source package` lines across the chapters.
- Data, copied with `cp -r /tsl/data/dc_workshop/ ~`:
  - `data/untrimmed_fastq/`: six gzipped FASTQ files, about 1.27 GB in total
  - `data/ref_genome/ecoli_rel606.fasta.gz`. It arrives gzipped: `variant-calling.qmd` has
    students run `gunzip ecoli_rel606.fasta.gz`, so setup must deliver it gzipped under that
    name (the NCBI file is called `GCA_000017985.1_ASM1798v1_genomic.fna.gz`). Checked
    2026-12-04
  - `data/trimmed_fastq_small/`: subsampled reads; the whole variant-calling chapter and the
    automation script already run on these
- Only quality control and trimming use the full-size reads. The lesson quotes, on the HPC:
  about five minutes for FastQC on all six files, about two minutes for Trimmomatic on one
  sample, about twelve for the loop.
- HPC references by chapter (lines matching `source package`, `interactive`, `/hpc-home`,
  `/tsl/data`, `ssh`, `HPC` and similar): `quality-control` 14, `trimming` 8, `automation` 7,
  `variant-calling` 4, `index` and `intro` 0.

### What changes

| Where | Now | After |
|---|---|---|
| `quality-control.qmd`, start | `ssh`, `interactive`, `cp -r /tsl/data/dc_workshop/ ~` | Open the notebook, run setup, open the terminal. Reuse the shell genomics wording and its three kinds of screenshot. Setup has already put `dc_workshop` in the home directory |
| Every chapter | `source package <tool>` and its `loaded /nbi/software/…` output | Remove: tools are already on the path |
| `quality-control.qmd`, viewing FastQC reports | Through the mapped Windows drive | Download from Colab (question 4) |
| `variant-calling.qmd`, IGV | Transfer through the mapped Windows drive | One notebook cell zips the four files and downloads them; the rest of the IGV walkthrough is unchanged |
| `trimming.qmd`, `automation.qmd` | Adapter file `NexteraPE-PE.fa` used from the working directory | Setup must put it where the lesson expects it |
| Example output throughout | `/hpc-home/[username]`, `TSL_20`, HPC timings, tool versions | Rewrite to match Colab, from a real transcript |
| `variant-calling.qmd`, "Setting up" | Heading "Option 1: Copy from shared directory on the HPC", with no Option 2 | Reword the heading; the text under it says the files were copied in the previous section |
| `variant-calling.qmd`, IGV tip | "IGV is already installed on your computer" | A callout: on an MSc machine it should be preinstalled; otherwise a download link (decision 21) |
| `_quarto.yml` | Sidebar link to the genomics chatbot | Remove (decision 20) |
| `images/` | See "Images" below | Replace or remove (decisions 19 and 22) |

### Images

As of 2026-12-04, after the lesson text was edited. Every image in `images/` is used by a
chapter, and every image a chapter refers to exists (checked by script).

| Image | Used in | Notes |
|---|---|---|
| `ipynb_in_colab.png`, `ready.png`, `terminal.png`, `download_cells.png` | `quality-control.qmd` | Colab screenshots from the maintainer, 2026-12-04, with alt text. They show `colab-conversion` in the setup cell, and "about two minutes" for setup |
| `pipeline.png`, `fastqc-good.png`, `fastqc-bad.png` | `quality-control.qmd` | Unchanged |
| `sam_bam.png`, `sam_bam3.png`, the four `igv-*.png` | `variant-calling.qmd` | Unchanged. The IGV screenshots were not reviewed |

Removed on the branch: six images no chapter used, and five HPC or Windows-drive screenshots
replaced by text output or by the notebook's download cell (`fastqc-help.png`,
`fastqc-output.png`, `unzip-fastqc-output-file.png`, `cat-fastqc-summary.png`,
`transfer-results-to-local.png`).

### Joining up with shell genomics

- Same user, `student`, and the same terminal login.
- Wrangling's notebook starts on a fresh Colab machine, so its setup must do everything a
  student needs by itself: create `student`, install `nano`, `less` and the manual pages, as
  well as the tools and data for this course. How to share that with shell genomics is
  question 13.
- Shell genomics' last chapter (`organisation.qmd`) has students create `~/dc_workshop` with
  `docs`, `data` and `results` inside. That is gone on a fresh machine, and setup here creates
  `~/dc_workshop` itself. If a student runs this setup on the same machine as shell genomics,
  setup must add to an existing `dc_workshop`, not replace or refuse it.
- Shell genomics' data (`~/shell_data`) is not needed here, as far as has been checked.

### IGV detail

IGV needs four files, and the index must sit in the same folder as the BAM:

- `data/ref_genome/ecoli_rel606.fasta`
- `results/bam/SRR2584866.aligned.sorted.bam`
- `results/bam/SRR2584866.aligned.sorted.bam.bai` (the lesson already runs `samtools index`)
- `results/vcf/SRR2584866_final_variants.vcf`

Agreed: a simple download. Proposed mechanism: a notebook cell that bundles the four into one
zip, so students cannot forget the index. Notebook cells run as root and can read
`/home/student`. Colab's file browser (right-click, Download) gets a sentence as the general way
to get any file out.

### Public sources for the data

Since decision 30 setup fetches copies of these from the `data-v1` release, not from the
sources themselves. This section is the record of where the copies came from.

Checked on 2026-12-03 by requesting the first kilobyte of each.

| Data | Source | Notes |
|---|---|---|
| Untrimmed reads, runs SRR2589044, SRR2584863, SRR2584866 | ENA, `ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/…` | Reachable over `http://` and `ftp://`; `https://` refused the connection. Sizes and MD5 sums are available from the ENA file report API |
| Reference genome | NCBI, `GCA_000017985.1_ASM1798v1_genomic.fna.gz` | 1.4 MB compressed |
| Subsampled trimmed reads | figshare, `https://ndownloader.figshare.com/files/14418248` (`sub.tar.gz`) | The Carpentries' own copy |
| `run_variant_calling.sh` | `datacarpentry/wrangling-genomics`, `gh-pages` branch, `files/` | Already linked from `automation.qmd` |
| `NexteraPE-PE.fa` | `usadellab/Trimmomatic`, `adapters/` | Also ships with a conda install of Trimmomatic |

ENA file report for the six read files, fetched 2026-12-04 (sizes in bytes, then MD5). The
total is 1,271,826,978 bytes. Each sits at
`ftp.sra.ebi.ac.uk/vol1/fastq/SRR258/00N/<run>/<file>`, where N is the run's last digit.

| File | Bytes | MD5 |
|---|---|---|
| `SRR2589044_1.fastq.gz` | 129138426 | `21476c1587a76d4160b346fa3668561c` |
| `SRR2589044_2.fastq.gz` | 134214678 | `631c06c60f81e7766eb548b57b37ed26` |
| `SRR2584863_1.fastq.gz` | 183292913 | `4a1529a4165970302d6d8cb50b6e7a43` |
| `SRR2584863_2.fastq.gz` | 191090316 | `33492a66dcc95c3f8fc847b41d2c8ceb` |
| `SRR2584866_1.fastq.gz` | 323891149 | `8e13edae2126bdaa6afe6a8e9871ec80` |
| `SRR2584866_2.fastq.gz` | 310299496 | `b2eec14b37fa6963e90682a52f9e6174` |

The other files, fetched 2026-12-04:

| File | Bytes | SHA-256 | Notes |
|---|---|---|---|
| `GCA_000017985.1_ASM1798v1_genomic.fna.gz`, from `https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/000/017/985/GCA_000017985.1_ASM1798v1/` | 1375449 | `070a03fc2e2813853d5327608ee3ebcb4b0b2fe7faa239169921b3362b24adfa` | First line is `>CP000819.1 Escherichia coli B str. REL606, complete genome`, as the lesson expects |
| `sub.tar.gz`, figshare | 115114554 | `0b5ac76b6dd9b6a930fdae90b4e8397fae01a368d1503a6f477b5e6971b89d3d` | Unpacks to `sub/` holding six `*.trim.sub.fastq` files, 55–60 MB each, uncompressed; setup renames `sub` to `trimmed_fastq_small`. A `HEAD` request gets 403, a `GET` works |
| `NexteraPE-PE.fa`, `usadellab/Trimmomatic` `main`, `adapters/` | 12 lines | `a35ca3326e0a999a7124b26e107fe64f751d521817efece751c49b9861f698f6` | Could instead be copied from the conda install of Trimmomatic |

Not checked: whether these match the HPC copy in `/tsl/data/dc_workshop/` file for file, and
what else that directory contains. The maintainer has HPC access; a listing with checksums
would settle it.

## 7. Open questions

For the maintainer. Numbers 13–15 and most of 16 were settled on 2026-12-04 in this repo.
Numbers 1, 2 and 7–12 were settled during the shell genomics conversion and
are now decisions; the numbering is kept so old references still work.

3. (Recommended 2026-12-04, after the trial: accept the loss. A fresh start costs two minutes
   of setup, and the variant calling and automation chapters run on the small reads that
   setup provides, so they do not need the earlier chapters' output.)
   **Loss of work across sessions** (decision 12). Accept it here too? If the course runs over
   more than one sitting, a student who is disconnected loses FastQC, trimming and alignment
   results. Options: accept; have setup offer a "catch-up" that fetches or regenerates
   intermediate results; or keep the work small enough to redo quickly (see question 5).
4. **FastQC reports.** Proposed: the same download mechanism as IGV, a notebook cell that zips
   and downloads the HTML reports. Not yet confirmed. The lesson also unzips the reports in the
   terminal, which is unaffected.
5. (Recommended 2026-12-04, after the trial: full-size. Setup fetches them in 20 seconds,
   and FastQC and Trimmomatic take about as long as the lesson already says.)
   **Full-size or subsampled reads for quality control and trimming?** Depends on how long
   fetching 1.27 GB, FastQC and Trimmomatic take on a free Colab machine. Needs a trial
   (section 8). If subsampled, the data needs a public home (Zenodo, for example) and the
   example output changes.
6. Settled 2026-12-04, subject to the trial: decision 28. As first asked: **Tool versions.** Match the HPC versions the lesson shows (bwa 0.7.5 and samtools 1.9 are
   old, and may not be installable from bioconda alongside the others) or use current ones and
   update the example output.
    Checked 2026-12-04 against the bioconda package index, and by asking `mamba` to solve for
    linux-64 without installing anything. A successful solve shows the packages can be
    installed together; it does not show that they run.
    - bioconda has no bwa 0.7.5. The nearest are 0.7.4 and 0.7.8.
    - FastQC 0.11.8, Trimmomatic 0.39, bwa 0.7.8, samtools 1.9 and bcftools 1.9 solve together:
      89 packages, about 275 MB to download.
    - Current versions (FastQC 0.13.0, Trimmomatic 0.42, bwa 0.7.19, samtools and bcftools
      1.25) solve together: 92 packages, about 259 MB.
    - So the exact HPC set is not available whatever is chosen, and some example output
      changes either way.
13. Settled 2026-12-04: decision 24.
14. Settled 2026-12-04: decision 25.
15. Settled 2026-12-04: decision 26. The first CI render is the confirmation.
16. Settled 2026-12-04: decision 27, and the six images no chapter used were removed the same
    day on the maintainer's go-ahead.
17. **Switch-over timing.** When the converted course replaces the delivered one.
18. **How the CI check gets the data** (raised 2026-12-04). Shell genomics keeps its 104 KB of
    data in the repo, so its check is quick and self-contained. Here setup fetches about
    1.27 GB from ENA, and a full walkthrough would run FastQC and Trimmomatic on it. Options:
    do all of that on every `colab/` push; give setup a reduced mode for CI (a small sample of
    the data, the full tool install); or cache the downloads. Depends on question 5.
    Easier since decision 30: a GitHub runner fetching 1.4 GB from a GitHub release should take
    well under a minute, so fetching it all each time may be acceptable. What remains is how
    much of the slow lesson commands the walkthrough runs.
19. **What "do not overwrite existing work" means here** (raised 2026-12-04). Shell genomics
    skips the data step if `shell_data` exists. Here setup must add to an existing
    `~/dc_workshop` (section 6), and students `gunzip` files in place
    (`SRR2584863_1.fastq.gz`, `ecoli_rel606.fasta.gz`), so a check for each file would fetch
    those again. Suggested: decide for each data folder (`untrimmed_fastq`, `ref_genome`,
    `trimmed_fastq_small`), leaving any that exists alone unless reset.

## 8. Not yet verified

To be settled by trials on a free Colab machine, run by the maintainer. Move rows to a dated
"verified" list as they are settled.

| Assumption | Source | Why it matters |
|---|---|---|
| Free-tier limits: about 12 GB RAM, about 100 GB disk, 90-minute idle timeout, 12-hour maximum | Third-party pages; Google does not publish limits | Session planning; question 3 |
| The public data matches the HPC copy | Matches for SRR2589044, by Trimmomatic's read counts (2026-12-04). The other two samples and the small reads are unchecked | Example output |

### Verified by the maintainer's Colab trial, 2026-12-04 (first part)

Run from `colab-conversion` with `colab/wrangling_genomics.ipynb`, data from the `data-v1`
release.

- **Setup took 119 seconds on a fresh machine**: 40 for `nano`, `less`, `unzip` and the manual
  pages, 57 for the tools, 20 for all the data (each read file took 1 to 4 seconds from the
  release), 1 for the rest.
- All the tools start and report the versions in decision 28, when asked as `student` in a
  login shell: FastQC v0.11.8, Trimmomatic 0.39, bwa 0.7.8-r455, samtools 1.9, bcftools 1.9;
  `vcfutils.pl` is at `/usr/local/bin/vcfutils.pl`. Whether bwa, samtools and bcftools do
  real work correctly is step 7 of the trial, still to come.
- Setup works end to end: the terminal logs in as `student`, `which fastqc` gives
  `/usr/local/bin/fastqc` (the launcher), and FastQC runs.
- Colab's image is **Ubuntu 24.04.5 LTS**, not 22.04. The CI check should use `ubuntu:24.04`.
- The machine has 2 processors, 12 GB of memory (11 available) and a 108 GB disk with 106 GB
  free.
- Colab has a Java of its own at `/usr/bin/java` and a Python at `/usr/local/bin/python`. The
  launchers put the course tools' own Java and Python first, so these are not the ones used.
- `time fastqc *.fastq*` on the six full-size files: **2 minutes 56 seconds** (the lesson
  quotes about five minutes on the HPC).
- The first attempt at the Trimmomatic command failed because of the paste, not the tools:
  the several-line command picked up stray characters. Typed again, it ran.
- `time trimmomatic PE …` on SRR2589044, the smallest sample: **2 minutes 35 seconds** (the
  lesson quotes about two minutes on the HPC). Its summary line is identical to the one in
  `trimming.qmd`: 1107090 read pairs, 885220 both surviving (79.96%). So for this sample the
  public data matches the HPC copy.
- By size, the loop over all three samples should take about 12 to 13 minutes, the same as
  the lesson quotes. Estimated, not run.
- `unzip` works on a FastQC zip.
- The old tools do real work on Ubuntu 24.04: `bwa index` 3 seconds, `bwa mem` on the small
  SRR2584866 reads 16 seconds, then `samtools view`, `sort` and `index`, `bcftools mpileup`
  and `call`, and `vcfutils.pl varFilter`, all without error.
- The filtered VCF has **766** variants. `variant-calling.qmd` says 765, from bwa 0.7.5 on
  the HPC. The example output needs the new number.
- `samtools tview` draws and its keys work in the Colab terminal.
- The IGV files: BAM 30 MB, index 13 KB, VCF 99 KB, reference 4.5 MB unzipped. About 35 MB
  before zipping.

Not covered by this trial: the download cells (not built yet), the Trimmomatic loop, the
automation chapter's scripts, a re-run of setup on Colab, and a disconnect.

### Verified by the maintainer's full Colab trial, 2026-12-04

Run from `colab-conversion` after the CI check passed. The maintainer reports all as expected:

- Setup ran; the lesson's commands and `run_variant_calling.sh` ran.
- Both download cells start a browser download, with no prompt about allowing downloads.
  Both zip files hold real files with proper contents. So `google.colab.files.download`
  works as recalled.
- Re-running the setup cell left work alone; the reset cell behaved as decided.

Not reported in detail, so not recorded as checked: what the FastQC cell prints when run
before there are reports, and loading the four files into IGV.

## 9. Out of scope

- Any change to what the course teaches beyond what the platform forces.
- Replacing FastQC or Trimmomatic with other tools.
- HPC induction material.
- Quizzes (decision 16).
- The other books linked from `danmaclean/data_science`, including shell genomics.

## 10. Order of work

1. Create the conversion branch, `colab-conversion`. Everything below happens there.
2. Settle questions 13–16 with the maintainer. They need no trial. Done 2026-12-04.
3. Publishing: adjust `_quarto.yml` as decided, add the render and publish workflows, push when
   the maintainer says, and confirm the render check passes. Done 2026-12-04.
4. Draft a minimal setup script and notebook that installs the tools and fetches the full-size
   data, so the maintainer can run the timing trial for questions 5 and 6. Record the results
   in section 8. Done 2026-12-04.
5. Settle questions 3–6, 18 and 19 in the light of the trial.
6. Finish the setup script, the notebook (including the IGV and FastQC download cells), the CI
   check and a lesson walkthrough test. Done 2026-12-04.
7. Maintainer runs a full Colab trial. Record results. Done 2026-12-04.
8. Edit the lesson text to match, using real output from the walkthrough and the trial. The
   maintainer supplies screenshots. Done 2026-12-04, subject to the maintainer's read-through.
9. Switch-over, in the sequence in section 5, when the maintainer decides.
