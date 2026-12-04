#!/usr/bin/env bash
# One-step setup for the "Wrangling genomics" course in Google Colab.
#
# In a Colab cell:
#   !curl -fsSL https://raw.githubusercontent.com/TeamMacLean/tsl-wrangling-genomics/main/colab/setup.sh | bash
#
# TRIAL VERSION (CONVERT_SPEC.md, decision 29). It exists to find out how long
# the install, the downloads and the lesson's slow commands take on Colab. It
# prints the time each step took.
#
# What it does:
#   1. Makes sure the programs the lesson uses are there: nano, less, unzip,
#      and man with its manual pages (Colab's Ubuntu image ships without them).
#   2. Creates an ordinary user, "student", with home directory
#      /home/student, as in the shell genomics course.
#   3. Installs FastQC, Trimmomatic, bwa, samtools and bcftools from an exact
#      lock file, and adds a command for each.
#   4. Puts the lesson data in /home/student/dc_workshop/data.
#   5. Makes Colab's terminal log in as that user.
#
# Steps 1, 2 and 5 repeat what the shell genomics setup does
# (TeamMacLean/tsl-shell-genomics, colab/setup.sh), so that this course works
# on a fresh machine by itself.
#
# Safe to re-run. Each of the three data folders is left alone if it already
# exists, so work is not overwritten; set WRANGLE_RESET=1 to replace them with
# fresh copies. Nothing else in dc_workshop is touched either way.
#
# When not run as root (for example, when testing on your own machine) steps
# 1, 2, 3 and 5 are skipped and the data goes in ~/dc_workshop/data.
#
# Settings (environment variables), mainly for testing:
#   WRANGLE_REF     branch, tag or commit to fetch the lock file from
#                   (default: main)
#   WRANGLE_BASE    where to fetch it from; overrides WRANGLE_REF. A file://
#                   URL pointing at a checkout of this repo works.
#   WRANGLE_USER    name of the user to create (default: student)
#   WRANGLE_DEST    the dc_workshop directory (default: dc_workshop in that
#                   user's home directory)
#   WRANGLE_PREFIX  where the tools are installed (default: /opt/wrangling)
#   WRANGLE_RESET   1 to replace existing copies of the data
set -euo pipefail

REPO="TeamMacLean/tsl-wrangling-genomics"
REF="${WRANGLE_REF:-main}"
BASE="${WRANGLE_BASE:-https://raw.githubusercontent.com/$REPO/$REF}"
LEARNER="${WRANGLE_USER:-student}"
RESET="${WRANGLE_RESET:-0}"
PREFIX="${WRANGLE_PREFIX:-/opt/wrangling}"
BIN=/usr/local/bin
STEPS=5

if [ "$(id -u)" = "0" ]; then
  AS_ROOT=1
  LEARNER_HOME="/home/$LEARNER"
else
  AS_ROOT=0
  LEARNER_HOME="$HOME"
fi
DEST="${WRANGLE_DEST:-$LEARNER_HOME/dc_workshop}"

# micromamba, which installs the tools. Same release as danmaclean/databases_colab.
MM_VERSION=2.9.0-0
MM_SHA256=366cd9cd8be14df1ab8ed50352a82111082a36686b2d389fdb79a92c3fafb3e3
LOCK=wrangling-linux-64.lock
# The commands the lesson types. Each gets a launcher in $BIN.
TOOLS="fastqc trimmomatic bwa samtools bcftools vcfutils.pl"

# The untrimmed reads, from the European Nucleotide Archive: md5 and file name.
# Sizes and checksums are from the ENA file report (CONVERT_SPEC.md, section 6).
# ENA serves these over http and ftp, not https; the checksums guard the download.
ENA="http://ftp.sra.ebi.ac.uk/vol1/fastq/SRR258"
READS="\
21476c1587a76d4160b346fa3668561c  SRR2589044_1.fastq.gz
631c06c60f81e7766eb548b57b37ed26  SRR2589044_2.fastq.gz
4a1529a4165970302d6d8cb50b6e7a43  SRR2584863_1.fastq.gz
33492a66dcc95c3f8fc847b41d2c8ceb  SRR2584863_2.fastq.gz
8e13edae2126bdaa6afe6a8e9871ec80  SRR2584866_1.fastq.gz
b2eec14b37fa6963e90682a52f9e6174  SRR2584866_2.fastq.gz"

# The Nextera adapter sequences Trimmomatic is told to remove. The lesson uses
# the file from the directory the reads are in.
ADAPTERS_URL="https://raw.githubusercontent.com/usadellab/Trimmomatic/v0.39/adapters/NexteraPE-PE.fa"
ADAPTERS_SHA256=d6f0af2922d0dedf7d73ed6670dcfeaab36a51871368560f3d6cf0907b1cc25d

