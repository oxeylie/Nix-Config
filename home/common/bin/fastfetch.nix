{ ... }:
let
  module-name = "fastfetch";
  module-class = "homeManager";
in
{
  flake.modules.${module-class}.${module-name} =
    { lib, config, ... }:
    let
      inherit (lib) mkOption types;
      cfg = config.hm.fastfetch;
    in
    {
      key = "${module-class}-${module-name}";

      options.hm.fastfetch = {
        logo = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "File for fastfetch logo";
        };
        os-string = mkOption {
          type = types.str;
          default = "OS";
          description = "Configure the displayed OS name";
        };
      };

      config = {
        programs.fastfetch = {
          enable = true;
          settings = {
            logo = {
              source = if cfg.logo != null then cfg.logo else "";
              color = {
                "1" = # "38;5;153"
                  "red";
                "2" = # "38;5;217"
                  "cyan";
                "3" = # "38;5;255"
                  "yellow";
                "4" = # "38;5;153"
                  "green";
                "5" = # "38;5;217"
                  "blue";
                "6" = # "38;5;255"
                  "magenta";
                "7" = # "38;5;28";
                  "white";
                "8" = # "38;5;160"
                  "light_black";
              };
              padding.top = 4;
            };
            display = {
              disableLinewrap = true;
              color = {
                separator = "light_black";
              };
              separator = " │ ";
              constants = [
                ">───────────<Ø>─────────────────────────────────────────────<"
                ">───────────<Ø>───┤Base System├─────────────────────────────<"
                ">───────────<Ø>───┤Environnement├───────────────────────────<"
                ">───────────<Ø>───┤Networking├──────────────────────────────<"
                ">───────────<Ø>───┤Hardware├────────────────────────────────<"
                ">───────────<%>─<"
              ];
            };
            modules = [
              {
                type = "title";
                key = "   HostName ";
                keyColor = "yellow";
                outputColor = "cyan";
                color = {
                  user = "38;5;147";
                  at = "white";
                  host = "38;5;205";
                };
              }
              {
                type = "custom";
                format = "{$6}";
                outputColor = "separator";
              }
              {
                type = "os";
                key = "   ${cfg.os-string}";
                keyColor = "magenta";
                format = "{?pretty-name}{pretty-name}{?}{/pretty-name}{name}{/} {codename}  {#2}[v{version}] [{arch}]";
              }
              {
                type = "custom";
                format = "{$2}";
                outputColor = "separator";
              }
              {
                type = "kernel";
                key = "   Kernel   ";
                format = "{sysname}  {#2}[v{release}]";
                keyColor = "red";
              }
              {
                type = "bootmgr";
                key = "   Boot Man.";
                format = "{name} {#2}{#3}({firmware-path})";
                keyColor = "red";
              }
              {
                type = "custom";
                format = "{$3}";
                outputColor = "separator";
              }
              {
                type = "datetime";
                keyColor = "green";
                key = "   Datetime ";
                format = "{year}-{month-pretty}-{day-in-month} {hour-pretty}={minute-pretty}={second-pretty}  {#2}[{weekday}] [W{week}] [UTC{offset-from-utc}]";
              }
              {
                type = "uptime";
                key = "   Uptime   ";
                keyColor = "green";
              }
              {
                type = "shell";
                key = "   Shell    ";
                format = "{process-name} {#2}[v{version}] [pid {pid}]";
                keyColor = "green";
              }
              {
                type = "terminal";
                key = "   Terminal ";
                format = "{pretty-name} {#2}[v{version}]";
                keyColor = "green";
              }
              {
                type = "terminaltheme";
                key = "   Theme    ";
                keyColor = "green";
              }
              {
                type = "terminalfont";
                key = "   Font     ";
                keyColor = "green";
              }
              {
                type = "packages";
                key = "   Packages ";
                keyColor = "green";
              }
              {
                type = "custom";
                format = "{$4}";
                outputColor = "separator";
              }
              {
                type = "wifi";
                key = "   WIFI     ";
                keyColor = "blue";
              }
              {
                type = "localip";
                key = "   Local IP ";
                keyColor = "blue";
              }
              {
                type = "custom";
                format = "{$5}";
                outputColor = "separator";
              }
              {
                type = "host";
                key = "   Model    ";
                keyColor = "cyan";
              }
              {
                type = "display";
                key = "   Display  ";
                keyColor = "cyan";
              }
              {
                type = "cpu";
                key = "   CPU      ";
                showPeCoreCount = true;
                format = "{name}  {#2}[C={core-types}] [{freq-max}]";
                keyColor = "cyan";
              }
              {
                type = "gpu";
                key = "   GPU      ";
                driverSpecific = true;
                format = "{name}  {#2}[C={core-count}]{?frequency} [{frequency}]{?} [{type}]";
                keyColor = "cyan";
              }
              {
                type = "memory";
                key = "   RAM      ";
                keyColor = "cyan";
              }
              {
                type = "swap";
                key = "   SWAP     ";
                keyColor = "cyan";
              }
              {
                type = "disk";
                key = "   Disk     ";
                format = "{#3}({mountpoint}){#0} {size-percentage} | {size-used}/{size-total} - {filesystem} {?is-readonly}{#2}[Read-only]{?}";
                keyColor = "cyan";
              }
              {
                type = "battery";
                key = "   Battery  ";
                keyColor = "cyan";
              }
              {
                type = "custom";
                format = "{$1}";
                outputColor = "separator";
              }
              "break"
              {
                type = "colors";
                paddingLeft = 15;
              }
            ];
          };
        };
      };
    };
}
