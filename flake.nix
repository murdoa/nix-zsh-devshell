{
  description = "Reusable zsh devshell with oh-my-zsh";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    {
      lib = {
        # Export a function that returns shellHook and other shell attributes
        mkZshShell = { pkgs, extraShellHook ? "" }:
        let
          omz = pkgs.oh-my-zsh;
        in
        {
          buildInputs = [
            pkgs.zsh
            pkgs.direnv
            pkgs.neovim
            pkgs.nixfmt-rfc-style
            omz
          ];

          LOCALE_ARCHIVE = if pkgs.stdenv.isLinux then "${pkgs.glibcLocales}/lib/locale/locale-archive" else "";
          LANG = "en_US.UTF-8";

          shellHook = ''
            ${extraShellHook}

            export ZDOTDIR=$(mktemp -d)
            echo "Using temp ZDOTDIR: $ZDOTDIR"

            # Create a writable copy of oh-my-zsh
            mkdir -p "$ZDOTDIR/oh-my-zsh"
            cp -r ${omz}/share/oh-my-zsh/* "$ZDOTDIR/oh-my-zsh/"

            # Generate a .zshrc pointing at the patched theme
            cat > "$ZDOTDIR/.zshrc" << 'EOF'
export ZSH="$ZDOTDIR/oh-my-zsh"
ZSH_THEME="agnoster"

plugins=(git direnv dotenv)
ZSH_DOTENV_PROMPT=false

source "$ZSH/oh-my-zsh.sh"

## Main prompt
build_prompt() {
  RETVAL=$?
  prompt_status
  prompt_virtualenv
  prompt_aws
  prompt_context
  prompt_dir
  prompt_git
  prompt_bzr
  prompt_hg
  prompt_segment green black "nix-shell"
  prompt_end
}

export PATH="$PATH:$PWD/scripts/impl"
export EDITOR="nvim"

EOF

            export SHELL=$(which zsh)
            exec zsh
          '';
        };
      };
    };
}
