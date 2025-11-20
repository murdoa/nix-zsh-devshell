# Zsh Development Shell

A reusable Nix flake that provides a pre-configured zsh development environment with oh-my-zsh, agnoster theme, and common development tools.

## Features

- **Zsh** with oh-my-zsh
- **Agnoster theme** with custom prompt showing "nix-shell"
- **Plugins**: git, direnv, dotenv
- **Built-in tools**: neovim, nixfmt-rfc-style, direnv
- **Customizable**: Add your own shell hooks and packages

## Usage

### Basic Usage

Add this flake as an input to your `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zsh-devshell.url = "github:murdoa/nix-zsh-devshell";
  };

  outputs = { self, nixpkgs, zsh-devshell }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        inherit (zsh-devshell.lib.mkZshShell { inherit pkgs; })
          buildInputs shellHook LOCALE_ARCHIVE LANG;
      };
    };
}
```

### With Additional Packages

```nix
devShells.${system}.default =
  let
    zshShell = zsh-devshell.lib.mkZshShell { inherit pkgs; };
  in
  pkgs.mkShell {
    buildInputs = zshShell.buildInputs ++ [
      pkgs.nodejs
      pkgs.python3
      pkgs.git
    ];

    inherit (zshShell) shellHook LOCALE_ARCHIVE LANG;
  };
```

### With Custom Shell Hook

```nix
devShells.${system}.default =
  let
    zshShell = zsh-devshell.lib.mkZshShell {
      inherit pkgs;
      extraShellHook = ''
        echo "Welcome to my project!"
        export MY_VAR="custom value"
      '';
    };
  in
  pkgs.mkShell {
    inherit (zshShell) buildInputs shellHook LOCALE_ARCHIVE LANG;
  };
```

## What's Included

- **zsh**: The Z shell
- **oh-my-zsh**: Framework for managing zsh configuration
- **direnv**: Load/unload environment variables based on directory
- **neovim**: Modern vim-based text editor
- **nixfmt-rfc-style**: Nix code formatter

## Configuration

The shell is pre-configured with:
- Agnoster theme
- Git, direnv, and dotenv plugins enabled
- `$EDITOR` set to `nvim`
- `$PATH` includes `$PWD/scripts/impl`

## License

This configuration is provided as-is for use in your projects.
