class NoxMaschine < Formula
  desc "Maschine Mikro MK3 as a controller for REAPER"
  homepage "https://github.com/nox-modus/maschine-mikro-mk3-reaper"
  url "https://github.com/nox-modus/maschine-mikro-mk3-reaper.git",
      tag:      "v1.0.0",
      revision: "7fe76157613868a5d088c76062f8d3075ffa79ec"
  license "MIT"

  depends_on :macos

  def install
    system "swiftc", "-O", "-parse-as-library", "tools/bridge/nox_bridge.swift", "-o", "tools/bridge/nox_bridge"

    # Same folders as in the repository: the bridge and the scripts find each other by them.
    libexec.install "config"
    (libexec/"tools").install "tools/realearn", "tools/repeat", "tools/nox-maschine.sh"
    (libexec/"tools/bridge").install "tools/bridge/nox_bridge", "tools/bridge/reconnect.sh"

    # Backups and recordings live outside of the version folder, so an update keeps them.
    ln_s var/"nox-maschine/state", libexec/"tools/realearn/state"
    ln_s var/"nox-maschine/recordings", libexec/"tools/bridge/build"

    (bin/"nox-maschine").write_env_script libexec/"tools/nox-maschine.sh",
                                          NOX_HOME: opt_libexec, NOX_VERSION: version.to_s
  end

  post_install_steps do
    mkdir_p "nox-maschine/state/backups", base: :var
    mkdir_p "nox-maschine/recordings", base: :var
  end

  def caveats
    <<~EOS
      1. Connect the Maschine and start the bridge, now and at every login:
           brew services start nox-maschine
      2. Open REAPER and install the preset and the scripts:
           nox-maschine setup
      3. Enable the MIDI ports and add ReaLearn:
           #{homepage}/blob/main/docs/install.md

      To use the Maschine with Native Instruments' software:
        brew services stop nox-maschine
    EOS
  end

  service do
    run [opt_bin/"nox-maschine", "bridge"]
    keep_alive crashed: true
    process_type :interactive
    log_path var/"log/nox-maschine.log"
    error_log_path var/"log/nox-maschine.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nox-maschine version")
    refute_match "FAIL", shell_output("#{bin}/nox-maschine bridge --self-test")
    assert_path_exists libexec/"tools/realearn/NOX - install.lua"
  end
end
