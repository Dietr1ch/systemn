{ pkgs, ... }:

{
  environment = {
    # Packages in sync with ~/Projects/nixland/programming/databases.nix
    systemPackages = with pkgs; [
      # Prolog
      swi-prolog-gui

      # SQL
      sqls
      sqruff
      pgsql-tools
      # BROKEN: prqlc
      sql-formatter

      # Postgres
      pgmodeler
      postgres-language-server

      # DuckDB
      duckdb
    ]; # ..environment.systemPackages
  }; # ..environment
}
