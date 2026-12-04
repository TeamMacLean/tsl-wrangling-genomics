# TSL wrangling and processing data for genomics

A short course on read quality control, trimming and variant calling at the command line, adapted
from the [Data Carpentry wrangling-genomics lesson](https://datacarpentry.org/wrangling-genomics/)
for The Sainsbury Laboratory (TSL). It follows on from
[TSL shell genomics](https://teammaclean.github.io/tsl-shell-genomics/).

**Read the course:** <https://teammaclean.github.io/tsl-wrangling-genomics/>

## Taking the course

You need a web browser and a Google account. Nothing has to be installed, and no HPC account is
needed. The course runs on [Google Colab](https://colab.research.google.com/): the first practical
chapter links to a
[notebook](https://colab.research.google.com/github/TeamMacLean/tsl-wrangling-genomics/blob/main/colab/wrangling_genomics.ipynb)
with one setup cell, which installs the tools and fetches the data in a few minutes. After that you
work in Colab's terminal.

To view the alignments at the end you also need [IGV](https://igv.org/) on your own computer.

## What is in this repository

| Path | What it is |
|---|---|
| `*.qmd`, `_quarto.yml`, `images/` | The book, written in [Quarto](https://quarto.org/) |
| `colab/` | The Colab notebook, its setup script and tests. See [`colab/README.md`](colab/README.md) |
| `.github/workflows/` | Checks that the book renders and that the setup script works, and publishes the book |
| `CONVERT_SPEC.md` | The record of how the course was moved from the HPC to Colab in 2026 |
| `CLAUDE.md` | Working notes for Claude sessions on this repository |

The lesson data is not in the repository. The setup script fetches it from the
[`data-v1` release](https://github.com/TeamMacLean/tsl-wrangling-genomics/releases/tag/data-v1),
which holds unchanged copies of public files and says where each came from.

The version of the course that ran on the HPC is kept under the tag `delivered-2026`.

## Building the book

With [Quarto](https://quarto.org/) 1.6 or later installed:

```bash
quarto render
```

The book is written to `_book/`. No R or Python is needed.

Every push to `main` republishes the live site, so make changes on a branch and open a pull
request. The book is rendered on each pull request, and the Colab setup is tested when anything in
`colab/` changes.

## Tools and versions

FastQC 0.11.8, Trimmomatic 0.39, bwa 0.7.8, samtools 1.9 and bcftools 1.9, installed from
[bioconda](https://bioconda.github.io/) using the lock file in `colab/`.
