{ config, lib, ... }:

let
  cfg = config.myHomeModules.cliPrograms.starship;
in
{
  options.myHomeModules.cliPrograms.starship = {
    enable = lib.mkEnableOption "Starship shell prompt customization";

    lightweightDirectories = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ config.home.homeDirectory ];
      description = ''
        Exact logical directories where Zsh uses a lightweight Starship profile
        instead of project detection. Descendants keep the normal prompt.
        Use absolute paths without trailing slashes (except /). An empty list
        disables this behaviour. Matching uses PWD without filesystem access.
      '';
    };

    lightweightFormat = lib.mkOption {
      type = lib.types.str;
      default = "$directory$git_branch$git_status$nix_shell$character";
      description = ''
        Starship format for lightweightDirectories. Avoid modules that scan
        directory contents for project detection. This does not protect prompts
        whose current directory itself is on an unresponsive filesystem.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.starship = {
      enable = true;
      settings = {
        add_newline = false;
        profiles.apex-lightweight = cfg.lightweightFormat;
        aws.disabled = true;
        gcloud.disabled = true;
        line_break.disabled = true;
        nix_shell = {
          disabled = false;
          format = "[$symbol$state]($style) ";
          symbol = "❄️ ";
          heuristic = false;
        };
      };
    };

    # Run after Home Manager's Starship initialization. Keep its generated
    # prompt arguments and hooks, including status, duration and vi-mode support.
    programs.zsh.initContent = lib.mkIf
      (config.programs.starship.enableZshIntegration && cfg.lightweightDirectories != [])
      (lib.mkOrder 1500 ''
        if [[ $TERM != dumb ]]; then
          typeset -g _apex_starship_full_prompt=$PROMPT
          typeset -g _apex_starship_full_rprompt=$RPROMPT

          _apex_starship_select_prompt() {
            local previous_status=$?
            local directory
            for directory in ${lib.escapeShellArgs cfg.lightweightDirectories}; do
              if [[ $PWD == "$directory" ]]; then
                PROMPT=''${_apex_starship_full_prompt/ prompt / prompt --profile apex-lightweight }
                # A custom right prompt can also contain project detectors.
                RPROMPT=
                return $previous_status
              fi
            done
            PROMPT=$_apex_starship_full_prompt
            RPROMPT=$_apex_starship_full_rprompt
            return $previous_status
          }

          autoload -Uz add-zsh-hook
          add-zsh-hook precmd _apex_starship_select_prompt
        fi
      '');
  };
}
