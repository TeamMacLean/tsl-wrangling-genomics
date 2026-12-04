#!/usr/bin/env bash
# Runs the non-interactive commands from the lesson as the course user and
# checks the results the lesson text depends on. Run it after setup.sh, on a
# fresh copy of the data, as the course user:
#
#   su - student -c 'bash /path/to/lesson-walkthrough.sh'
#
# It prints a transcript, which is also the source for the example output
# shown in the chapters. It takes about ten minutes, most of it FastQC and
# Trimmomatic on the full-size reads.
#
# Left out:
#   - interactive parts of the lesson (nano, less, samtools tview, IGV);
#   - the Trimmomatic loop over all three samples (about 12 minutes); the
#     command is run on one sample, as the lesson does first;
#   - read_qc.sh, which repeats the FastQC steps already run here.
set -euo pipefail

fail() { echo "FAIL: $*" >&2; exit 1; }
show() { echo; echo "\$ $*"; "$@"; }
expect() { # expect "<description>" "<expected>" "<actual>"
  [ "$2" = "$3" ] || fail "$1: expected '$2', got '$3'"
}
count() { # count <glob>...: how many of the arguments exist
  local n=0 f
  for f in "$@"; do [ -e "$f" ] && n=$((n + 1)); done
  echo "$n"
}

expect "user" "student" "$(whoami)"
expect "home directory" "/home/student" "$HOME"

echo "== quality-control.qmd"
show cd ~/dc_workshop/data/untrimmed_fastq
expect "read files" "6" "$(count ./*.fastq.gz)"
show gunzip SRR2584863_1.fastq.gz
show head -n 4 SRR2584863_1.fastq
show tail -n 4 SRR2584863_1.fastq
echo; echo "\$ fastqc -h"
fastqc -h | head -n 12
show ls -l -h
show fastqc *.fastq*
show ls
expect "FastQC reports" "6" "$(count ./*_fastqc.html)"
expect "FastQC zip files" "6" "$(count ./*_fastqc.zip)"
show mkdir -p ~/dc_workshop/results/fastqc_untrimmed_reads
show mv *.zip ~/dc_workshop/results/fastqc_untrimmed_reads/
show mv *.html ~/dc_workshop/results/fastqc_untrimmed_reads/
show cd ~/dc_workshop/results/fastqc_untrimmed_reads/
show ls
echo; echo "\$ unzip *.zip"
unzip *.zip || echo "(unzip stopped with an error, as the lesson says it will)"
echo; echo "\$ for filename in *.zip; do unzip \${filename}; done"
for filename in *.zip
do
  unzip ${filename}
done
show ls -F
show ls -F SRR2584863_1_fastqc/
show cat SRR2584863_1_fastqc/summary.txt
show mkdir -p ~/dc_workshop/docs/
echo; echo "\$ cat */summary.txt > ~/dc_workshop/docs/fastqc_summaries.txt"
cat */summary.txt > ~/dc_workshop/docs/fastqc_summaries.txt
show cd ~/dc_workshop/docs
show grep FAIL fastqc_summaries.txt
expect "lines in the FastQC summaries" "66" "$(wc -l < fastqc_summaries.txt | tr -d ' ')"

echo; echo "== trimming.qmd"
echo; echo "\$ trimmomatic"
trimmomatic || true
show cd ~/dc_workshop/data/untrimmed_fastq
[ -f NexteraPE-PE.fa ] || fail "NexteraPE-PE.fa is not beside the reads"
echo; echo "\$ trimmomatic PE SRR2589044_1.fastq.gz SRR2589044_2.fastq.gz ..."
trimmomatic PE SRR2589044_1.fastq.gz SRR2589044_2.fastq.gz \
                SRR2589044_1.trim.fastq.gz SRR2589044_1un.trim.fastq.gz \
                SRR2589044_2.trim.fastq.gz SRR2589044_2un.trim.fastq.gz \
                SLIDINGWINDOW:4:20 \
                MINLEN:25 \
                ILLUMINACLIP:NexteraPE-PE.fa:2:40:15 2>&1 | tee /tmp/trimmomatic.out
grep -q "Input Read Pairs: 1107090 Both Surviving: 885220 (79.96%)" /tmp/trimmomatic.out \
  || fail "Trimmomatic's read counts differ from the lesson's"
grep -q "TrimmomaticPE: Completed successfully" /tmp/trimmomatic.out || fail "Trimmomatic did not complete"
show ls SRR2589044*
show ls SRR2589044* -l -h
show gzip SRR2584863_1.fastq
echo; echo "(the loop over all three samples is not run here)"
show mkdir ../trimmed_fastq
show mv *.trim* ../trimmed_fastq
show cd ../trimmed_fastq
show ls
expect "trimmed files" "4" "$(count ./*.trim.fastq.gz)"

