# Ubuntu on Termux

This fork supports source separation on AArch64 Android devices by running the
CPU build of PyTorch inside an Ubuntu `proot-distro` container. FFmpeg reads
input files and libsndfile writes WAV or FLAC output, avoiding Torchaudio's
version-sensitive audio I/O APIs.

## Install

In Termux, install and enter Ubuntu:

```sh
pkg update
pkg install git proot-distro
proot-distro install ubuntu
termux-setup-storage
proot-distro login ubuntu
```

Inside Ubuntu, clone this repository and run the installer:

```sh
apt-get update
apt-get install -y git
git clone https://github.com/depapranata26/demucs.git
cd demucs
sh scripts/install-termux-ubuntu.sh
```

The installer uses Ubuntu's matching AArch64 `python3-torch` and
`python3-torchaudio` packages and creates an isolated `.venv` for Demucs.
Torchaudio remains an Open-Unmix dependency but is not used for file I/O.

## Separate a track

```sh
scripts/demucs-termux /sdcard/Music/song.mp3
```

Output is written below `separated/htdemucs/`. The wrapper defaults to CPU,
one job, four-second segments, no random shifts, and at most four compute
threads. These settings trade some speed and quality for predictable memory
usage.

Normal Demucs arguments can be appended and override wrapper defaults:

```sh
scripts/demucs-termux --two-stems vocals --mp3 /sdcard/Music/song.mp3
scripts/demucs-termux --segment 2 /sdcard/Music/large-file.flac
scripts/demucs-termux --shifts 1 /sdcard/Music/song.wav
```

## Tuning

Use a smaller segment after an out-of-memory kill:

```sh
DEMUCS_SEGMENT=2 scripts/demucs-termux /sdcard/Music/song.mp3
```

Use fewer CPU threads if Android becomes unresponsive:

```sh
DEMUCS_THREADS=2 scripts/demucs-termux /sdcard/Music/song.mp3
```

Model files are cached under `.cache/torch`. Keep the Ubuntu session active
while separating audio; Android may terminate Termux when the app is placed in
the background under aggressive battery optimization.

HTDemucs is compute intensive. On phone CPUs, separating a full song can take
much longer than the song duration even when memory usage remains stable. Test
with a short clip first, keep `--jobs 0`, and avoid increasing thread count
unless measurements on the device show an improvement.
