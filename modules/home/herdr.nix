# Extension module for programs.herdr that lazily installs declared plugins
# when Herdr is first run, rather than doing network access during activation.
_: {
  flake.homeModules.herdr = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.programs.herdr;

    pluginType = lib.types.submodule {
      options = {
        repo = lib.mkOption {
          type = lib.types.str;
          description = ''
            GitHub repository in the form <owner>/<repo>[/<subdir>].
            Passed directly to `herdr plugin install`.
          '';
          example = "ogulcancelik/herdr-browser";
        };

        ref = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Optional git ref (branch, tag, or commit SHA) to pin the plugin.";
          example = "main";
        };
      };
    };

    pluginChecks =
      lib.concatMapStrings (plugin: let
        parts = lib.splitString "/" plugin.repo;
        owner = builtins.elemAt parts 0;
        repo = builtins.elemAt parts 1;
        refFlag =
          if plugin.ref != null
          then "--ref ${lib.escapeShellArg plugin.ref}"
          else "";
        repoArg = lib.escapeShellArg plugin.repo;
      in ''
        if ! "$herdrReal" plugin list --json 2>/dev/null | \
          ${lib.getExe pkgs.jq} -e --arg owner ${lib.escapeShellArg owner} \
            --arg repo ${lib.escapeShellArg repo} \
            '.result.plugins | any(.[]; .source.owner == $owner and .source.repo == $repo)' \
            >/dev/null 2>&1; then
          echo "herdr: installing plugin ${plugin.repo}"
          "$herdrReal" plugin install ${repoArg} -y ${refFlag} || \
            echo "herdr: could not install ${plugin.repo}; continuing without it" >&2
        fi
      '')
      cfg.plugins;

    wrappedHerdr = pkgs.symlinkJoin {
      name = "herdr-with-declared-plugins";
      paths = [pkgs.herdr];
      meta.mainProgram = "herdr";
      postBuild = ''
        mv "$out/bin/herdr" "$out/bin/.herdr-real"
        cat > "$out/bin/herdr" <<'HERDR_WRAPPER'
        #!${pkgs.runtimeShell}
        herdrReal="$(dirname "$0")/.herdr-real"
        export PATH="${lib.makeBinPath [pkgs.git pkgs.openssh]}:$PATH"
        export XDG_CONFIG_HOME=${lib.escapeShellArg config.xdg.configHome}
        export XDG_DATA_HOME=${lib.escapeShellArg config.xdg.dataHome}

        # Plugin-management commands must reach the real CLI directly. Avoid
        # a network check for help/version requests, too.
        case "''${1-}" in
          plugin|--help|-h|--version|version) ;;
          *)
            ${pluginChecks}
            ;;
        esac

        exec "$herdrReal" "$@"
        HERDR_WRAPPER
        chmod +x "$out/bin/herdr"
      '';
    };
  in {
    options.programs.herdr.plugins = lib.mkOption {
      type = lib.types.listOf pluginType;
      default = [];
      description = ''
        List of herdr plugins to install via `herdr plugin install`.
        The wrapper installs missing plugins when Herdr is run, not during
        Home Manager activation. Plugins not in this list are left installed.
      '';
      example = lib.literalExpression ''
        [
          { repo = "ogulcancelik/herdr-browser"; }
        ]
      '';
    };

    config = lib.mkIf cfg.enable {
      programs.herdr.package = lib.mkForce wrappedHerdr;
    };
  };
}
