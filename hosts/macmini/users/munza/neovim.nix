# Neovim's config is config/nvim at the repo root; this adds the language servers
# and formatters it uses, on top of the module's Lua and Nix tools. Go and Rust
# language servers come from each project's dev shell, with their toolchains.
{ pkgs, ... }:
{
  dotfiles.neovim.enable = true;

  programs.neovim.extraPackages = with pkgs; [
    # Shell
    bash-language-server
    shellcheck # bashls's diagnostics
    shfmt

    # JavaScript, TypeScript and web formats (JSON, YAML, HTML, CSS; prettierd also formats Markdown)
    typescript-language-server
    vscode-langservers-extracted # JSON, HTML, CSS
    yaml-language-server
    prettierd

    # TOML (also its formatter)
    taplo

    # Dockerfile
    dockerfile-language-server

    # Python: types, then linting and formatting
    basedpyright
    ruff

    # Elixir
    beamPackages.expert
  ];
}
