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

Convert a text file to UTF-8. The output is written beside the input with an
underscore prepended to its filename. Utf8 keeps the source and any existing
output in place.

#### Installation

```shell
brew install rogeriopradoj/bin/utf8
```

#### Usage

```shell
utf8 "documents/old notes.txt"    # Creates documents/_old notes.txt
utf8 -- -notes.txt               # Use -- for a filename beginning with a dash
utf8 --help
```

Utf8 uses `file` to detect the source encoding and `iconv` to convert it. A
failed conversion leaves no destination file. Run `bash tests/utf8.sh` from
the tap checkout to exercise conversion and collision handling.

### Upall

Upall moved to the [dedicated tap](https://github.com/rogeriopradoj/homebrew-upall).

#### Installation

For a new installation:

```shell
brew install rogeriopradoj/upall/upall
```

If Upall is already installed from this tap, ensure the destination tap is
present before refreshing the taps. Homebrew then migrates the installed
formula's receipt, and you can upgrade Upall in place:

```shell
brew tap rogeriopradoj/upall
brew update
brew upgrade rogeriopradoj/upall/upall
```

#### Usage

See the [Upall README](https://github.com/rogeriopradoj/homebrew-upall#usage)
for workflow options and examples.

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

Switch to the local `main` branch, or `master` when `main` is absent. Update it
from `origin` by fast-forwarding, then prune stale remote-tracking references.

#### Installation

```shell
brew install rogeriopradoj/bin/gitupdate
```

#### Usage

Run from a Git working tree with Git 2.23 or later and an `origin` remote:

```shell
gitupdate
gitupdate --help
```

A dirty working tree or a failed branch switch stops the update. If local and
remote history have diverged, Git stops before integrating changes. Resolve
the divergence before running Gitupdate again.

Run `bash tests/gitupdate.sh` from the tap checkout to test with temporary
local Git repositories.
