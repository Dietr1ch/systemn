{ config, ... }:

{
  mkList =
    name: ls:
    let
      _isSingleton = builtins.length ls == 1;

      operator =
        if _isSingleton then
          (builtins.head ls)
        else
          {
            operand = "list";

            type = "list";
            list = ls;
          };
    in
    if ls == [ ] then
      throw "mkList: '${name}' received an rule list"
    else
      {
        created = "2026-12-06T22:00:00-03:00";
        updated = "2026-12-06T22:00:00-03:00";

        name = name;
        enabled = true;
        precedence = true;
        action = "allow";
        duration = "always";

        operator = operator;
      };

  known = {
    # Users by UID
    user = {
      root = config.users.users.root.uid;
      resolved = config.users.users.systemd-resolve.uid;
      timesync = config.users.users.systemd-timesync.uid;
      adguardhome = config.users.users.systemd-resolve.uid;
      fwupd_refresh = config.users.users.fwupd-refresh.uid;
      avahi = config.users.users.avahi.uid;
    };
    bin = { };

    net = {
      # https://en.wikipedia.org/wiki/List_of_reserved_IP_addresses
      # https://github.com/evilsocket/opensnitch/tree/master/ui/opensnitch/dialogs/ruleseditor/constants.py#L7
      lan = "LAN";
      multicast = "MULTICAST";
      v4 = {
        this = "0.0.0.0/8";
        localhost = "127.0.0.0/8";
        private_10 = "10.0.0.0/8"; # Private network
        private_100 = "100.64.0.0/10"; # Shared address space (Used by CGNAT)
        private_172 = "172.16.0.0/12"; # Private network
        private_192_0 = "192.0.0.0/24"; # IETF Protocol Assignments
        private_192_168 = "192.168.0.0/16"; # Private network
        link_local = "169.254.0.0/16";
      };
      v6 = {
        localhost = "::1/128";
        link_local = "fe80::/64";
        private_internet = "fc00::/7";
        global_internet = "ff00::/8";
      };
    };
    host = { };
    ip = {
      v4 = {
        localhost = "127.0.0.1";
        broadcast = "255.255.255.255";
      };
      v6 = {
        localhost = "::1";
      };
    };
    port = {
      ssh = 22;
      dns = 53;
      http = 80;
      time = 123;
      https = 443;
    };

    protocol = {
      udp = "udp";
      tcp = "tcp";
    };
  };

  match = {
    user = user_id: {
      operand = "user.id";
      type = "simple";
      data = toString user_id;
    };
    bin = path: {
      operand = "process.path";
      type = "simple";
      data = path;
    };

    # From net/host/ip/port
    from_net = net_str: {
      operand = "src.network";
      type = "network";
      data = net_str;
    };
    from_host = host_str: {
      operand = "src.host";
      type = "simple";
      data = host_str;
    };
    from_host_regex = regex_str: {
      operand = "src.host";
      type = "regexp";
      data = regex_str;
    };
    from_ip = ip_str: {
      operand = "src.ip";
      type = "simple";
      data = ip_str;
    };
    from_port = port_str: {
      operand = "src.port";
      type = "simple";
      data = toString port_str;
    };

    # To net/host/ip/port
    net = net_str: {
      operand = "dest.network";
      type = "network";
      data = net_str;
    };
    host = host_str: {
      operand = "dest.host";
      type = "simple";
      data = host_str;
    };
    host_regex = regex_str: {
      operand = "dest.host";
      type = "regexp";
      data = regex_str;
    };
    ip = ip_str: {
      operand = "dest.ip";
      type = "simple";
      data = ip_str;
    };
    port = port_str: {
      operand = "dest.port";
      type = "simple";
      data = toString port_str;
    };

    protocol = protocol_name: {
      operand = "protocol";
      type = "simple";
      data = protocol_name;
    };
  };
}
