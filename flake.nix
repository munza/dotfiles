{
  description = "A reproducible macOS setup with nix-darwin and home-manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    # Claude Code, OpenCode and pi; not following nixpkgs keeps its binary cache usable.
    llm-agents.url = "github:numtide/llm-agents.nix";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    # The Search browser's cask, for hosts/macmini.
    homebrew-driceroland = {
      url = "github:driceroland/homebrew-tap";
      flake = false;
    };
    # The Hex dictation app's cask, for hosts/macmini.
    homebrew-anomalyco = {
      url = "github:anomalyco/homebrew-tap";
      flake = false;
    };

    # Declarative disk partitioning, for hosts/homelab's install.
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    # The TV dashboard that hosts/homelab serves.
    tv-dashboard.url = "github:munza/tv-dashboard";
    tv-dashboard.inputs.nixpkgs.follows = "nixpkgs";

    blueprint.url = "github:numtide/blueprint";
    blueprint.inputs.nixpkgs.follows = "nixpkgs";

    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs:
    inputs.blueprint {
      inherit inputs;
      # x86_64-linux for hosts/homelab, and so CI can build checks on a Linux runner.
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];
    };
}
