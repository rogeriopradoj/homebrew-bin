# homebrew-bin

My personal scripts for installation via [brew tap](https://docs.brew.sh/Taps) (http://brew.sh)

  - [Requirements](#requirements)
  - [Installation](#installation)
  - [Binaries](#binaries)
    - [Notify](#notify)
      - [Installation](#installation-1)
      - [Usage](#usage)
    - [Utf8](#utf8)
      - [Installation](#installation-2)
      - [Usage](#usage-1)
    - [Upall](#upall)
      - [Installation](#installation-3)
      - [Usage](#usage-2)
    - [FixAppCatalinaDosDude](#fixappcatalinadosdude)
      - [Installation](#installation-4)
      - [Usage](#usage-3)
    - [Fixappall](#fixappall)
      - [Installation](#installation-5)
      - [Usage](#usage-4)
    - [OcrImageToTxt](#ocrimagetotxt)
      - [Installation](#installation-6)
      - [Usage](#usage-5)
    - [Gitupdate](#gitupdate)
      - [Installation](#installation-7)
      - [Usage](#usage-6)

## Requirements

- [Homebrew](http://brew.sh)

## Installation

Tap this repository:

```shell
$ brew tap rogeriopradoj/bin
```

## Binaries

### Notify

Notify from your Terminal (iTerm2) using terminal-notifier

#### Installation

```shell
$ brew install rogeriopradoj/bin/notify
```

#### Usage

```shell
$ something-time-consuming; notify              #notifies: Done
# or
$ something-time-consuming; notify "a message"  #notifies: a message
```

### Utf8

Create a utf8 version of any file, prepending a _ (underline) in the generated file

#### Installation

```shell
$ brew install rogeriopradoj/bin/utf8
```

#### Usage

```shell
$ utf8 text.txt # not-utf8, i.e. iso-8859-1
# DONE
#
# Final Encoding: utf-8
# Final file: _text.txt
# Original Encoding: iso-8859-1
```

### Upall

Update Oh My Zsh, Homebrew formulae and casks, Mac App Store apps, and Composer.
Upall uses the `brew` on your `PATH`, so the same script works with Apple Silicon
and Intel prefixes.

#### Installation

```shell
brew install rogeriopradoj/bin/upall
```

#### Usage

```shell
upall                                # All available updaters
upall --cask --low-disk --dry-run     # Show the stages without running Homebrew
upall --cask --low-disk --min-free-gib 12
upall --cask --low-disk --resume      # Continue that workflow after interruption
upall --cleanup                      # Standard Homebrew cleanup, with autoremove disabled
upall --help
```

Use `--formula`, `--cask`, `--mas`, `--composer`, or `--oh-my-zsh` to select one
updater. Homebrew metadata refreshes once before the selected formula or cask
upgrades. Casks use Homebrew's greedy mode, including casks marked as
auto-updating or `version :latest`. The legacy `brew cu` extension is no longer
required. Homebrew reports its own warnings about taps and discontinued casks.
An upgrade that Homebrew rejects is reported as a failure and the next item is
attempted. Review tap warnings before deciding which sources to trust.

Set the free-space minimum with `--min-free-gib N` or `UPALL_MIN_FREE_GIB`
(default 5 GiB, 0 disables the check). Upall checks your home and temporary
filesystems, the Homebrew prefix and cache for Homebrew operations, and
`/Applications` when it exists. The minimum is a fixed floor. Large installers
may require additional room for extraction. In low-disk mode Upall removes
only the regular download file that Homebrew identifies for each successful
cask. Upall leaves unexpected paths and unsuccessful downloads in place.
Run Upall after any other Homebrew installation or upgrade has finished.

Dry runs describe stages without listing actual pending packages, refreshing
metadata, running managers, or writing progress. The final report lists
successful, failed, and skipped steps. Exit status 1 indicates a failed step or
an unmet space requirement. Exit status 2 indicates invalid options or an issue
with local progress state. Missing optional updaters are skipped in a full run
and reported as failures when explicitly selected.

Progress is stored in `${XDG_STATE_HOME:-$HOME/.local/state}/upall`, or in the
absolute path set by `UPALL_STATE_DIR`. Rerun with `--resume` and the original
selector and low-disk setting. You can change the free-space minimum. The
updaters rediscover what is outdated and skip already recorded successes. A step
interrupted before it could record success can be attempted again. To start
over without discarding the old progress, choose another state directory. If
a forced shutdown leaves an empty `lock` directory behind, remove it with
`rmdir` only after confirming that Upall and the updater it started have stopped.

The Oh My Zsh step uses the `ZSH` installation directory if set, otherwise
`~/.oh-my-zsh`. Composer's global packages are updated even if that Composer
installation does not offer `self-update`.

### FixAppCatalinaDosDude

Fix broken .apps in Catalina OS patched with Dosdude tools

#### Installation

```shell
$ brew install rogeriopradoj/bin/fix-app-catalina-dosdude
```

#### Usage

```shell
$ fix-app-catalina-dosdude -a applicationName
#Example: ./bin/fix-app-catalina-dosdude -a "Google Chrome"
#Password:
#/Applications/Google Chrome.app: replacing existing signature
```

### Fixappall

Run fix-app-catalina-dosdude in several apps in a row

#### Installation

```shell
$ brew install rogeriopradoj/bin/fixappall
```

#### Usage

Ensure that you have a `$HOME/.fixappall` file (POSIX-like), filled with app names, one by row, that will be fixed, i.e.:

```txt
Google Chrome
Microsoft Teams
Microsoft Edge
LastPass
Brave Browser

```

In the end, run:

```shell
$ fixappall
# Password:
# /Applications/Google Chrome.app: replacing existing signature
# /Applications/Microsoft Teams.app: replacing existing signature
# /Applications/Microsoft Edge.app: replacing existing signature
# /Applications/LastPass.app: replacing existing signature
```

### OcrImageToTxt

Extract using ocr text from a image

#### Installation

```shell
brew install rogeriopradoj/bin/ocr-image-to-txt
```

#### Usage

```shell
$ ocr-image-to-txt
#    > Total images: 1
#    .
#        > Image source: /Users/rogeriopradoj/contribs/homebrew-bin/Comprovante_2019-05-01_110608 copy.jpeg
#        > Txt output: Comprovante_2019-05-01_110608 copy.jpeg.txt
#    .
#    Tesseract Open Source OCR Engine v4.0.0 with Leptonica
#    Warning: Invalid resolution 0 dpi. Using 70 instead.
#    Estimating resolution as 321
#
#    DONE
# ---
# or
# ---
#    > Total images: 0
#    .
#        > No image files in this folder, /Users/rogerio/contribs,
#        >   using pattern, @(*.jpg|*.jpeg|*.png)
#    .
#
#    DONE
#
```

### Gitupdate

Git: Checkout to main branch, pull from upstream repo and prune staled branches

#### Installation

```shell
$ brew install rogeriopradoj/bin/gitupdate
```

#### Usage

```shell
$ gitupdate
# checkout to main branch
#   Switched to branch 'master'
#   Your branch is up to date with 'origin/master'.
#
# pull from origin
#   ..
#   Fast-forward
#
# fetch pruning
```

## Testing Upall

Run `bash tests/upall.sh` from the checkout with Bash and Zsh installed.
The suite uses temporary files and mock updaters. Run
`shellcheck bin/upall tests/upall.sh` to lint the shell scripts.
See [CHANGELOG.md](CHANGELOG.md) for version history.
