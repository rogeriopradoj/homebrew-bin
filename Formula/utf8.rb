class Utf8 < Formula
  desc "Create a utf8 version of any file, prepending a _ (underline)"
  homepage "https://rogeriopradoj.github.io/homebrew-bin/#utf8"
  url "https://raw.githubusercontent.com/rogeriopradoj/homebrew-bin/d4e3a09e40b70c902065ac0e372b08a3058009cc/bin/utf8"
  version "1.0.1"
  sha256 "88489220b9b4a076d4f2001c9e95832482b8a6a09adca1dc4eb0eafee5da0c68"

  def install
    bin.install "utf8"
  end

  test do
    assert_match "utf8 version #{version}", shell_output("#{bin}/utf8 --version")
    (testpath/"sample.txt").write "UTF-8 sample\n"
    system bin/"utf8", testpath/"sample.txt"
    assert_equal "UTF-8 sample\n", (testpath/"_sample.txt").read
  end
end
