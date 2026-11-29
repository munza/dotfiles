# Shared setup for coding agents (pi, Claude Code, and others that read
# ~/.agents):
#
# Rules: AGENTS.md from the host's config/ or the shared config/ (see
# config-links.nix), when there is one, is linked to ~/.pi/agent/AGENTS.md and
# ~/.claude/CLAUDE.md, pointing at the checkout so edits apply at once.
#
# Skills: dotfiles.agents.skills are installed with the `skills` CLI
# (skills.sh) on every switch, so each one is refreshed to the latest from its
# repo. They land in ~/.agents/skills and are linked into ~/.claude/skills.
# Skills other tools install (herdr) are left alone.
# Removing an entry doesn't uninstall the skill: skills remove -g <name>
# Skills written in this repo live in config/skills/ (or a host's
# config/skills/) and are linked into both folders the same way as the rules.
{ flake, ... }:
flake.lib.mkModule {
  name = "agents";
  description = "shared rules and skills for coding agents";
  enable = false;

  imports = [
    (
      { lib, ... }:
      {
        options.dotfiles.agents.skills = lib.mkOption {
          type = lib.types.attrsOf (lib.types.nonEmptyListOf lib.types.str);
          default = { };
          example = {
            "anthropics/skills" = [ "skill-creator" ];
          };
          description = "Skills to install, by the repo they come from (in any form `skills add` takes), refreshed on every switch.";
        };
      }
    )
  ];

  glue =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.dotfiles.agents;
      inherit (config.lib.dotfiles) resolve dirs link;
      rules = resolve "AGENTS.md";

      install = source: skills: ''
        run ${lib.getExe pkgs.skills} ${
          lib.escapeShellArgs (
            [
              "add"
              source
              "-g"
              "-y"
              "-a"
              "pi"
              "-a"
              "claude-code"
              "-s"
            ]
            ++ skills
          )
        } > /dev/null \
          || warnEcho "skills: could not install ${source}; keeping what is there"
      '';
    in
    lib.mkMerge [
      (lib.mkIf (rules != null) {
        home.file = {
          ".pi/agent/AGENTS.md".source = link rules;
          ".claude/CLAUDE.md".source = link rules;
        };
      })
      {
        home.file = lib.mergeAttrsList (
          map (
            name:
            lib.genAttrs [ ".claude/skills/${name}" ".agents/skills/${name}" ] (_: {
              source = link (resolve "skills/${name}");
            })
          ) (dirs "skills")
        );
      }
      (lib.mkIf (cfg.skills != { }) {
        # The CLI fetches repos with git; a failed fetch warns instead of failing the
        # switch. XDG_STATE_HOME keeps its lock file where your shell's `skills` looks.
        home.activation.agentSkills = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          (
            export DISABLE_TELEMETRY=1 XDG_STATE_HOME="${config.xdg.stateHome}" PATH="${pkgs.git}/bin:$PATH"
            ${lib.concatStrings (lib.mapAttrsToList install cfg.skills)}
          )
        '';
      })
    ];
}
