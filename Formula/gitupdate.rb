class Gitupdate < Formula
  desc "Fast-forward the primary Git branch and prune stale remote refs"
  homepage "https://rogeriopradoj.github.io/homebrew-bin/#gitupdate"
  url "https://raw.githubusercontent.com/rogeriopradoj/homebrew-bin/b4867798459451cdcb5db5f8955f10fe23ce01c8/bin/gitupdate"
  version "1.1.0"
  sha256 "1ecea85569b68d37d260ff8fe00f4389bc4748bcb1b1498d7e1e4f43a6fc95ad"

  def install
    bin.install "gitupdate"
  end

  test do
    assert_match "gitupdate version #{version}", shell_output("#{bin}/gitupdate --version")
  end
end
