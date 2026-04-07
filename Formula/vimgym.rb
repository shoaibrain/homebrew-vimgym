class Vimgym < Formula
  desc "AI session memory for developers — local, fast, no cloud"
  homepage "https://vimgym.xyz"
  url "https://files.pythonhosted.org/packages/57/d3/4b1799f0e1a1cf5c9251a15474d1f995ccda4e1c55271ef271bc3e2680fa/vimgym-0.1.1.tar.gz"
  sha256 "1b6aa7f031fac72ef2e4aaf24dde209c878840458b43e83c8e092993d8fbfd86"
  license "MIT"
  head "https://github.com/shoaibrain/vimgym.git", branch: "main"

  depends_on "python@3.12"

  # Personal tap install strategy
  # ─────────────────────────────
  # We deliberately do NOT use Language::Python::Virtualenv +
  # virtualenv_install_with_resources here. That approach requires every
  # transitive Python dependency to be pinned by sha256 in this formula,
  # which makes sense for homebrew-core (deterministic, auditable, bottle-
  # buildable) but is overkill for a personal tap on a tool that already
  # ships via PyPI.
  #
  # Instead we let pip resolve the runtime dependencies inside an isolated
  # venv at install time — exactly the same way `pipx install vimgym`
  # does. The vimgym wheel itself is still pinned via the `url` + `sha256`
  # above (no source-code drift), and the venv is fully owned by Homebrew
  # so `brew uninstall vimgym` cleans up everything.
  def install
    venv_dir = libexec/"venv"
    python = Formula["python@3.12"].opt_bin/"python3.12"

    # 1. Create the isolated venv inside the formula's prefix
    system python, "-m", "venv", venv_dir

    # 2. Upgrade pip so we use a modern resolver
    system venv_dir/"bin/pip", "install", "--quiet", "--upgrade", "pip"

    # 3. Install vimgym at the exact pinned version. Pip pulls every
    #    transitive dep into the venv. We use the cached_download (the
    #    sdist Homebrew already verified against `sha256` above) so the
    #    bytes that hit pip are guaranteed to be the bytes we audited.
    system venv_dir/"bin/pip", "install", "--quiet", cached_download

    # 4. Expose `vg` as a real Homebrew-managed binary in `bin/`. We use
    #    a tiny shim instead of a symlink so the script's shebang resolves
    #    to the venv's python and the import path is correct without
    #    activation.
    (bin/"vg").write <<~SH
      #!/bin/bash
      exec "#{venv_dir}/bin/vg" "$@"
    SH
    chmod 0755, bin/"vg"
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
    # Version check — verifies the shim resolves to the venv binary
    assert_match "vimgym #{version}", shell_output("#{bin}/vg --version")

    # Doctor check — verifies the bundled redaction defaults shipped
    # with the wheel are accessible (regression guard for the
    # wheel-missing-defaults bug fixed in 0.1.1).
    output = shell_output("VIMGYM_PATH=#{testpath}/vault #{bin}/vg doctor 2>&1")
    assert_match "vimgym doctor", output
    assert_match "patterns loaded", output
  end
end
