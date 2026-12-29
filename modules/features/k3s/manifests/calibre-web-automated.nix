_: {
  "0-calibre-web-automated-config-pvc".content = {
    apiVersion = "v1";
    kind = "PersistentVolumeClaim";
    metadata = {
      name = "calibre-web-automated-config";
      namespace = "default";
    };
    spec = {
      accessModes = ["ReadWriteOnce"];
      storageClassName = "longhorn-fast";
      resources.requests.storage = "5Gi";
    };
  };

  "1-calibre-web-automated-deployment".content = {
    apiVersion = "apps/v1";
    kind = "Deployment";
    metadata = {
      name = "calibre-web-automated";
      namespace = "default";
    };
    spec = {
      replicas = 1;
      selector.matchLabels.app = "calibre-web-automated";
      template = {
        metadata.labels.app = "calibre-web-automated";
        spec = {
          volumes = [
            {
              name = "config";
              persistentVolumeClaim.claimName = "calibre-web-automated-config";
            }
            {
              name = "ebooks";
              nfs = {
                server = "192.168.1.171";
                path = "/volume1/docker/ebooks";
              };
            }
            {
              name = "ingest";
              nfs = {
                server = "192.168.1.171";
                path = "/volume1/docker/downloads/books";
              };
            }
          ];
          containers = [
            {
              name = "calibre-web-automated";
              image = "crocodilestick/calibre-web-automated:latest";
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
                  name = "NETWORK_SHARE_MODE";
                  value = "true";
                }
              ];
              ports = [{containerPort = 8083;}];
              volumeMounts = [
                {
                  name = "config";
                  mountPath = "/config";
                }
                {
                  name = "ebooks";
                  mountPath = "/calibre-library";
                }
                {
                  name = "ingest";
                  mountPath = "/cwa-book-ingest";
                }
              ];
              startupProbe = {
                httpGet = {
                  path = "/";
                  port = 8083;
                };
                periodSeconds = 10;
                failureThreshold = 30;
              };
              readinessProbe = {
                httpGet = {
                  path = "/";
                  port = 8083;
                };
                periodSeconds = 10;
                timeoutSeconds = 5;
              };
              livenessProbe = {
                httpGet = {
                  path = "/";
                  port = 8083;
                };
                periodSeconds = 30;
                timeoutSeconds = 5;
              };
            }
          ];
        };
      };
    };
  };

  "2-calibre-web-automated-service".content = {
    apiVersion = "v1";
    kind = "Service";
    metadata = {
      name = "calibre-web-automated";
      namespace = "default";
    };
    spec = {
      selector.app = "calibre-web-automated";
      ports = [
        {
          protocol = "TCP";
          port = 8083;
          targetPort = 8083;
        }
      ];
      type = "ClusterIP";
    };
  };

  "3-calibre-web-automated-ingress".content = {
    apiVersion = "traefik.io/v1alpha1";
    kind = "IngressRoute";
    metadata = {
      name = "calibre-web-automated";
      namespace = "default";
    };
    spec = {
      entryPoints = ["websecure"];
      tls = {};
      routes = [
        {
          match = "Host(`ebooks.home.khanage.net`)";
          kind = "Rule";
          services = [
            {
              name = "calibre-web-automated";
              namespace = "default";
              port = 8083;
            }
          ];
        }
      ];
    };
  };
}
