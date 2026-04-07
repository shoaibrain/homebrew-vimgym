class Vimgym < Formula
  include Language::Python::Virtualenv

  desc "AI session memory for developers — local, fast, no cloud"
  homepage "https://vimgym.xyz"
  url "https://files.pythonhosted.org/packages/source/v/vimgym/vimgym-0.1.1.tar.gz"
  sha256 "REPLACE_WITH_PYPI_SHA256_AFTER_FIRST_PUBLISH"
  license "MIT"
  head "https://github.com/shoaibrain/vimgym.git", branch: "main"

  depends_on "python@3.12"

  # The resource blocks below are populated by `brew update-python-resources`
  # after the first PyPI publish. See RELEASE.md in the main repo for the
  # exact commands. The first commit of this formula intentionally leaves
  # them empty so that `brew update-python-resources vimgym` can rewrite
  # them in one shot.

  def install
    virtualenv_install_with_resources
  end

  def post_install
    (var/"vimgym").mkpath
    (var/"log").mkpath
  end

  service do
    run [opt_bin/"vg", "start", "--no-browser"]
    keep_alive successful_exit: false
    log_path var/"log/vimgym.log"
    error_log_path var/"log/vimgym.log"
    environment_variables VIMGYM_PATH: var/"vimgym"
  end

  test do
    assert_match "vimgym #{version}", shell_output("#{bin}/vg --version")
    # `vg doctor` on a fresh vault should not crash and should report
    # the redaction rules loaded from the bundled defaults.
    output = shell_output("VIMGYM_PATH=#{testpath}/vault #{bin}/vg doctor 2>&1", 0)
    assert_match "vimgym doctor", output
    assert_match "patterns loaded", output
  end
end
