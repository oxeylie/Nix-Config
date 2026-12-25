{ self, ... }: {
  flake.modules.homeManager.zsh =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      inherit (lib)
        mkAfter
        mkMerge
        mkBefore
        concatStrings
        ;
      colors = {
        black = "0";
        red = "1";
        green = "2";
        yellow = "3";
        blue = "4";
        purple = "5";
        cyan = "6";
        white = "7";
        black_ = "8";
        red_ = "9";
        green_ = "10";
        yellow_ = "11";
        blue_ = "12";
        purple_ = "13";
        cyan_ = "14";
        white_ = "15";
      };
    in
    {
      imports = [ self.modules.homeManager.shell-env ];

      programs.zsh = {
        enable = true;
        initContent = mkMerge [
          (mkBefore ''
            autoload -U colors && colors

            toggle-prompt() {
              if ! [[ -v _prev_prompt ]]; then
                _prev_prompt=$PROMPT
                _prev_rprompt=$RPROMPT
                fg[gray]=$'\e[38;5;8m'
                PROMPT="%{$fg[red]%}[%{$fg[yellow]%}%n%{$fg[blue]%}@%{$fg[green]%}%m%{$fg[magenta]%}:%{$fg[cyan]%}%~%{$fg[red]%}]%{$fg[gray]%}$%{$reset_color%} "
                unset RPROMPT
              else
                PROMPT=$_prev_prompt
                RPROMPT=$_prev_rprompt
                unset _prev_prompt _prev_rprompt
              fi
            }

            autoload -Uz add-zsh-hook
            _blank_line() {
              if [[ -n $_not_first_line ]]; then
                echo
              fi
              _not_first_line=1
            }
            add-zsh-hook precmd _blank_line

            _check_clear() {
              if [[ $1 == "clear" ]]; then
                unset _not_first_line
              fi
            }
            add-zsh-hook preexec _check_clear
          '')
          (mkAfter ''
            PROMPT=$'%{\e[?7l%}'$PROMPT$'%{\e[?7h%}'
            ZLE_RPROMPT_INDENT=0

            setopt nointeractivecomments
          '')
          (mkAfter config.hm.shell.extraInitContent)
        ];

        history = {
          size = 50000;
          ignoreDups = true;
          share = true;
          extended = true;
        };

        enableCompletion = true;
        autosuggestion.enable = true;
        syntaxHighlighting = {
          enable = true;

          highlighters = [
            "brackets"
            "pattern"
            "main"
          ];

          patterns = {
            #"rm -rf *" = "fg=1,bold,bg=8";
          };

          styles = {
            comment = "fg=${colors.black_}";
            unknown-token = "fg=${colors.red},underline,bold";
            reserved-word = "fg=${colors.purple},bold";
            builtin = "fg=${colors.blue_},bold";
            command = "fg=${colors.blue}";
            alias = "fg=${colors.blue_},underline";
            function = "fg=${colors.cyan}";
            commandseparator = "fg=${colors.black_},bold";
            path = "fg=${colors.white},underline";
            path_pathseparator = "fg=${colors.cyan},underline";
            globbing = "fg=${colors.purple},bold";
            command-substitution-delimiter-quoted = "fg=${colors.purple}";
            command-substitution-delimiter-unquoted = "fg=${colors.cyan}";
            single-hyphen-option = "fg=${colors.green_}";
            double-hyphen-option = "fg=${colors.green},bold";
            single-quoted-argument = "fg=${colors.yellow},bold";
            boudle-quoted-argument = "fg=${colors.yellow}";
            dollar-double-quoted-argument = "fg=${colors.purple}";
            dollar-argument = "fg=${colors.purple}";
            redirection = "fg=${colors.cyan},bold,underline";
            arithmetic-expansion = "fg=${colors.cyan}";
            assign = "fg=${colors.white},underline";
            bracket-level-1 = "fg=${colors.cyan_}";
            bracket-level-2 = "fg=${colors.blue_}";
            bracket-level-3 = "fg=${colors.purple_}";
            bracket-level-4 = "fg=${colors.yellow_}";
          };
        };

        oh-my-zsh = {
          enable = true;
          plugins = [
            "git"
            "sudo"
            "systemd"
          ];
        };

        plugins = [
          {
            name = "zsh-nix-shell";
            file = "nix-shell.plugin.zsh";
            src = pkgs.fetchFromGitHub {
              owner = "chisui";
              repo = "zsh-nix-shell";
              rev = "v0.8.0";
              sha256 = "1lzrn0n4fxfcgg65v0qhnj7wnybybqzs4adz7xsrkgmcsr0ii8b7";
            };
          }
        ];

      };

      programs.starship = {
        enable = true;
        enableZshIntegration = true;
        settings =
          let
            background = colors.black;
            subtle = colors.black_;

            elems = [
              rec {
                primary-color = colors.purple;
                l-fmt = [
                  "[](fg:${background})"
                  "$os"
                  "[](fg:${primary-color} bg:${background})"
                ];
                r-fmt = [ ];
                config = {
                  os = {
                    style = "fg:${primary-color} bold bg:${background}";
                    format = "[ $symbol]($style)";
                    symbols.NixOS = " ";
                    symbols.Macos = " ";
                    disabled = false;
                  };
                };
              }
              rec {
                primary-color = colors.red;
                l-fmt = [
                  "$directory"
                  "[](fg:${primary-color} bg:${background})"
                ];
                r-fmt = [ ];
                config = {
                  directory = {
                    style = "fg:${primary-color} bg:${background}";
                    format = "[ $path ]($style)";
                    truncation_length = 3;
                    truncation_symbol = "…/";
                    substitutions = {
                      "Documents" = "󰈙 ";
                      "Downloads" = " ";
                      "Music" = " ";
                      "Pictures" = " ";
                    };
                  };
                };
              }
              rec {
                primary-color = colors.cyan;
                l-fmt = [
                  "$git_branch"
                  "$git_status"
                  "[](fg:${primary-color} bg:${background})"
                ];
                r-fmt = [ ];
                config = {
                  git_branch = {
                    symbol = "";
                    style = "fg:${primary-color} bg:${background}";
                    format = "[ $symbol $branch ]($style)";
                  };
                  git_status = {
                    ahead = "[⇡\${count}](fg:4 bg:${background})";
                    diverged = "[⇕⇡\${ahead_count}⇣\${behind_count}](fg:3 bg:${background})";
                    behind = "[⇣\${count}](fg:1 bg:${background})";
                    style = "fg:${primary-color} bg:${background}";
                    format = "[$all_status$ahead_behind ]($style)";
                  };
                };
              }
              rec {
                primary-color = colors.yellow;
                l-fmt = [
                  "$c"
                  "$cpp"
                  "$python"
                  "[](fg:${primary-color} bg:${background})"
                ];
                r-fmt = [ ];
                config = {
                  c = {
                    symbol = " ";
                    style = "fg:${primary-color} bg:${background}";
                    format = "[ $symbol($version(-$name)) ]($style)";
                  };
                  cpp = {
                    symbol = " ";
                    style = "fg:${primary-color} bg:${background}";
                    format = "[$symbol($version(-$name) )]($style)";
                  };
                  python = {
                    symbol = " ";
                    style = "fg:${primary-color} bg:${background}";
                    format = "[ \${symbol}\${pyenv_prefix}(\${version} )(\\($virtualenv\\) )]($style)";
                  };
                };
              }
              rec {
                primary-color = colors.green;
                l-fmt = [
                  "$nix_shell"
                  "[](fg:${primary-color} bg:${background})"
                ];
                r-fmt = [ ];
                config = {
                  nix_shell = {
                    disabled = false;
                    format = "[ $symbol $state( \\($name\\)) ]($style)";
                    symbol = " ";
                    style = "fg:${primary-color} bold bg:${background}";
                    impure_msg = "[impure](fg:6 bg:${background})";
                    pure_msg = "[pure](fg:2 bg:${background})";
                    unknown_msg = "[unknown](fg:3 bg:${background})";
                  };
                };
              }
              rec {
                primary-color = colors.blue;
                l-fmt = [
                  "$cmd_duration"
                  "[](fg:${primary-color} bg:${background})"
                ];
                r-fmt = [ ];
                config = {
                  cmd_duration = {
                    show_notifications = false;
                    show_milliseconds = true;
                    style = "fg:${primary-color} bg:${background}";
                    format = "[  $duration ]($style)";
                  };
                };
              }
              rec {
                primary-color = subtle;
                l-fmt = [
                  "$status"
                  "[](fg:${background})"
                  "$fill"
                  "[](fg:${background})"
                ];
                r-fmt = [ ];
                config = {
                  status = {
                    disabled = false;
                    symbol = "✘";
                    format = "[ $symbol $status ]($style)";
                    style = "fg:1 bold bg:${background}";
                  };
                  fill = {
                    symbol = "─";
                    style = "fg:${primary-color}";
                  };
                };
              }
              rec {
                primary-color = colors.green;
                l-fmt = [
                  "$username"
                ];
                r-fmt = [ ];
                config = {
                  username = {
                    show_always = true;
                    style_user = "fg:${primary-color} bg:${background}";
                    style_root = "fg:1 bg:${background}";
                    format = "[ $user ]($style)";
                    disabled = false;
                  };
                };
              }
              rec {
                primary-color = colors.blue;
                l-fmt = [
                  "[](fg:${primary-color} bg:${background})"
                  "$hostname"
                ];
                r-fmt = [ ];
                config = {
                  hostname = {
                    disabled = false;
                    ssh_only = false;
                    ssh_symbol = " ";
                    format = "[ $hostname ]($style)";
                    style = "fg:${primary-color} bg:${background}";
                  };
                };
              }
              rec {
                primary-color = colors.purple;
                l-fmt = [
                  "[](fg:${primary-color} bg:${background})"
                  "$localip"
                ];
                r-fmt = [ ];
                config = {
                  localip = {
                    disabled = false;
                    ssh_only = false;
                    format = "[ $localipv4  ]($style)";
                    style = "fg:${primary-color} bg:${background}";
                  };
                };
              }
              rec {
                primary-color = colors.white;
                l-fmt = [ ];
                r-fmt = [
                  "[](fg:${background})" # "[](fg:2)"
                  "$time"
                ];
                config = {
                  time = {
                    disabled = false;
                    time_format = "%T"; # Hour:Minute Format
                    style = "fg:${primary-color} italic bg:${background}";
                    format = "[ $time  ]($style)";
                  };
                };
              }
              rec {
                primary-color = subtle;
                l-fmt = [
                  "[](fg:${background})"
                  "[─╮](fg:${primary-color})"
                  "$line_break"
                  "$character"
                ];
                r-fmt = [
                  "[](fg:${background})" # "[](fg:2)"
                  "[─╯](fg:${primary-color})"
                ];
                config = {
                  continuation_prompt = "[› ](fg:${subtle})";
                  character = {
                    success_symbol = "[❯](fg:4)";
                    error_symbol = "[❯](fg:1)";
                  };
                };
              }
            ];

            base-settings = {
              add_newline = false;
              scan_timeout = 10;
              format = concatStrings (builtins.concatLists (map (v: v.l-fmt) elems));
              right_format = concatStrings (builtins.concatLists (map (v: v.r-fmt) elems));
            };
          in
          builtins.foldl' (acc: v: acc // v) base-settings (map (v: v.config) elems);
      };
    };
}
