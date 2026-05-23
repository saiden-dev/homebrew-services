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
    opencode_bin = Formula["opencode"].opt_bin/"opencode"

    # Install the wrapper script that sources credentials before exec
    (bin/"opencode-serve-wrapper").write <<~BASH
      #!/bin/bash
      # Source credentials (API keys, tokens) from the crontab-refreshed dotenv file
      set -a
      [ -f "$HOME/.credentials" ] && . "$HOME/.credentials"
      set +a

      # No server password — LAN-only, no auth required
      unset OPENCODE_SERVER_PASSWORD

      exec #{opencode_bin} serve --hostname 127.0.0.1 --port 4096
    BASH
    chmod 0755, bin/"opencode-serve-wrapper"
  end

  service do
    run [opt_bin/"opencode-serve-wrapper"]
    working_dir Dir.home
    environment_variables PATH: std_service_path_env
    keep_alive crashed: true, successful_exit: false
    log_path var/"log/opencode-serve.log"
    error_log_path var/"log/opencode-serve.log"
  end

  test do
    assert_predicate bin/"opencode-serve-wrapper", :exist?
    assert_predicate bin/"opencode-serve-wrapper", :executable?
  end
end
