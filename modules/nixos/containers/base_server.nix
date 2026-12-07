{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.gameserver;
  # Define the type for the inner attribute set
  patchType = lib.types.attrsOf (lib.types.listOf lib.types.str);

  # Define the top-level option
  patchOption = lib.mkOption {
    type = lib.types.attrsOf patchType;
    default = {};
    description = ''
      A set of servers, where each server has `local` and `global` lists of offsets.
    '';
  };
in {
  ## OPTIONS
  options.gameserver = lib.mkOption {
    description = "Game Server declaration";
    type = lib.types.attrsOf (lib.types.submodule (
      {
        config,
        options,
        name,
        ...
      }: {
        options = {
          enable = lib.mkEnableOption "Enable Game Server";
          webapp.enable = lib.mkEnableOption "Enable Webapp";
          serverName = lib.mkOption {
            type = lib.types.str;
            default = name;
            description = "server name for container to display, use camelCase.";
          };
          gameTitle = lib.mkOption {
            type = lib.types.str;
            default = "GAME";
            description = "server game name to display. on webapp";
          };
          hostAddress = lib.mkOption {
            type = lib.types.str;
            default = "10.233.1.1";
            description = "Host ip address ";
          };
          serverAddress = lib.mkOption {
            type = lib.types.str;
            default = "10.233.1.2";
            description = "Game server(container) ip address";
          };
          numberOfChannels = lib.mkOption {
            type = lib.types.str;
            default = "2";
            description = "how many channels to make of WorldServer/ZoneServer from 1-8";
          };
          serverFiles = lib.mkOption {
            type = lib.types.str;
            default = "/home/servers/server";
            description = "Game server files location";
          };
          dbUserName = lib.mkOption {
            type = lib.types.str;
            default = "postgres";
            description = "database username to use";
          };
          dbEncoding = lib.mkOption {
            type = lib.types.str;
            default = "SQL_ASCII";
            description = "database encoding to use,ex: UTF8, SQL_ASCII";
          };
          patchInfo = patchOption;
          dbPassword = lib.mkOption {
            type = lib.types.str;
            default = "password";
            description = "database username's password to use";
          };
          dbMembersDBName = lib.mkOption {
            type = lib.types.str;
            default = "MembersDB";
            description = "Member database name to use";
          };
          dbAccountDBName = lib.mkOption {
            type = lib.types.str;
            default = "AccountDB";
            description = "Account database name to use";
          };
          dbGatewayDBName = lib.mkOption {
            type = lib.types.str;
            default = "GatewayDB";
            description = "Gateway database name to use";
          };
        };
      }
    ));
  };
  ## CONFIGURATIONS

  config = lib.mkIf (cfg != {}) {
    # config = lib.mkIf cfg.enable {
    containers =
      lib.mapAttrs (name: serverCfg: {
        timeoutStartSec = "5min";
        privateNetwork = true;
        hostAddress = serverCfg.hostAddress;
        localAddress = serverCfg.serverAddress;
        autoStart = false;
        hostBridge = null;
        bindMounts = {
          "/root/server/" = {
            hostPath = "${serverCfg.serverFiles}";
            isReadOnly = false;
          };
        };
        config = lib.mkMerge [
          {
            imports = [
              (import ./scripts
                {
                  inherit pkgs;
                  db_account = serverCfg.dbAccountDBName;
                  db_gateway = serverCfg.dbGatewayDBName;
                  db_members = serverCfg.dbMembersDBName;
                  db_password = serverCfg.dbPassword;
                  db_username = serverCfg.dbUserName;
                  db_encoding = serverCfg.dbEncoding;
                  server_address = serverCfg.serverAddress;
                  patch_info = serverCfg.patchInfo;
                  number_of_ch = serverCfg.numberOfChannels;
                })
              #FIXME: import to create setup.ini and config.ini files
              # (import ./files
              #   {
              #     inherit pkgs;
              #     db_account = serverCfg.dbAccountDBName;
              #     db_members = serverCfg.dbMembersDBName;
              #     db_password = serverCfg.dbPassword;
              #     server_address = serverCfg.serverAddress;
              #   })
            ];
            boot.isContainer = true;
            networking.hostName = lib.mkDefault name;
            networking.useDHCP = false;
            networking.firewall.allowedTCPPorts = let
              # Convert numberOfChannels to an integer
              numberOfChannels = lib.toInt serverCfg.numberOfChannels;

              # Function to generate dynamic ports
              generatePorts = i: [
                (20060 + i) # 2006$i
                (10000 + (i * 10)) # 100$i0
                (10320 + i) # 1032$i
                (5507 + (i * 10)) # 55$i7
                (5508 + (i * 10)) # 55$i8
              ];

              # Generate all ports for channels 1 to numberOfChannels
              dynamicPorts = lib.concatMap generatePorts (lib.range 1 numberOfChannels);

              # Static ports (unchanged)
              staticPorts = [
                80
                5432
                5560
                6543
                7654
                7777
                ####
                5597
                5598
                ####
                10329
                10090
                20069
              ];

              # Combine static and dynamic ports
              allPorts = staticPorts ++ dynamicPorts;
            in
              allPorts;
            services.postgresql = {
              enable = true;
              package = pkgs.postgresql; # postgresql_13 is EOL
              settings = {
                logging_collector = lib.mkForce "on";
                log_directory = lib.mkForce "pg_log";
                log_destination = lib.mkForce "csvlog";
                listen_addresses = lib.mkForce "*";
              };
              # set postgres user password
              initialScript = pkgs.writeText "init-sql-script" ''
                alter user postgres with password '${serverCfg.dbPassword}';
              '';

              authentication = lib.mkForce ''
                # Generated file; do not edit!
                # TYPE  DATABASE        USER            ADDRESS                 METHOD
                local   all             all                                     trust
                host    all             all             0.0.0.0/0               md5
                host    all             all               ::/0                  md5
                # Allow replication connections from localhost, by a user with the
                # replication privilege.
                local   replication     all                                     trust
                host    replication     all             0.0.0.0/0               md5
                host    replication     all             ::0/0                   md5
              '';
            };

            environment.shellAliases = {
              server-watch = "watch 'ps aux | grep Server'";
              server-ports = "watch 'ss -ltu4n'";
            };

            environment.systemPackages = with pkgs; [
              jq
              killall
              perl
            ];
            system.stateVersion = "24.11";
          }

          (lib.mkIf serverCfg.webapp.enable {
            services.httpd = let
              source-code = pkgs.stdenv.mkDerivation {
                name = "webapp-php";

                src = ./webapp;

                config_file =
                  pkgs.writeText "config.php"
                  /*
                  php
                  */
                  ''
                    <?php
                        $server_host = '${serverCfg.serverAddress}';
                        $db_user = '${serverCfg.dbUserName}';
                        $db_password = '${serverCfg.dbPassword}';
                        $game_name = '${serverCfg.gameTitle}';

                        $db_members = '${serverCfg.dbMembersDBName}';
                        $db_account = '${serverCfg.dbAccountDBName}';
                        $db_gateway = '${serverCfg.dbGatewayDBName}';

                        $login_port = 6543;

                        $db_gs = pg_connect("host=$server_host dbname=$db_members user=$db_user password=$db_password");
                        $db_ls = pg_connect("host=$server_host dbname=$db_account user=$db_user password=$db_password");
                        $db_ms = pg_connect("host=$server_host dbname=$db_gateway user=$db_user password=$db_password");
                    ?>
                  '';

                phases = ["installPhase"];
                installPhase = ''
                  mkdir $out
                  cp $config_file $out/config.php
                  cp -r $src/* $out
                '';
              };
            in {
              enable = true;
              enablePHP = true;
              phpPackage = pkgs.php; # php82 end of life; pkgs.php tracks the supported release (8.5)
              virtualHosts.localhost = {
                documentRoot = source-code;
              };
            };
          })
        ];
      })
      cfg;
  };
}
