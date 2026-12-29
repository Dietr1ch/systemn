{
  config,
  lib,
  pkgs,
  ...
}:

# https://nixos.wiki/wiki/PostgreSQL
{
  services = {

    # https://search.nixos.org/options?channel=unstable&query=services.postgresql
    postgresql = {
      enable = true;
      package = pkgs.postgresql_18;

      enableJIT = true;

      ensureDatabases = [ "scratch" ];

      authentication = lib.mkOverride 10 ''
        #type database dbUser authMethod
        local all      all    peer map=superuser_map
      '';
      identMap = ''
        # ArbitraryMapName systemUser dbUser
        superuser_map      root       postgres
        superuser_map      postgres   postgres
        # Prometheus postgres exporter connects locally as the postgres role.
        superuser_map      postgres-exporter postgres

        # Let other names login as themselves
        superuser_map      /^(.*)$    \1
      '';

      # https://search.nixos.org/packages?channel=unstable&query=postgresql17Packages
      #
      # Extensions here become available to Databases, but must be enabled
      # per-database.
      #
      # Listing available extensions,
      #   psql $DATABASE --command 'select * from pg_available_extensions'
      # Listing enabled extensions,
      #   psql $DATABASE --command 'select * from pg_extension'
      # Adding extensions to DB,
      #   sudo --user postgres psql $DATABASE --command 'create extension $EXTENSION'
      extensions = with pkgs.postgresqlPackages; [
        h3-pg # H3 hexagonal geospatial grid
        ip4r
        pg-semver
        pg_cron
        pg_graphql
        pg_hll # Hyper-log-log
        pg_uuidv7
        pgsodium # libsodium crypto
        pgtap # Unit testing
        postgis
        vectorchord # Vector search. https://github.com/tensorchord/VectorChord/
      ];
    };

    prometheus = {
      exporters = {
        # https://search.nixos.org/options?channel=unstable&query=services.prometheus.exporters.postgres
        postgres = {
          enable = true;

          port = 9101;
          telemetryPath = "/metrics";
        };
      };
      scrapeConfigs = [
        {
          job_name = "self-postgres";
          static_configs = [
            { targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.postgres.port}" ]; }
          ];
        }
      ];
    };

  }; # ..services

  environment = {
    systemPackages = with pkgs; [
      # NOTE: More tools in ../../desktop/programming/databases.nix
      pgsql-tools
    ]; # ..environment.systemPackages
  }; # ..environment
}
