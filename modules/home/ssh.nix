# SSH client config, written to ~/.ssh/config (move a hand-written one aside
# before the first switch). Defaults load keys into the agent on first use and
# keep their passphrases in the macOS keychain, so you type each one once.
# Hosts go in the host, e.g.
#   programs.ssh.settings."server".HostName = "203.0.113.5";
{ flake, ... }:
flake.lib.mkModule {
  name = "ssh";
  description = "the SSH client config";
  enable = false;

  glue.programs.ssh = {
    enable = true;
    # home-manager's old defaults are going away; set what's wanted below.
    enableDefaultConfig = false;
  };

  defaults.programs.ssh.settings."*" = {
    AddKeysToAgent = "yes";
    # UseKeychain is Apple's own option; IgnoreUnknown keeps Nix's ssh from
    # failing on it. IgnoreUnknown must come first.
    IgnoreUnknown = "UseKeychain";
    UseKeychain = "yes";
  };
}
