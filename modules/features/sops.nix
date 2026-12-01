{inputs, ...}: {
  flake.nixosModules = {
    # NixOS-side sops module (shared by every NixOS host)
    homepcSops = {config, ...}: {
      imports = [inputs.sops-nix.nixosModules.sops];

      sops = {
        # Derive the host's age key from its SSH host key.
        # This means we don't have to manage a separate age key per host.
        age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];

        # Disable GnuPG; we use age exclusively.
        gnupg.sshKeyPaths = [];
        secrets = {
          "wifi_password" = {
            sopsFile = ../../secrets/home/wifi.yaml;
            format = "yaml";
          };
          "github_personal_ssh_key" = {
            sopsFile = ../../secrets/common/github_personal_ssh.yaml;
            format = "yaml";
            owner = "khan";
            mode = "0400";
          };
          # Private key used to access the home machines. This secret is
          # encrypted only for homepc and the admin age key.
          "personal_ssh_private_key" = {
            sopsFile = ../../secrets/homepc/ssh_ed25519.yaml;
            format = "yaml";
            key = "ssh_private_key";
            path = "/home/khan/.ssh/id_ed25519";
            owner = "khan";
            mode = "0400";
          };
          "instawow_curseforge" = {
            sopsFile = ../../secrets/home/instawow.yaml;
            format = "yaml";
            key = "curse_forge";
            owner = "khan";
            mode = "0400";
          };
        };
        templates."wifi-env" = {
          content = ''
            wifi_password=${config.sops.placeholder.wifi_password}
          '';
        };
        templates."instawow-config" = {
          content = ''
            {
              "access_tokens": {
                "cfcore": "${config.sops.placeholder.instawow_curseforge}",
                "github": null,
                "wago_addons": null
              }
            }
          '';
          path = "/home/khan/.config/instawow/config.json";
          owner = "khan";
          mode = "0400";
        };
      };
    };

    thebrainSops = {config, ...}: {
      imports = [inputs.sops-nix.nixosModules.sops];

      sops = {
        age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];
        secrets = {
          "wifi_password" = {
            sopsFile = ../../secrets/home/wifi.yaml;
            format = "yaml";
          };
          "k8s_token" = {
            sopsFile = ../../secrets/home/k8s_token.yaml;
            format = "yaml";
          };
          "grafana_admin_password" = {
            sopsFile = ../../secrets/home/grafana.yaml;
            format = "yaml";
          };
          "spaceship-api-key" = {
            sopsFile = ../../secrets/home/spaceship.yaml;
            format = "yaml";
            key = "api_key";
          };
          "spaceship-api-secret" = {
            sopsFile = ../../secrets/home/spaceship.yaml;
            format = "yaml";
            key = "api_secret";
          };
          "plex_claim" = {
            sopsFile = ../../secrets/home/plex.yaml;
            format = "yaml";
            key = "plex_claim";
          };
          "expressvpn_username" = {
            sopsFile = ../../secrets/home/expressvpn.yaml;
            format = "yaml";
            key = "openvpn_username";
          };
          "expressvpn_password" = {
            sopsFile = ../../secrets/home/expressvpn.yaml;
            format = "yaml";
            key = "openvpn_password";
          };
        };

        templates = {
          "wifi-env" = {
            content = ''
              wifi_password=${config.sops.placeholder.wifi_password}
            '';
          };
          "spaceship-credentials" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: spaceship-credentials
                namespace: cert-manager
              stringData:
                api-key: ${config.sops.placeholder."spaceship-api-key"}
                api-secret: ${config.sops.placeholder."spaceship-api-secret"}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/01-spaceship-credentials.yaml";
            mode = "0600";
          };
          "plex-claim-manifest" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: plex-claim
                namespace: default
              stringData:
                plex_claim: ${config.sops.placeholder.plex_claim}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/01-plex-claim-secret.yaml";
            mode = "0600";
          };
          "expressvpn-credentials-manifest" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: expressvpn-credentials
                namespace: default
              stringData:
                username: ${config.sops.placeholder.expressvpn_username}
                password: ${config.sops.placeholder.expressvpn_password}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/01-expressvpn-credentials.yaml";
            mode = "0600";
          };
        };
      };
    };

    pinkySops = {config, ...}: {
      imports = [inputs.sops-nix.nixosModules.sops];

      sops = {
        age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];
        secrets = {
          "wifi_password" = {
            sopsFile = ../../secrets/home/wifi.yaml;
            format = "yaml";
          };
          "k8s_token" = {
            sopsFile = ../../secrets/home/k8s_token.yaml;
            format = "yaml";
          };
          "grafana_admin_password" = {
            sopsFile = ../../secrets/home/grafana.yaml;
            format = "yaml";
          };
          "plex_claim" = {
            sopsFile = ../../secrets/home/plex.yaml;
            format = "yaml";
            key = "plex_claim";
          };
          "expressvpn_username" = {
            sopsFile = ../../secrets/home/expressvpn.yaml;
            format = "yaml";
            key = "openvpn_username";
          };
          "expressvpn_password" = {
            sopsFile = ../../secrets/home/expressvpn.yaml;
            format = "yaml";
            key = "openvpn_password";
          };
        };
        templates = {
          "wifi-env" = {
            content = ''
              wifi_password=${config.sops.placeholder.wifi_password}
            '';
          };
          "grafana-helm-values" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: grafana-helm-values
                namespace: monitoring
              stringData:
                values.yaml: |
                  grafana:
                    adminPassword: ${config.sops.placeholder.grafana_admin_password}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/grafana-helm-values-secret.yaml";
            mode = "0600";
          };
          "plex-claim-manifest" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: plex-claim
                namespace: default
              stringData:
                plex_claim: ${config.sops.placeholder.plex_claim}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/01-plex-claim-secret.yaml";
            mode = "0600";
          };
          "expressvpn-credentials-manifest" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: expressvpn-credentials
                namespace: default
              stringData:
                username: ${config.sops.placeholder.expressvpn_username}
                password: ${config.sops.placeholder.expressvpn_password}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/01-expressvpn-credentials.yaml";
            mode = "0600";
          };
        };
      };
    };

    marvinSops = {config, ...}: {
      imports = [inputs.sops-nix.nixosModules.sops];

      sops = {
        age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];
        secrets = {
          "wifi_password" = {
            sopsFile = ../../secrets/home/wifi.yaml;
            format = "yaml";
          };
          "k8s_token" = {
            sopsFile = ../../secrets/home/k8s_token.yaml;
            format = "yaml";
          };
          "grafana_admin_password" = {
            sopsFile = ../../secrets/home/grafana.yaml;
            format = "yaml";
          };
          "plex_claim" = {
            sopsFile = ../../secrets/home/plex.yaml;
            format = "yaml";
            key = "plex_claim";
          };
          "expressvpn_username" = {
            sopsFile = ../../secrets/home/expressvpn.yaml;
            format = "yaml";
            key = "openvpn_username";
          };
          "expressvpn_password" = {
            sopsFile = ../../secrets/home/expressvpn.yaml;
            format = "yaml";
            key = "openvpn_password";
          };
        };
        templates = {
          "wifi-env" = {
            content = ''
              wifi_password=${config.sops.placeholder.wifi_password}
            '';
          };
          "grafana-helm-values" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: grafana-helm-values
                namespace: monitoring
              stringData:
                values.yaml: |
                  grafana:
                    adminPassword: ${config.sops.placeholder.grafana_admin_password}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/grafana-helm-values-secret.yaml";
            mode = "0600";
          };
          "plex-claim-manifest" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: plex-claim
                namespace: default
              stringData:
                plex_claim: ${config.sops.placeholder.plex_claim}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/01-plex-claim-secret.yaml";
            mode = "0600";
          };
          "expressvpn-credentials-manifest" = {
            content = ''
              apiVersion: v1
              kind: Secret
              metadata:
                name: expressvpn-credentials
                namespace: default
              stringData:
                username: ${config.sops.placeholder.expressvpn_username}
                password: ${config.sops.placeholder.expressvpn_password}
            '';
            path = "/var/lib/rancher/k3s/server/manifests/01-expressvpn-credentials.yaml";
            mode = "0600";
          };
        };
      };
    };
  };

  # Darwin-side sops module. macOS doesn't auto-generate SSH host keys,
  # but they exist on this machine (created when Remote Login was toggled),
  # so we reuse the same approach as NixOS hosts.
  flake.darwinModules.sops = {
    imports = [inputs.sops-nix.darwinModules.sops];

    sops = {
      age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];
      gnupg.sshKeyPaths = [];
      secrets = {
        # GitHub Personal Access Token for the github-mcp-server.
        # Encrypted file must contain a `github_token:` key.
        # Edit with: sops secrets/work/github.yaml
        "github_token" = {
          sopsFile = ../../secrets/work/github.yaml;
          owner = "khanthompson";
          mode = "0400";
        };

        # GPG private key (armored) used to sign git commits.
        # Encrypted file must contain a `gpg_private_key:` key.
        # Decrypted to a file, then imported into the user keyring by a
        # home-manager activation script (see modules/home/workLegacy.nix).
        # Edit with: sops secrets/work/gpg.yaml
        "gpg_private_key" = {
          sopsFile = ../../secrets/work/gpg.yaml;
          owner = "khanthompson";
          mode = "0400";
        };

        # Kerberos configuration for SQL Server authentication.
        # Encrypted file must contain a `krb5_conf` key.
        # Edit with: sops secrets/work/krb5.yaml
        "krb5_conf" = {
          sopsFile = ../../secrets/work/krb5.yaml;
          owner = "khanthompson";
          mode = "0644";
        };

        # SSH private key for the personal (khanage) GitHub account.
        # Encrypted file must contain a `github_personal_ssh_key:` key.
        # Referenced as an IdentityFile by the personal github.com SSH host
        # (see modules/home/ssh.nix). Lives in secrets/common so both hosts
        # can decrypt it.
        # Edit with: sops secrets/common/github_personal_ssh.yaml
        "github_personal_ssh_key" = {
          sopsFile = ../../secrets/common/github_personal_ssh.yaml;
          owner = "khanthompson";
          mode = "0400";
        };

        # Azure DevOps Personal Access Token for work.
        # Encrypted file must contain an `azure_devops_token:` key.
        # Edit with: sops secrets/work/azdo_pat.yaml
        "azure_devops_token" = {
          sopsFile = ../../secrets/work/azdo_pat.yaml;
          owner = "khanthompson";
          mode = "0400";
        };

        # Jira API token for work (Atlassian).
        # Encrypted file must contain a `jira_api_key:` key.
        # Edit with: sops secrets/work/jira.yaml
        "jira_api_key" = {
          sopsFile = ../../secrets/work/jira.yaml;
          owner = "khanthompson";
          mode = "0400";
        };

        # SSH private key for the PointsBet enterprise GitHub account.
        # Encrypted file must contain a `github_work_ssh_key:` key.
        # Referenced as an IdentityFile by the `github.com-work` SSH alias
        # host declared in modules/home/workLegacy.nix. URL rewrites in the
        # git config route any PointsBet / PointsBet-Price org URL through
        # that alias so this key is used for org repos only.
        # Edit with: sops secrets/work/github_work_ssh.yaml
        "github_work_ssh_key" = {
          sopsFile = ../../secrets/work/github_work_ssh.yaml;
          owner = "khanthompson";
          mode = "0400";
        };
      };
    };
  };
}