# The reference genome, E. coli REL606. The lesson unzips it, so it stays gzipped.
GENOME_URL="https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/000/017/985/GCA_000017985.1_ASM1798v1/GCA_000017985.1_ASM1798v1_genomic.fna.gz"
GENOME_SHA256=070a03fc2e2813853d5327608ee3ebcb4b0b2fe7faa239169921b3362b24adfa

# Small, already-trimmed reads for the variant calling chapter: the
# Carpentries' own copy. Unpacks to a directory called sub.
SUB_URL="https://ndownloader.figshare.com/files/14418248"
SUB_SHA256=0b5ac76b6dd9b6a930fdae90b4e8397fae01a368d1503a6f477b5e6971b89d3d

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

md5() {
  if command -v md5sum >/dev/null 2>&1; then
    md5sum "$1" | cut -d' ' -f1
  else
    command md5 -q "$1"
  fi
}

# fetch URL FILE: download, trying up to five times. The archive the reads
# come from sometimes refuses a request (seen: "403 Forbidden") and accepts
# the same one moments later, which curl's own --retry does not cover.
fetch() {
  local try
  for try in 1 2 3 4 5; do
    if curl -fsL -o "$2" "$1"; then return 0; fi
    if [ "$try" != 5 ]; then sleep $((try * 5)); fi
  done
  echo "Could not download $(basename "$2") from $1" >&2
  echo "Re-run this cell to try again. What has already arrived is kept." >&2
  exit 1
}

# matches KIND WANTED FILE: true if FILE has the checksum WANTED.
matches() {
  local got
  if [ "$1" = md5 ]; then got=$(md5 "$3"); else got=$(sha256 "$3"); fi
  [ "$got" = "$2" ]
}

# check KIND WANTED FILE: stop unless FILE has the checksum WANTED.
check() {
  if ! matches "$@"; then
    rm -f "$3"
    echo "Checksum mismatch for $(basename "$3"). Re-run this cell to try again." >&2
    exit 1
  fi
}

# Each step reports how long it took.
step_start() { STEP_T0=$SECONDS; }
step_end() { echo "      took $((SECONDS - STEP_T0)) seconds"; }

# Run a command as the course user in a login shell, which is how the
# terminal runs things. When not root, just run it.
as_learner() {
  if [ "$AS_ROOT" = "1" ]; then
    su - "$LEARNER" -c "$1"
  else
    bash -c "$1"
  fi
}

# True only if `man` can locate real page files. Minimised Ubuntu images ship
# a stub `man` that prints a notice and exits 0, so the exit status alone
# proves nothing.
man_pages_work() {
  local page
  command -v man >/dev/null 2>&1 || return 1
  for topic in ls grep; do
    page=$(man -w "$topic" 2>/dev/null) || return 1
    [ -f "$page" ] || return 1
  done
}

# ---------------------------------------------------------------------------
# 1. Programs
# ---------------------------------------------------------------------------
install_programs() {
  if man_pages_work && command -v nano >/dev/null 2>&1 && command -v less >/dev/null 2>&1 \
     && command -v unzip >/dev/null 2>&1; then
    echo "[1/$STEPS] Programs already installed"
    return
  fi
  if [ "$AS_ROOT" != "1" ] || ! command -v apt-get >/dev/null 2>&1; then
    echo "[1/$STEPS] Skipping program install (needs root and apt-get, as on Colab)"
    return
  fi

  echo "[1/$STEPS] Installing nano, less, unzip and the manual pages (about a minute)"
  export DEBIAN_FRONTEND=noninteractive
  local log="$WORK/apt.log"

  # Minimised Ubuntu images tell dpkg to leave out manual pages and replace
  # `man` with a stub. Undo both, as Ubuntu's own `unminimize` does.
  rm -f /etc/dpkg/dpkg.cfg.d/excludes
  if [ "$(dpkg-divert --truename /usr/bin/man)" = "/usr/bin/man.REAL" ]; then
    rm -f /usr/bin/man
    dpkg-divert --quiet --remove --rename /usr/bin/man
  fi

  # Some of Colab's extra package sources can fail to refresh; that is fine
  # as long as the install below succeeds.
  apt-get update >"$log" 2>&1 || true

  # Reinstall the packages whose manual pages were left out, so `man ls`,
  # `man grep` and friends have something to show.
  local reinstall=""
  for pkg in coreutils grep sed gawk findutils tar gzip util-linux wget curl; do
    if dpkg -s "$pkg" >/dev/null 2>&1; then reinstall="$reinstall $pkg"; fi
  done

  # shellcheck disable=SC2086
  if ! { apt-get install -y --no-install-recommends man-db manpages nano less unzip \
           && apt-get install -y --no-install-recommends --reinstall man-db nano less unzip $reinstall; } \
         >>"$log" 2>&1; then
    tail -n 20 "$log"
    echo "Program install failed (see above). Re-run this cell to try again." >&2
    exit 1
  fi
}

