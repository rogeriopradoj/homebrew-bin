class Upall < Formula
  desc "Update macOS apps, packages, and developer tools"
  homepage "https://rogeriopradoj.github.io/homebrew-bin/#upall"
  url "https://raw.githubusercontent.com/rogeriopradoj/homebrew-bin/79e2ef9826059062208dad64a05dbb6e5ff40963/bin/upall"
  version "1.5.0"
  sha256 "b0dffddc39d626e4232449e2c25d5ed65e068dc019d869818fdd92c28e573ae7"

  depends_on :macos

  def install
    bin.install "upall"
  end

  test do
    assert_match "upall version #{version}", shell_output("#{bin}/upall --version")
    assert_match "Upgrade outdated casks one at a time",
                 shell_output("#{bin}/upall --cask --low-disk --dry-run")
  end
end
