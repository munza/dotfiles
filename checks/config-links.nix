# Checks the config/ lookup on the example host: its own file wins over the
# shared one, a shared-only file is found, a missing one isn't, and folder
# listings cover the shared config/.
{ pkgs, flake, ... }:
let
  inherit (pkgs) lib;
  inherit (flake.darwinConfigurations.example.config.home-manager.users.example.lib.dotfiles)
    resolve
    files
    dirs
    ;

  failures = lib.runTests {
    testHostWins = {
      expr = resolve "nvim";
      expected = "hosts/example/config/nvim";
    };
    testSharedOnly = {
      expr = resolve "AGENTS.md";
      expected = "config/AGENTS.md";
    };
    testMissing = {
      expr = resolve "no-such-file";
      expected = null;
    };
    testFiles = {
      expr = builtins.elem "opencode.json" (files "opencode");
      expected = true;
    };
    testDirs = {
      expr = builtins.elem "pr-explain" (dirs "skills");
      expected = true;
    };
  };
in
if failures == [ ] then
  pkgs.runCommand "config-links-tests" { } "touch $out"
else
  throw "config-links tests failed: ${builtins.toJSON failures}"
