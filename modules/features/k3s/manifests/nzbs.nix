_: {
  "0-sabnzb-config-local-pvc".content = {
    apiVersion = "v1";
    kind = "PersistentVolumeClaim";
    metadata = {
      name = "sabnzb-config-local";
      namespace = "default";
    };
    spec = {
      accessModes = ["ReadWriteOnce"];
      storageClassName = "longhorn-fast";
      resources.requests.storage = "5Gi";
    };
  };

  "1-sabnzb-deployment".content = {
    apiVersion = "apps/v1";
    kind = "Deployment";
    metadata = {
      name = "sabnzb";
      namespace = "default";
    };
    spec = {
      replicas = 1;
      selector = {
        matchLabels = {
          app = "sabnzb";
        };
      };
      template = {
        metadata = {
          labels = {
            app = "sabnzb";
          };
        };
        spec = {
          volumes = [
            {
              name = "sabnzb-config";
              persistentVolumeClaim = {
                claimName = "sabnzb-config-local";
              };
            }
            {
              name = "downloads-incomplete";
              nfs = {
                server = "192.168.1.171";
                path = "/volume1/docker/sabnzb/incomplete";
              };
            }
            {
              name = "downloads";
              nfs = {
                server = "192.168.1.171";
                path = "/volume1/docker/downloads";
              };
            }
            {
              name = "tun-device";
              hostPath = {
                path = "/dev/net/tun";
                type = "CharDevice";
              };
            }
          ];
          containers = [
            {
              name = "gluetun";
              image = "qmcgaw/gluetun:latest";
              securityContext.capabilities.add = ["NET_ADMIN"];
              volumeMounts = [
                {
                  name = "tun-device";
                  mountPath = "/dev/net/tun";
                }
              ];
              env = [
                {
                  name = "VPN_SERVICE_PROVIDER";
                  value = "expressvpn";
                }
                {
                  name = "VPN_TYPE";
                  value = "openvpn";
                }
                {
                  name = "OPENVPN_USER";
                  valueFrom.secretKeyRef = {
                    name = "expressvpn-credentials";
                    key = "username";
                  };
                }
                {
                  name = "OPENVPN_PASSWORD";
                  valueFrom.secretKeyRef = {
                    name = "expressvpn-credentials";
                    key = "password";
                  };
                }
                {
                  name = "SERVER_COUNTRIES";
                  value = "USA";
                }
                {
                  name = "FIREWALL_INPUT_PORTS";
                  value = "8080";
                }
                {
                  name = "FIREWALL_OUTBOUND_SUBNETS";
                  value = "10.0.0.0/8,172.16.0.0/12,192.168.0.0/16";
                }
              ];
            }
            {
              name = "sabnzb";
              image = "lscr.io/linuxserver/sabnzbd:latest";
              env = [
                {
                  name = "PUID";
                  value = "1000";
                }
                {
                  name = "PGID";
                  value = "1000";
                }
                {
                  name = "TZ";
                  value = "Australia/Melbourne";
                }
                {
                  name = "SABNZBD__SERVER__VERIFY_XFF_HEADER";
                  value = "1";
                }
                {
                  name = "SABNZBD__SERVER__XFF_TRUSTED_HOSTS";
                  value = "10.0.0.0/8";
                }
              ];
              ports = [
                {containerPort = 8080;}
              ];
              volumeMounts = [
                {
                  name = "sabnzb-config";
                  mountPath = "/config";
                }
                {
                  name = "downloads";
                  mountPath = "/downloads";
                }
                {
                  name = "downloads-incomplete";
                  mountPath = "/incomplete-downloads";
                }
              ];
            }
          ];
        };
      };
    };
  };

  "2-sabnzb-service".content = {
    apiVersion = "v1";
    kind = "Service";
    metadata = {
      name = "sabnzb";
      namespace = "default";
    };
    spec = {
      selector = {
        app = "sabnzb";
      };
      ports = [
        {
          name = "http";
          protocol = "TCP";
          port = 8080;
          targetPort = 8080;
        }
      ];
      type = "ClusterIP";
    };
  };

  "3-sabnzb-ingress".content = {
    apiVersion = "traefik.io/v1alpha1";
    kind = "IngressRoute";
    metadata = {
      name = "sabnzb";
      namespace = "default";
    };
    spec = {
      entryPoints = ["websecure"];
      tls = {};
      routes = [
        {
          match = "Host(`nzbs.home.khanage.net`)";
          kind = "Rule";
          services = [
            {
              name = "sabnzb";
              namespace = "default";
              port = 8080;
            }
          ];
        }
      ];
    };
  };
}