echo; echo "== variant-calling.qmd"
show cd ~/dc_workshop/data/ref_genome
show gunzip ecoli_rel606.fasta.gz
show cd ~/dc_workshop/
show head -n 2 data/ref_genome/ecoli_rel606.fasta
expect "genome name" ">CP000819.1 Escherichia coli B str. REL606, complete genome" \
  "$(head -n 1 data/ref_genome/ecoli_rel606.fasta)"
show ls ~/dc_workshop/data/trimmed_fastq_small
expect "small trimmed files" "6" "$(count data/trimmed_fastq_small/*.trim.sub.fastq)"
show ls -F data/
show ls -F data/ref_genome/
show mkdir -p results/sam results/bam results/bcf results/vcf
show bwa index data/ref_genome/ecoli_rel606.fasta
echo; echo "\$ bwa mem data/ref_genome/ecoli_rel606.fasta ... > results/sam/SRR2584866.aligned.sam"
bwa mem data/ref_genome/ecoli_rel606.fasta \
  data/trimmed_fastq_small/SRR2584866_1.trim.sub.fastq \
  data/trimmed_fastq_small/SRR2584866_2.trim.sub.fastq > \
  results/sam/SRR2584866.aligned.sam 2> /tmp/bwa.err
tail -n 4 /tmp/bwa.err
echo; echo "\$ samtools view -S -b results/sam/SRR2584866.aligned.sam > results/bam/SRR2584866.aligned.bam"
samtools view -S -b results/sam/SRR2584866.aligned.sam > results/bam/SRR2584866.aligned.bam
show samtools sort -o results/bam/SRR2584866.aligned.sorted.bam results/bam/SRR2584866.aligned.bam
show samtools flagstat results/bam/SRR2584866.aligned.sorted.bam
show bcftools mpileup -O b -o results/bcf/SRR2584866_raw.bcf \
  -f data/ref_genome/ecoli_rel606.fasta results/bam/SRR2584866.aligned.sorted.bam
show bcftools call --ploidy 1 -m -v -o results/vcf/SRR2584866_variants.vcf results/bcf/SRR2584866_raw.bcf
echo; echo "\$ vcfutils.pl varFilter results/vcf/SRR2584866_variants.vcf > results/vcf/SRR2584866_final_variants.vcf"
vcfutils.pl varFilter results/vcf/SRR2584866_variants.vcf > results/vcf/SRR2584866_final_variants.vcf
echo; echo "\$ head -n 40 results/vcf/SRR2584866_final_variants.vcf | cut -c 1-200"
head -n 40 results/vcf/SRR2584866_final_variants.vcf | cut -c 1-200
echo; echo "\$ grep -v \"#\" results/vcf/SRR2584866_final_variants.vcf | wc -l"
grep -v "#" results/vcf/SRR2584866_final_variants.vcf | wc -l
expect "variants in SRR2584866" "766" "$(grep -vc "#" results/vcf/SRR2584866_final_variants.vcf)"
show samtools index results/bam/SRR2584866.aligned.sorted.bam
[ -s results/bam/SRR2584866.aligned.sorted.bam.bai ] || fail "no BAM index"
show ls -l -h results/bam results/vcf

echo; echo "== automation.qmd"
show mkdir -p ~/dc_workshop/scripts
show cd ~/dc_workshop/scripts
show curl -sS -O https://raw.githubusercontent.com/datacarpentry/wrangling-genomics/gh-pages/files/run_variant_calling.sh
show cat run_variant_calling.sh
echo; echo "\$ bash run_variant_calling.sh"
bash run_variant_calling.sh > /tmp/run_variant_calling.out 2>&1 || { tail -n 30 /tmp/run_variant_calling.out; fail "run_variant_calling.sh stopped"; }
grep -E "^(working with file|base name is)" /tmp/run_variant_calling.out
echo; echo "\$ for infile in ~/dc_workshop/results/vcf/*_final_variants.vcf; do echo \${infile}; grep -v \"#\" \${infile} | wc -l; done"
for infile in ~/dc_workshop/results/vcf/*_final_variants.vcf
do
  echo ${infile}
  grep -v "#" ${infile} | wc -l
done
expect "variants in SRR2589044" "10"  "$(grep -vc "#" ~/dc_workshop/results/vcf/SRR2589044_final_variants.vcf)"
expect "variants in SRR2584863" "25"  "$(grep -vc "#" ~/dc_workshop/results/vcf/SRR2584863_final_variants.vcf)"
expect "variants in SRR2584866" "766" "$(grep -vc "#" ~/dc_workshop/results/vcf/SRR2584866_final_variants.vcf)"

echo
echo "Walkthrough finished: every check passed."
