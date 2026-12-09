# Changelog

## 1.5.0

- Update Homebrew formulae, greedy casks, and Mac App Store apps one item at a
  time. Use Homebrew directly for casks and drop the legacy `brew cu` extension.
- Add workflow selectors, a dry run without updater calls, a configurable
  free-space check, and a low-disk mode that discards each successful cask's
  verified cached download.
- Report successes, failures, and skipped operations. Resume from recorded
  successes after failures, interruption, or low disk space.
- Invoke the Oh My Zsh upgrader with Zsh and handle Composer installations
  without self-update support.
- Pin the Homebrew formula's download to an immutable script revision.
