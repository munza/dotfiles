# Command-line tools and languages for every user on this Mac, and the binary
# caches that serve some of them.
{ perSystem, ... }:
{
  environment.systemPackages = with perSystem.nixpkgs; [
    # Everyday CLI
    curl
    httpie
    jq
    yq-go # jq for YAML and TOML
    gping
    tealdeer
    watchexec # rerun a command on file changes
    hyperfine # benchmark commands
    bat
    ripgrep
    dust
    duf
    procs
    trash-cli
    gitleaks
    tuios # on trial next to herdr

    # Containers (docker itself comes with the colima module)
    kubectl
    k9s
    lazydocker

    # Build environments
    devenv
    openssl
    pkgconf

    # Languages and their tools
    beamPackages.elixir_1_20
    go
    golangci-lint
    gopls
    gotools
    delve
    python3
    uv
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
    cargo-watch
    nodejs

    # Security and local AI
    nmap
    llama-cpp
  ];

  # Prebuilt binaries for devenv projects and the llm-agents packages.
  nix.settings = {
    extra-substituters = [
      "https://devenv.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };
}
