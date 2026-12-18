_: {
  flake.homeModules.claude = {
    config,
    pkgs,
    ...
  }: let
    ai-dlc-rules = pkgs.fetchzip {
      url = "https://github.com/awslabs/aidlc-workflows/releases/download/v0.1.8/ai-dlc-rules-v0.1.8.zip";
      sha256 = "sha256-sufJZHpP76RWJSrsl+eHoNQuWGeyd8JOG0RYgsE3fa8=";
      stripRoot = false;
    };
  in {
    programs.claude-code = {
      enable = true;
      enableMcpIntegration = true;
      context = ''
        ## General behaviour

        Always use chrome instead of your builtin browser.

        Always use bash for scripting.

        ## Environments and dependencies

        This system uses nix with direnv for all dependencies. The configuration is stored at ~/dotfiles regardless of the host.

        - ALWAYS use a devshell loaded via direnv/.envrc with "use flake", except in ~/dotfiles
        - If there is no .envrc at a project root, ask to create a new flake.nix, call the devshell with .envrc, and add the flake.nix to git, except in ~/dotfiles.
        - Run `direnv allow` if needed.
        - ALWAYS use the project flake.nix to add dependencies or introduce new tools to the command line
        - Ensure .direnv/ is in the .gitignore file

        ## Global CLAUDE.md

        This file (~/.claude/CLAUDE.md) is managed declaratively by home-manager.
        The source of truth is ~/dotfiles/modules/home/claude.nix (programs.claude-code.context).
        Do NOT edit ~/.claude/CLAUDE.md directly — changes will be overwritten on the next home-manager switch.
        To update these instructions, edit the nix file and rebuild.

        ## AI-DLC

        AI-DLC (AI-Driven Development Life Cycle) rules are managed by nix and available at:
        - ~/.claude/ai-dlc/core-workflow.md  (core rules)
        - ~/.claude/ai-dlc/rule-details/      (detailed rules)

        Use the /ai-dlc command to initialize a new AI-DLC project in a directory.
      '';

      commands.ai-dlc = ''
        ---
        description: Initialize a new AI-DLC project in a directory
        ---
        Initialize a new AI-DLC project in the directory: $ARGUMENTS

        Steps:
        1. Create the directory $ARGUMENTS if it doesn't exist
        2. Copy ~/.claude/ai-dlc/core-workflow.md to $ARGUMENTS/AGENTS.md
        3. Copy the contents of ~/.claude/ai-dlc/rule-details/ to $ARGUMENTS/.aidlc-rule-details/
        4. Confirm all files are in place and show the resulting directory structure
      '';
    };

    # Writable symlink into the repo: changes made via /config land in git.
    # Theme "dark-ansi" uses the terminal palette, which kitty sets to Nord.
    home.file.".claude/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/modules/home/claude/settings.json";

    home.file.".claude/ai-dlc/core-workflow.md".source = "${ai-dlc-rules}/aidlc-rules/aws-aidlc-rules/core-workflow.md";
    home.file.".claude/ai-dlc/rule-details".source = "${ai-dlc-rules}/aidlc-rules/aws-aidlc-rule-details";
  };
}
