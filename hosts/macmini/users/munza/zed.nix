# Zed with vim mode and a space leader, on top of the module's defaults.
{ pkgs, ... }:
let
  # q closes a panel while you're in it.
  closeWithQ = context: action: {
    inherit context;
    bindings.q = action;
  };
in
{
  dotfiles.zed.enable = true;

  # Zed is the Homebrew cask (see the module), so tools go on the shell's PATH.
  home.packages = [ pkgs.stylua ]; # For the Lua formatter below.

  programs.zed-editor.userKeymaps = [
    {
      context = "Editor";
      bindings = {
        ctrl-h = [
          "workspace::ActivatePaneInDirection"
          "Left"
        ];
        ctrl-l = [
          "workspace::ActivatePaneInDirection"
          "Right"
        ];
        ctrl-k = [
          "workspace::ActivatePaneInDirection"
          "Up"
        ];
        ctrl-j = [
          "workspace::ActivatePaneInDirection"
          "Down"
        ];
      };
    }
    {
      context = "Editor && vim_mode == normal";
      bindings = {
        # Panels: Toggle (not ToggleFocus, which never hides) opens and focuses
        # a panel, and closes it when pressed again from inside.
        "space a a" = "agent::Toggle";
        "space f e" = "project_panel::Toggle";
        "space g g" = "git_panel::Toggle";
        "space d d" = "debug_panel::Toggle";
        "space t t" = "terminal_panel::Toggle";

        # Code
        "g d" = "editor::GoToDefinition";
        "g D" = "editor::GoToDefinitionSplit";
        "g i" = "editor::GoToImplementation";
        "g r" = "editor::FindAllReferences";
        "space c a" = "editor::ToggleCodeActions";
        "space c r" = "editor::Rename";
        "space c f" = "editor::Format";

        # Diagnostics
        "] d" = "editor::GoToDiagnostic";
        "[ d" = "editor::GoToPreviousDiagnostic";
        "space x x" = "diagnostics::Deploy";

        # Git
        "space g d" = "git::Diff";
        "space g b" = "editor::ToggleGitBlameInline";
        "] h" = "editor::GoToHunk";
        "[ h" = "editor::GoToPreviousHunk";
        "space g f" = "git::Fetch";
        "space g p" = "git::Push";
        "space g shift-p" = "git::ForcePush";
        "space g l" = "git::Pull";
        "space g shift-l" = "git::PullRebase";
        "space g s" = "git::StageAll";
        "space g u" = "git::UnstageAll";

        # Buffers and files
        shift-h = "pane::ActivatePreviousItem";
        shift-l = "pane::ActivateNextItem";
        ctrl-s = "workspace::Save";
        "space f f" = "file_finder::Toggle";
      };
    }
    {
      context = "Editor && vim_mode == visual";
      bindings."g c" = "editor::ToggleComments";
    }
    {
      # Space moves right in Zed's vim keymap, which closes which-key before it
      # shows; unbinding it makes space a pure leader key.
      context = "VimControl && !menu";
      bindings.space = null;
    }
    {
      context = "Workspace";
      bindings = {
        "ctrl-w w" = "workspace::FocusNextPart";
        "ctrl-w shift-w" = "workspace::FocusPreviousPart";
        "ctrl-\\" = "terminal_panel::Toggle";
      };
    }
    {
      # ctrl-j/k in lists, matching the pane keys above.
      context = "menu";
      bindings = {
        ctrl-j = "menu::SelectNext";
        ctrl-k = "menu::SelectPrevious";
      };
    }
    # `!Editor` and `not_editing` keep q from firing while typing.
    (closeWithQ "ProjectPanel && not_editing" "project_panel::Toggle")
    (closeWithQ "GitPanel && !Editor" "git_panel::Toggle")
    (closeWithQ "AgentPanel && !Editor" "agent::Toggle")
    (closeWithQ "DebugPanel && !Editor" "debug_panel::Toggle")
  ];

  programs.zed-editor.userSettings = {
    theme = {
      light = "Dayfox - opaque";
      dark = "Terafox - opaque";
    };
    # Maple Mono from the fonts module, with JetBrains Mono for any glyph it lacks.
    buffer_font_family = "Maple Mono NF";
    ui_font_family = "Maple Mono NF";
    buffer_font_fallbacks = [ "JetBrainsMono Nerd Font Mono" ];
    ui_font_fallbacks = [ "JetBrainsMono Nerd Font Mono" ];
    buffer_font_size = 15;
    agent_ui_font_size = 16;
    agent_buffer_font_size = 15;
    use_system_window_tabs = true;

    vim_mode = true;
    vim = {
      cursor_shape = {
        normal = "hollow";
        insert = "bar";
      };
      toggle_relative_line_numbers = true;
    };
    relative_line_numbers = "enabled";
    which_key = {
      enabled = true;
      delay_ms = 200;
    };

    tab_size = 2;
    code_lens = "menu";
    toolbar.code_actions = true;
    session.trust_all_worktrees = true;
    file_finder.modal_max_width = "large";
    # Replaces Zed's list, so its entries are repeated here.
    file_scan_exclusions = [
      "**/.git"
      "**/.svn"
      "**/.hg"
      "**/CVS"
      "**/.DS_Store"
      "**/Thumbs.db"
      "**/.classpath"
      "**/.settings"
      "**/node_modules"
      "**/dist"
      "**/out"
      "**/.next"
      "**/.turbo"
    ];

    project_panel = {
      hide_root = true;
      folder_indicator = "chevron";
      auto_fold_dirs = false;
    };

    edit_predictions = {
      provider = "copilot";
      # Shown only while holding alt.
      mode = "subtle";
    };
    agent = {
      use_modifier_to_send = true;
      single_file_review = true;
      agent_follow = true;
    };

    languages.Lua.formatter.external = {
      command = "stylua";
      arguments = [
        "--syntax=Lua54"
        "--respect-ignores"
        "--stdin-filepath"
        "{buffer_path}"
        "-"
      ];
    };
  };
}
