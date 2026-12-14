{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.homepcHomeManager = {pkgs, ...}: {
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {
        myDiscord = self.packages.${pkgs.stdenv.hostPlatform.system}.myDiscord;
        protonGe = inputs.proton-ge.packages.${pkgs.stdenv.hostPlatform.system}.default;
      };
      users.khan = {
        imports = [
          inputs.nvf.homeModules.default
          inputs.battlenet-umu.homeModules.default
          self.homeModules.nordic-theme
          self.homeModules.shell
          self.homeModules.herdr
          self.homeModules.nvim
          self.homeModules.gaming
          self.homeModules.opencode
          self.homeModules.claude
          self.homeModules.three_d_printing
          self.homeModules.ai
          self.homeModules.ssh
          self.homeModules.anki
          self.homeModules.email
        ];
        home = {
          username = "khan";
          homeDirectory = "/home/khan";
          stateVersion = "25.05";

          packages = with pkgs;
            [
              pavucontrol
              cargo
              cargo-generate
              cargo-watch
              rustc
              rust-analyzer
              rustfmt
              clippy
              pkg-config
              openssl
              gcc
              godot
              godot-export-templates-bin
              gnomeExtensions.system-monitor-tray-indicator
              wl-clipboard
              cliphist
              polychromatic
              keymapp
              hypridle
              nodejs_latest
              xwayland-satellite
              tree-sitter
              mermaid-cli
              ghostscript
              razergenie
              egl-wayland
              nix-inspect
              pear-desktop
              (with pkgs.dotnetCorePackages;
                combinePackages [
                  sdk_6_0
                  sdk_8_0
                  sdk_9_0 # Or combinePackages [sdk_8_0_1xx] for specific subversions
                  sdk_10_0
                ])
              blender
              pulseaudio
              zoom-us
            ]
            ++ (with haskellPackages; [
              ghc
              cabal-install
              haskell-language-server
              cabal2nix
              hoogle
              fast-tags
              ghci-dap
              haskell-debug-adapter
            ])
            ++ (with beamPackages; [
              elixir
              elixir-ls
              erlang
            ]);

          sessionVariables = {
            EDITOR = "nvim";
            QT_QPA_PLATFORM = "wayland";
          };

          shellAliases = let
            dotfiles = "~/dotfiles";
          in {
            ls = "lsd -A";
            nbs = ''
              sudo nixos-rebuild switch \
                --option warn-dirty false \
                --keep-going \
                --flake ${dotfiles} \
              && git -C ${dotfiles} commit -am 'chore: sync dotfiles'\
              && git -C ${dotfiles} push
            '';
            nbb = ''
              sudo nixos-rebuild build \
                --option warn-dirty false \
                --flake ${dotfiles} \
                --keep-going
            '';
          };

          file = {
            ".config/hypr/hypridle.conf".source = ../conf/hypridle.conf;
          };
        };

        programs = {
          home-manager.enable = true;

          git = {
            enable = true;
            settings = {
              user = {
                name = "khanage";
                email = "khanage@gmail.com";
                signingkey = "/run/secrets/github_personal_ssh_key";
              };
              init.defaultBranch = "main";
              credential.helper = "store";
              pull.ff = "only";
              push.autoSetupRemote = true;
              commit.gpgsign = true;
              tag.gpgsign = true;

              # Force SSH for anything on github.com so the personal key
              # (declared on the `github.com` block in modules/home/ssh.nix)
              # is always used. Longest-prefix `insteadOf` semantics mean
              # this only rewrites when nothing more specific matches.
              "url \"git@github.com:\"".insteadOf = "https://github.com/";

              gpg = {
                format = "ssh";
                program = "${pkgs.gnupg}/bin/gpg";
                ssh.allowedSignersFile = toString (pkgs.writeText "khanage-allower-signers" ''
                  khanage@gmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINDy4fzvR5IuSk56fdGu23uJxjc9M9xOnReeT4pW8A6j
                '');
              };
            };
          };
        };

        systemd.user.services.polkit-gnome-authentication-agent-1 = {
          Unit = {
            Description = "polkit-gnome-authentication-agent-1";
            Wants = ["graphical-session.target"];
            After = ["graphical-session.target"];
          };
          Install = {
            WantedBy = ["graphical-session.target"];
          };
          Service = {
            Type = "simple";
            ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
            Restart = "on-failure";
            RestartSec = 1;
            TimeoutStopSec = 10;
          };
        };

        xdg.mimeApps = {
          enable = true;
          defaultApplications = {
            "text/html" = ["firefox.desktop"];
            "x-scheme-handler/http" = ["firefox.desktop"];
            "x-scheme-handler/https" = ["firefox.desktop"];
            "x-scheme-handler/about" = ["firefox.desktop"];
            "x-scheme-handler/unknown" = ["firefox.desktop"];
            "x-scheme-handler/mailto" = ["thunderbird.desktop"];
          };
          associations.added = {
            "x-scheme-handler/mailto" = ["thunderbird.desktop"];
          };
        };
      };
    };
  };
}
