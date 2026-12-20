{ lib, ... }:

{
  programs.fish = {
    enable = true;

    generateCompletions = false;

    interactiveShellInit = ''
      set -g fish_greeting
      set -g fish_transient_prompt 1
      fish_config theme choose hex_steel_custom
    '';

    functions = {
      __prompt_git = ''
        set -l ref (command git rev-parse --abbrev-ref HEAD 2>/dev/null)
        or return
        test "$ref" = HEAD
        and set ref (command git rev-parse --short HEAD 2>/dev/null)
        echo -n -s (set_color $fish_color_prompt_git) \ue0a0' ' $ref
      '';

      fish_prompt = ''
        set -g __prompt_pipestatus $pipestatus
        set -l last_status $status

        set -l char_color $fish_color_prompt_ok
        test $last_status -ne 0
        and set char_color $fish_color_status
        set -l char '❯'
        fish_is_root_user
        and set char '#'

        echo
        if not contains -- --final-rendering $argv
            set -l parts
            set -q SSH_TTY
            and set -a parts (set_color $fish_color_user)$USER(set_color --reset)@(set_color $fish_color_host_remote)(prompt_hostname)

            set -l cwd_color $fish_color_cwd
            fish_is_root_user
            and set cwd_color $fish_color_cwd_root
            set -a parts (set_color $cwd_color)(prompt_pwd --dir-length 0)

            set -l git (__prompt_git)
            test -n "$git"
            and set -a parts $git

            set -q IN_NIX_SHELL
            and set -a parts (set_color $fish_color_prompt_nix)\uf313' nix'

            echo -s (string join (set_color --reset)' ' $parts) (set_color --reset)
        end
        echo -n -s (set_color $char_color) $char ' ' (set_color --reset)
      '';

      fish_right_prompt = ''
        contains -- --final-rendering $argv
        and return

        set -l parts
        set -l failed (__fish_print_pipestatus "" "" "|" (set_color $fish_color_prompt_separator) (set_color $fish_color_status) $__prompt_pipestatus)
        test -n "$failed"
        and set -a parts (set_color $fish_color_status)'✘ '$failed

        if set -q CMD_DURATION; and test $CMD_DURATION -ge 3000
            set -l s (math "floor($CMD_DURATION / 1000)")
            set -l t (math -s1 "$CMD_DURATION / 1000")s
            test $s -ge 60
            and set t (math "floor($s / 60)")m(math "$s % 60")s
            set -a parts (set_color $fish_color_prompt_duration)$t
        end

        echo -n -s (string join (set_color $fish_color_prompt_separator)' · ' $parts) (set_color --reset)
      '';
    };

    shellAbbrs = {
      h = "cd ~";
      a = "cd ~/Arabic && y";

      d = "cd ~/Downloads";
      dd = "cd ~/Documents && y";
      nn = "cd ~/.config/home-manager && y";
      n = "cd ~/.config/home-manager";

      "..." = "cd ../..";
      "...." = "cd ../../..";

      homeup = "home-manager switch";
      sysup = "sudo nixos-rebuild switch --flake /etc/nixos#msi";
      lg = "git log --graph --abbrev-commit --decorate --format=format:'%C(bold #71a0d6)%h%C(reset) - %C(#b0bd9f)(%ar)%C(reset) %C(#c3c3bd)%s%C(reset) %C(#5b5555)- %an%C(reset)%C(bold #eeac90)%d%C(reset)' --all";

      G = {
        position = "anywhere";
        expansion = "| grep -i";
      };
      E = {
        position = "anywhere";
        expansion = "| less -R";
      };
      J = {
        position = "anywhere";
        expansion = "| jq";
      };
      NE = {
        position = "anywhere";
        expansion = "2>/dev/null";
      };
    };
  };

  # ayni token'a ne atiyorsa odur; cakisanlar hex_toxic/lavender havuzundan.
  xdg.configFile."fish/themes/hex_steel_custom.theme".text = lib.concatLines (
    lib.mapAttrsToList (name: value: "${name} ${value}") {
      fish_color_normal = "76797a"; # ui.text
      fish_color_command = "c3c3bd"; # function
      fish_color_keyword = "9bc1bb"; # keyword.control (if, for, while, end)
      fish_color_param = "76797a"; # yakalanmayan argumanlar -> ui.text
      fish_color_option = "6e8789"; # variable.parameter (-x, --flag)
      fish_color_quote = "b0bd9f --italics"; # string (toxic t8)
      fish_color_redirection = "8e80de"; # operator (lavender t7)
      fish_color_operator = "f78c5e"; # constant (fish bu rolu $degisken icin de kullanir)
      fish_color_end = "8e80de"; # operator (| &)
      fish_color_escape = "f78c5e"; # constant.character.escape
      fish_color_comment = "396884"; # comment
      fish_color_autosuggestion = "4b5968"; # toxic t3
      fish_color_error = "ff4000 --bold"; # error
      fish_color_valid_path = "--underline"; # renk param'dan gelir
      fish_color_cancel = "-r"; # helix karsiligi yok, fish varsayilani
      fish_color_selection = "080a0b --background=4a9aa6"; # ui.selection
      fish_color_search_match = "f23672 --background=0e0e0d --bold"; # ui.cursor.match
      fish_color_history_current = "d4d987 --bold"; # ui.text.focus
      fish_color_cwd = "71a0d6"; # yazi dizin rengi
      fish_color_cwd_root = "ff4000 --bold"; # error
      fish_color_user = "76797a"; # ui.statusline
      fish_color_host = "76797a"; # ui.statusline
      fish_color_host_remote = "ffbf00 --bold"; # warning
      fish_color_status = "ff4000 --bold"; # error
      fish_color_prompt_git = "eeac90"; # toxic t7
      fish_color_prompt_nix = "6e8789 --bold"; # namespace
      fish_color_prompt_ok = "d4d987"; # ui.cursor.primary (bg)
      fish_color_prompt_duration = "dad7d5 --bold"; # info
      fish_color_prompt_separator = "5b5555"; # ui.background.separator
      fish_pager_color_background = "--background=0e0e0d"; # ui.menu
      fish_pager_color_prefix = "d4d987 --bold"; # ui.text.focus
      fish_pager_color_completion = "76797a"; # ui.menu
      fish_pager_color_description = "6e8789"; # variable.parameter
      fish_pager_color_progress = "76797a --background=0e0e0d"; # ui.statusline
      fish_pager_color_selected_completion = "d4d987"; # ui.menu.selected
      fish_pager_color_selected_background = "--background=31353c"; # hints
    }
  );

  xdg.cacheFile."fish/generated_completions/.keep".text = "";
}
