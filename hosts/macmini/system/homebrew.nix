# GUI apps from Homebrew. Everything installed is declared here, so rebuilds
# remove the rest.
{ inputs, ... }:
{
  homebrew = {
    taps = [
      "anomalyco/tap"
      "driceroland/tap"
    ];
    brews = [ "dotfiles/tap/herdr-core" ];
    casks = [
      "appcleaner"
      "bruno"
      "claude"
      "clop"
      "deckcraft"
      "discord"
      "figcraft"
      "firefox"
      "gridcraft"
      "herdr-app"
      "iina"
      "keka"
      "lightcraft"
      "linear"
      "llama-app"
      "pdfcraft"
      "proton-drive"
      "proton-pass"
      "protonvpn"
      "driceroland/tap/search"
      "anomalyco/tap/hex"
      "slack"
      "t3-code"
      "tablepro"
      "tailscale-app"
      "vectorcraft"
      "vorssaint"
      "wordcraft"
    ];
    # Everything installed is declared above, so rebuilds may remove the rest.
    onActivation = {
      upgrade = true;
      cleanup = "zap";
    };
  };
  nix-homebrew = {
    enableRosetta = true;
    # Only taps pinned in nix: the dotfiles tap, and any added as flake inputs.
    mutableTaps = false;
    taps."anomalyco/homebrew-tap" = inputs.homebrew-anomalyco;
    taps."driceroland/homebrew-tap" = inputs.homebrew-driceroland;
  };
}
