# Colab setup for Wrangling genomics

Students run the course in Google Colab: they open the notebook, run its setup cell, and work in
Colab's terminal, as they did in the shell genomics course.

| File | What it is |
|---|---|
| `wrangling_genomics.ipynb` | The notebook students open. One setup cell, instructions to open the terminal, and two cells that download results (the FastQC reports, and the files for IGV) as zip files |
| `setup.sh` | Run by the setup cell. Installs `nano`, `less`, `unzip` and the manual pages, creates an ordinary user called `student`, installs the tools, puts the lesson data in `/home/student/dc_workshop/data`, and makes Colab's terminal log in as that user |
| `environment.yml` | The tools and their versions |
| `wrangling-linux-64.lock` | The exact packages `setup.sh` installs, made from `environment.yml` |
| `make-lock.sh` | Remakes the lock file. Needs `mamba` or `micromamba` |
| `tests/lesson-walkthrough.sh` | Runs the lesson's non-interactive commands as `student` and checks the results. Its transcript is the source for the example output in the chapters |
| `tests/check-download-cells.py` | Runs the notebook's two download cells with a stand-in for Colab's download, and checks what is in each zip file |

Open the notebook in Colab:
<https://colab.research.google.com/github/TeamMacLean/tsl-wrangling-genomics/blob/main/colab/wrangling_genomics.ipynb>

## The branch name appears in three places

The branch name, `main`, is in the link above, in the two code cells of the notebook that run
`setup.sh` (the setup cell and the reset cell), and in the notebook link in `quality-control.qmd`.
To trial a change from another branch, change the first three to that branch's name, and change
them back before merging.

## Testing

`.github/workflows/colab-setup.yml` runs `setup.sh` in an `ubuntu:24.04` container as root, checks
the result, checks that a re-run keeps a student's work and that a reset replaces the data, then
runs `tests/lesson-walkthrough.sh` as `student` and `tests/check-download-cells.py` as root. It
takes about a quarter of an hour. Colab's image was Ubuntu 24.04 when checked on 2026-12-04, but
the container is not Colab: the terminal and the browser downloads can only be checked by opening
the notebook.

## How the tools are installed

`setup.sh` installs the packages listed in the lock file into `/opt/wrangling` with micromamba, the
method used by `danmaclean/databases_colab`. It then writes a small launcher in `/usr/local/bin`
for each command the lesson types (`fastqc`, `trimmomatic`, `bwa`, `samtools`, `bcftools`,
`vcfutils.pl`). The launcher runs the real program with `/opt/wrangling/bin` first on its path, so
FastQC and Trimmomatic find the Java and Python they were installed with. The terminal's own path
is not changed, so `curl`, `python` and the rest stay the system's.

To change a version, edit `environment.yml`, run `bash make-lock.sh` and commit both files.

## Where the data comes from

`setup.sh` fetches all of it from one place, the
[`data-v1` release](https://github.com/TeamMacLean/tsl-wrangling-genomics/releases/tag/data-v1) of
this repository. The release holds unchanged copies of files published elsewhere, so that setup
does not depend on several outside services being up, and fast, at the start of a class.

| Folder in `dc_workshop/data` | Files in the release | Original source |
|---|---|---|
| `untrimmed_fastq` | Six `SRR…fastq.gz` files of reads, 1.3 Gb | European Nucleotide Archive, runs SRR2589044, SRR2584863 and SRR2584866 |
| `untrimmed_fastq` | `NexteraPE-PE.fa` | The Trimmomatic repository at tag `v0.39` |
| `ref_genome` | `ecoli_rel606.fasta.gz` | The *E. coli* REL606 genome from NCBI, renamed |
| `trimmed_fastq_small` | `sub.tar.gz` | The Carpentries' subsampled reads, from figshare |

Every download is checked against a checksum written in `setup.sh`; for the reads these are the
MD5 sums the European Nucleotide Archive publishes. Each download is tried up to five times, and
if setup still stops part-way, running it again keeps the files that had arrived. A folder that
already exists is left alone unless `WRANGLE_RESET=1` is set.

To change the data, make a new release (`data-v2`) and change the address and checksums in
`setup.sh`. Do not replace files in an existing release: older copies of the script expect them.

## Running locally

To run the data step from a checkout (everything else is skipped unless you are root). It
downloads 1.4 Gb:

```bash
HOME=/some/empty/dir WRANGLE_BASE="file://$PWD" bash colab/setup.sh
```
