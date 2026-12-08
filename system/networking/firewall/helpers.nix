{ config, ... }:

{
  mkList = name: ls: {
    created = "2026-12-06T22:00:00-03:00";
    updated = "2026-12-06T22:00:00-03:00";

    name = name;
    enabled = true;
    precedence = true;
    action = "allow";
    duration = "always";
    operator = {
      operand = "list";

      list = ls;
      type = "list";
    };
  };

  match = rec {
    user = user_id: {
      operand = "user.id";
      type = "network";
      data = toString user_id;
    };
    user_ = {
      root = (user config.users.users.root.uid);
      resolved = (user config.users.users.systemd-resolve.uid);
      timesync = (user config.users.users.systemd-timesync.uid);
      adguardhome = (user config.users.users.systemd-resolve.uid);
      fwupd_refresh = (user config.users.users.fwupd-refresh.uid);
    };
    bin = path: {
      operand = "process.path";
      type = "simple";
      data = path;
    };

    net = net_str: {
      operand = "dest.network";
      type = "network";
      data = net_str;
    };
    net_ = {
      # https://en.wikipedia.org/wiki/List_of_reserved_IP_addresses
      # https://github.com/evilsocket/opensnitch/tree/master/ui/opensnitch/dialogs/ruleseditor/constants.py#L7
      lan = (net "LAN");
      multicast = (net "MULTICAST");
      v4 = {
        this = (net "0.0.0.0/8");
        localhost = (net "127.0.0.0/8");
        private_10 = (net "10.0.0.0/8");
        private_100 = (net "100.64.0.0/10");
        private_172 = (net "172.16.0.0/12");
        private_192_0 = (net "192.0.0.0/24");
        private_192_168 = (net "192.168.0.0/16");
        link_local = (net "169.254.0.0/16");
      };
      v6 = {
        localhost = (net "::1/128");
        link_local = (net "fe80::/64");
        private_internet = (net "fc00::/7");
        global_internet = (net "ff00::/8");
      };
    };
    host = host_str: {
      operand = "dest.host";
      type = "network";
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
    ip_ = {
      v4 = {
        localhost = (ip "127.0.0.1");
      };
      v6 = {
        localhost = (ip "::1");
      };
    };
    port = port_str: {
      operand = "dest.port";
      type = "simple";
      data = port_str;
    };
    port_ = {
      ssh = (port "22");
      dns = (port "53");
      http = (port "80");
      time = (port "123");
      https = (port "443");
    };

    protocol = protocol_name: {
      operand = "protocol";
      type = "simple";
      data = protocol_name;
    };
    protocol_ = {
      udp = (protocol "udp");
      tcp = (protocol "tcp");
    };
  };
}