# ---------------------------------------------------------------------------
# 2. An ordinary user
# ---------------------------------------------------------------------------
create_user() {
  if [ "$AS_ROOT" != "1" ]; then
    echo "[2/$STEPS] Skipping user creation (not root); using $LEARNER_HOME"
    return
  fi
  if id "$LEARNER" >/dev/null 2>&1; then
    echo "[2/$STEPS] User $LEARNER already exists"
    return
  fi
  echo "[2/$STEPS] Creating user $LEARNER"
  useradd --create-home --home-dir "$LEARNER_HOME" --shell /bin/bash "$LEARNER"
}

# ---------------------------------------------------------------------------
# 3. The tools
# ---------------------------------------------------------------------------
# Installed into their own directory from an exact lock file: no dependency
# solving, the same versions every time, and Colab's own Python left alone.
# Same method as danmaclean/databases_colab.
install_tools() {
  if [ "$AS_ROOT" != "1" ]; then
    echo "[3/$STEPS] Skipping tool install (not root)"
    return
  fi

  fetch "$BASE/colab/$LOCK" "$WORK/$LOCK"
  local lock_sum
  lock_sum=$(sha256 "$WORK/$LOCK")

  # (Re)install unless this exact lock file is already installed.
  if [ -f "$PREFIX/.lock-sha256" ] && [ "$(cat "$PREFIX/.lock-sha256")" = "$lock_sum" ]; then
    echo "[3/$STEPS] Tools already installed in $PREFIX"
  else
    echo "[3/$STEPS] Installing FastQC, Trimmomatic, bwa, samtools and bcftools (a few minutes)"
    fetch "https://github.com/mamba-org/micromamba-releases/releases/download/$MM_VERSION/micromamba-linux-64" \
      "$WORK/micromamba"
    check sha256 "$MM_SHA256" "$WORK/micromamba"
    install -m 755 "$WORK/micromamba" "$BIN/micromamba"

    rm -rf "$PREFIX"
    if ! MAMBA_ROOT_PREFIX=/opt/micromamba micromamba create --yes --quiet --prefix "$PREFIX" \
           --file "$WORK/$LOCK" >"$WORK/install.log" 2>&1; then
      tail -n 20 "$WORK/install.log"
      echo "Tool installation failed (see above). Re-run this cell to try again." >&2
      exit 1
    fi
    echo "$lock_sum" >"$PREFIX/.lock-sha256"
    MAMBA_ROOT_PREFIX=/opt/micromamba micromamba clean --all --yes --quiet >/dev/null 2>&1 || true
  fi

  # Each command the lesson types gets a small launcher in /usr/local/bin,
  # which is on every user's path, including after `su - student`. The
  # launcher puts the tools' own directory first for that one program, so
  # FastQC and Trimmomatic find the Java and Python they were installed with,
  # while the terminal itself keeps the system's programs.
  local tool
  for tool in $TOOLS; do
    cat >"$BIN/$tool" <<LAUNCHER
#!/bin/sh
# $tool, from the course tools in $PREFIX
PATH="$PREFIX/bin:\$PATH" exec "$PREFIX/bin/$tool" "\$@"
LAUNCHER
    chmod 755 "$BIN/$tool"
  done
}

# ---------------------------------------------------------------------------
# 4. Lesson data
# ---------------------------------------------------------------------------
# Three folders inside dc_workshop/data. Each is built in a temporary folder
# beside its final place and moved in only when complete, so an interrupted
# download never leaves a half-filled folder that a re-run would then skip.
# The temporary folder is kept if setup stops, and a re-run picks up from the
# files in it that are complete.
DATA="$DEST/data"

# wanted NAME: true if the data folder NAME should be (re)built.
wanted() {
  if [ -e "$DATA/$1" ] && [ "$RESET" != "1" ]; then
    echo "      $1: already there, leaving it as it is"
    return 1
  fi
  mkdir -p "$DATA/.$1.partial"
}

# finished NAME: move the completed folder into place.
finished() {
  rm -rf "${DATA:?}/$1"
  mv "$DATA/.$1.partial" "$DATA/$1"
}

