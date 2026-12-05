class YabaiMacos27 < Formula
  desc "Yabai with pinned macOS 27 scripting-addition compatibility fixes"
  homepage "https://github.com/asmvik/yabai/issues/2832"
  url "https://github.com/LCS-Dev-Ergos/yabai/archive/c5e27b2838e0e6979fdcdf8dcf8e8dfb36096128.tar.gz"
  version "7.1.25-macos27.1"
  sha256 "de37e581f08ad4cb96b071c7a36ea890b80a19b78657ad762cbbb659005ec5b0"
  license "MIT"

  keg_only "it is a macOS 27 compatibility build of yabai"

  depends_on :macos
  depends_on arch: :arm64

  def install
    inreplace "src/osax/common.h", '"2.1.31"', '"2.1.31.1"'

    inreplace "src/sa.m",
              "if ((attrib & OSAX_ATTRIB_ALL) == OSAX_ATTRIB_ALL) {",
              <<~C.strip
                uint32_t required_attrib = OSAX_ATTRIB_ALL;
                        NSOperatingSystemVersion os_version = [[NSProcessInfo processInfo] operatingSystemVersion];
                        if (os_version.majorVersion == 27) {
                            required_attrib &= ~(OSAX_ATTRIB_DPPM | OSAX_ATTRIB_MOV_SPACE | OSAX_ATTRIB_SET_WINDOW);
                        }
                        if ((attrib & required_attrib) == required_attrib) {
              C

    old_detection = <<~'C'
                  debug("%s: MISSION_CONTROL_ENTER %lld\n", __FUNCTION__, sid);
                  g_mission_control_sid = sid;
                  event_loop_post(&g_event_loop, MISSION_CONTROL_SHOW_ALL_WINDOWS, NULL, 0);
    C
    new_detection = <<~'C'
                  CFStringRef name = SLSSpaceCopyName(g_connection, sid);
                  if (!name) return;

                  if (CFEqual(name, CFSTR("SpacesBarWindowController"))) {
                      g_mission_control_sid = sid;
                      event_loop_post(&g_event_loop, MISSION_CONTROL_SHOW_ALL_WINDOWS, NULL, 0);
                  }

                  CFRelease(name);
    C
    inreplace "src/event_loop.c", old_detection.lines.map { |line| "            #{line}" }.join,
              new_detection.lines.map { |line| line.strip.empty? ? "\n" : "            #{line}" }.join

    system "make", "-j1", "install"
    system "lipo", "bin/yabai", "-thin", "arm64", "-output", "bin/yabai-native"
    mv "bin/yabai-native", "bin/yabai"
    system "codesign", "-f", "-s", "-", "-i", "com.asmvik.yabai", "bin/yabai"
    bin.install "bin/yabai"
    man1.install "doc/yabai.1"
  end
end
