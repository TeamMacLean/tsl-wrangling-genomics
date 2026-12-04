#!/usr/bin/env python3
"""Runs the notebook's two download cells and checks the zip files they make.

Run it as root after the lesson walkthrough, which makes the files the cells
bundle:

    python3 colab/tests/check-download-cells.py colab/wrangling_genomics.ipynb

Colab's own `google.colab.files.download` is replaced by a stand-in that
records the file it was given, so this checks what goes into each zip file. It
cannot check that a browser download starts: only a run on Colab shows that.
"""
import json
import sys
import types
import zipfile

EXPECTED = {
    "fastqc_reports.zip": {
        "fastqc_reports/SRR2584863_1_fastqc.html",
        "fastqc_reports/SRR2584863_2_fastqc.html",
        "fastqc_reports/SRR2584866_1_fastqc.html",
        "fastqc_reports/SRR2584866_2_fastqc.html",
        "fastqc_reports/SRR2589044_1_fastqc.html",
        "fastqc_reports/SRR2589044_2_fastqc.html",
    },
    "igv_files.zip": {
        "igv_files/ecoli_rel606.fasta",
        "igv_files/SRR2584866.aligned.sorted.bam",
        "igv_files/SRR2584866.aligned.sorted.bam.bai",
        "igv_files/SRR2584866_final_variants.vcf",
    },
}

downloaded = []
files = types.ModuleType("google.colab.files")
files.download = downloaded.append
colab = types.ModuleType("google.colab")
colab.files = files
google = types.ModuleType("google")
google.colab = colab
sys.modules.update({"google": google, "google.colab": colab, "google.colab.files": files})

with open(sys.argv[1]) as handle:
    notebook = json.load(handle)

for cell in notebook["cells"]:
    source = "".join(cell["source"])
    if cell["cell_type"] != "code" or "files.download" not in source:
        continue
    print("--- running cell:", source.splitlines()[0])
    exec(compile(source, "<notebook cell>", "exec"), {})

found = {}
for path in downloaded:
    name = path.rsplit("/", 1)[-1]
    with zipfile.ZipFile(path) as bundle:
        if bundle.testzip() is not None:
            sys.exit(f"FAIL: {name} is damaged")
        found[name] = set(bundle.namelist())
        size = sum(info.compress_size for info in bundle.infolist())
    print(f"{name}: {len(found[name])} files, {size / 1e6:.1f} MB")

if found != EXPECTED:
    sys.exit(f"FAIL: expected {EXPECTED}, got {found}")
print("Download cells: every check passed.")
