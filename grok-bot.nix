# Grok Bot (xAI's desktop agent app): the official Linux AppImage, wrapped for
# NixOS. Not in nixpkgs. Unfree - allowed by name in configuration.nix.
#
# Its desktop entry is installed with Exec pointing at this wrapper, because
# sign-in comes back through its grokbot:// URL scheme.
#
# Bump: x.ai/bot's "More downloads" AppImage link redirects to the versioned file -
#   curl -sI https://api2.cursor.sh/updates/download/stable/linux-x64/grok-bot-6f47c900083d6a0c | grep -i '^location'
# then set version, url and hash (`nix store prefetch-file --json <url>`).
{ lib, appimageTools, fetchurl }:

let
  pname = "grok-bot";
  version = "0.75.8";
  src = fetchurl {
    url = "https://downloads.cursor.com/grokbot/stable/039d88c52f45f8af72fbe7379bc426c171edf62b/linux/x64/Grok_Bot_${version}.AppImage";
    hash = "sha256-OM1gaqpIUIyZazUGjKNMfllvXBGuN3Zg2vokoa3hGGM=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${contents}/grok-bot.desktop $out/share/applications/grok-bot.desktop
    substituteInPlace $out/share/applications/grok-bot.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=grok-bot --no-sandbox %U'
    cp -r ${contents}/usr/share/icons $out/share/
  '';

  meta = {
    description = "xAI's Grok Bot desktop agent app";
    homepage = "https://x.ai/bot";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "grok-bot";
  };
}
