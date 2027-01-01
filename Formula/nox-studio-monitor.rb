class NoxStudioMonitor < Formula
  desc "Watches and tests MIDI, audio and USB in a home studio"
  homepage "https://github.com/nox-modus/nox-studio-monitore"
  url "https://github.com/nox-modus/nox-studio-monitore.git",
      tag:      "v0.3.0",
      revision: "669977c008afc301c6cbdecd5e950c1b14f493b7"
  license "MIT"

  depends_on :macos

  def install
    system "./build.sh"
    prefix.install "NOX-STUDIO-Monitor.app"
    app = opt_prefix/"NOX-STUDIO-Monitor.app"
    # Without options: open the app. With options, such as --selftest: run it in the terminal.
    (bin/"nox-studio-monitor").write <<~SH
      #!/bin/sh
      [ $# -eq 0 ] && exec open "#{app}"
      exec "#{app}/Contents/MacOS/NOX-STUDIO-Monitor" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start the app once with:
        nox-studio-monitor
      From then on you find it in Spotlight, Raycast and ~/Applications.

      Before you uninstall it, remove that starter with:
        nox-studio-monitor --remove-from-applications
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nox-studio-monitor --version")
  end
end
