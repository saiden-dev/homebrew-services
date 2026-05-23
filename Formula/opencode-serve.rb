class OpencodeServe < Formula
  desc "OpenCode AI agent server — persistent serve daemon with credential loading"
  homepage "https://opencode.ai"
  version "0.1.0"
  license "MIT"

  # No source to download — this formula manages a service wrapper around
  # the opencode binary installed separately (via brew or direct download).
  url "file:///dev/null"
  sha256 "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"

  depends_on "opencode"

  def install
    # Nothing to build — the service block drives everything.
    # Touch a marker so brew doesn't complain about empty install.
    (prefix/"INSTALLED").write "opencode-serve #{version}\n"
  end

  service do
    run ["/bin/bash", "-c",
         "set -a; [ -f \"$HOME/.credentials\" ] && . \"$HOME/.credentials\"; set +a; " \
         "unset OPENCODE_SERVER_PASSWORD; " \
         "exec #{HOMEBREW_PREFIX}/bin/opencode serve --hostname 127.0.0.1 --port 4096"]
    working_dir Dir.home
    environment_variables PATH: std_service_path_env
    keep_alive crashed: true, successful_exit: false
    log_path var/"log/opencode-serve.log"
    error_log_path var/"log/opencode-serve.log"
  end

  test do
    system Formula["opencode"].opt_bin/"opencode", "--version"
  end
end