install_data() {
  echo "[4/$STEPS] Fetching the lesson data into $DATA"
  mkdir -p "$DATA"
  local stage sum name t0

  if wanted untrimmed_fastq; then
    stage="$DATA/.untrimmed_fastq.partial"
    echo "      untrimmed_fastq: six files of reads, 1.3 Gb in all (the slow part)"
    while read -r sum name; do
      if [ -f "$stage/$name" ] && matches md5 "$sum" "$stage/$name"; then
        echo "        $name  kept from an earlier run"
        continue
      fi
      t0=$SECONDS
      # The run's directory is named after its last digit: .../SRR258/004/SRR2589044/
      fetch "$ENA/00$(echo "${name%%_*}" | tail -c 2)/${name%%_*}/$name" "$stage/$name"
      check md5 "$sum" "$stage/$name"
      echo "        $name  $((SECONDS - t0)) seconds"
    done <<EOF
$READS
EOF
    fetch "$ADAPTERS_URL" "$stage/NexteraPE-PE.fa"
    check sha256 "$ADAPTERS_SHA256" "$stage/NexteraPE-PE.fa"
    finished untrimmed_fastq
  fi

  if wanted ref_genome; then
    stage="$DATA/.ref_genome.partial"
    echo "      ref_genome: the E. coli reference genome"
    fetch "$GENOME_URL" "$stage/ecoli_rel606.fasta.gz"
    check sha256 "$GENOME_SHA256" "$stage/ecoli_rel606.fasta.gz"
    finished ref_genome
  fi

  if wanted trimmed_fastq_small; then
    stage="$DATA/.trimmed_fastq_small.partial"
    echo "      trimmed_fastq_small: small trimmed reads for variant calling"
    fetch "$SUB_URL" "$WORK/sub.tar.gz"
    check sha256 "$SUB_SHA256" "$WORK/sub.tar.gz"
    tar -xzf "$WORK/sub.tar.gz" -C "$WORK" --no-same-owner
    mv "$WORK"/sub/* "$stage/"
    rm -rf "$WORK/sub" "$WORK/sub.tar.gz"
    finished trimmed_fastq_small
  fi

  if [ "$AS_ROOT" = "1" ]; then
    chown -R "$LEARNER:$LEARNER" "$DEST"
  fi
}

# ---------------------------------------------------------------------------
# 5. Terminal logs in as the ordinary user
# ---------------------------------------------------------------------------
# Colab's terminal starts an interactive root shell. Have that shell hand
# over to a login shell for the ordinary user, which starts in their home
# directory. Notebook cells are not interactive shells, so they stay root.
# The shell genomics setup adds the same lines under a marker that also ends
# "log in as the course user", so on a machine that has run both, this is
# done once.
MARKER="# wrangling-genomics: log in as the course user"
configure_terminal() {
  if [ "$AS_ROOT" != "1" ]; then
    echo "[5/$STEPS] Skipping terminal setup (not root)"
    return
  fi
  local rc="$HOME/.bashrc"
  if [ -f "$rc" ] && grep -qF "log in as the course user" "$rc"; then
    echo "[5/$STEPS] Terminal already set to log in as $LEARNER"
    return
  fi
  echo "[5/$STEPS] Setting the terminal to log in as $LEARNER"
  cat >>"$rc" <<RC

$MARKER
case \$- in
  *i*) if id "$LEARNER" >/dev/null 2>&1; then exec su - "$LEARNER"; fi ;;
esac
RC
}

TOTAL_T0=$SECONDS
step_start; install_programs;   step_end
step_start; create_user;        step_end
step_start; install_tools;      step_end
step_start; install_data;       step_end
step_start; configure_terminal; step_end

# What the course user's terminal will find. Versions are asked for as that
# user, in a login shell, because that is where the lesson runs them.
echo
echo "Ready:"
for prog in nano less unzip man; do
  if command -v "$prog" >/dev/null 2>&1; then
    echo "  $prog  found"
  else
    echo "  $prog  MISSING"
  fi
done
if man_pages_work; then
  echo "  manual pages  found"
else
  echo "  manual pages  MISSING"
fi
if [ "$AS_ROOT" = "1" ]; then
  echo "  user  $LEARNER (home directory $LEARNER_HOME)"
  # `|| true`: some of these print their version and then exit non-zero.
  echo "  fastqc       $(as_learner 'fastqc --version 2>&1 | tail -n 1' || true)"
  echo "  trimmomatic  $(as_learner 'trimmomatic -version 2>&1 | tail -n 1' || true)"
  echo "  bwa          $(as_learner 'bwa 2>&1 | grep -i "^Version"' || true)"
  echo "  samtools     $(as_learner 'samtools --version 2>&1 | head -n 1' || true)"
  echo "  bcftools     $(as_learner 'bcftools --version 2>&1 | head -n 1' || true)"
  echo "  vcfutils.pl  $(as_learner 'command -v vcfutils.pl' || echo MISSING)"
fi
echo "  data  $DATA"
for d in untrimmed_fastq ref_genome trimmed_fastq_small; do
  if [ -d "$DATA/$d" ]; then
    echo "    $d  $(du -sh "$DATA/$d" | cut -f1)"
  else
    echo "    $d  MISSING"
  fi
done
echo
echo "Setup took $((SECONDS - TOTAL_T0)) seconds in all."
echo "Now open the terminal and carry on with the lesson."
