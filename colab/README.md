# Colab setup for Wrangling genomics

Students run the course in Google Colab: they open the notebook, run its setup cell, and work in
Colab's terminal, as they did in the shell genomics course.

**This is a trial version**, built to measure how long setup and the lesson's slow commands take on
Colab (`CONVERT_SPEC.md`, decision 29). There is no CI check of it yet.

| File | What it is |
|---|---|
| `wrangling_genomics.ipynb` | The notebook students open. One setup cell, then instructions to open the terminal |
| `setup.sh` | Run by the setup cell. Installs `nano`, `less`, `unzip` and the manual pages, creates an ordinary user called `student`, installs the tools, puts the lesson data in `/home/student/dc_workshop/data`, and makes Colab's terminal log in as that user |
| `environment.yml` | The tools and their versions |
| `wrangling-linux-64.lock` | The exact packages `setup.sh` installs, made from `environment.yml` |
| `make-lock.sh` | Remakes the lock file. Needs `mamba` or `micromamba` |

Open the notebook in Colab:
<https://colab.research.google.com/github/TeamMacLean/tsl-wrangling-genomics/blob/colab-conversion/colab/wrangling_genomics.ipynb>

## The branch name appears in three places

The branch name, `colab-conversion`, is in the link above and in both code cells of the notebook.
At switch-over all three change to `main`, as does the notebook link in the book once there is one.

## How the tools are installed

`setup.sh` installs the packages listed in the lock file into `/opt/wrangling` with micromamba, the
method used by `danmaclean/databases_colab`. It then writes a small launcher in `/usr/local/bin`
for each command the lesson types (`fastqc`, `trimmomatic`, `bwa`, `samtools`, `bcftools`,
`vcfutils.pl`). The launcher runs the real program with `/opt/wrangling/bin` first on its path, so
FastQC and Trimmomatic find the Java and Python they were installed with. The terminal's own path
is not changed, so `curl`, `python` and the rest stay the system's.

To change a version, edit `environment.yml`, run `bash make-lock.sh` and commit both files.

## Where the data comes from

| Folder in `dc_workshop/data` | Source |
|---|---|
| `untrimmed_fastq` | Six files of reads from the European Nucleotide Archive, 1.3 Gb, and `NexteraPE-PE.fa` from the Trimmomatic repository at tag `v0.39` |
| `ref_genome` | The *E. coli* REL606 genome from NCBI, saved as `ecoli_rel606.fasta.gz` |
| `trimmed_fastq_small` | The Carpentries' subsampled reads, from figshare |

Every download is checked against a checksum written in `setup.sh`. A folder that already exists is
left alone unless `WRANGLE_RESET=1` is set. Each download is tried up to five times, because
the European Nucleotide Archive sometimes refuses a request and accepts it moments later. If setup
still stops part-way, running it again keeps the files that had arrived.

## Running locally

To run the data step from a checkout (everything else is skipped unless you are root). It
downloads 1.4 Gb:

```bash
HOME=/some/empty/dir WRANGLE_BASE="file://$PWD" bash colab/setup.sh
```
