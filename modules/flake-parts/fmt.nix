{
  lib,
  inputs,
  self,
  ...
}:
{
  flake-file.inputs = {
    git-hooks = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:cachix/git-hooks.nix";
    };

    make-shell.url = "github:nicknovitski/make-shell";
    pedantix.url = "github:swarsel/pedantix";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  imports = [
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks.flakeModule
    inputs.pedantix.flakeModules.default
    inputs.make-shell.flakeModules.default
  ];

  perSystem =
    {
      config,
      pkgs,
      self',
      ...
    }:
    {
      make-shells.default.packages = [
        config.treefmt.build.wrapper
      ];

      pre-commit.settings.hooks.nix-fmt = {
        enable = true;
        entry = lib.getExe self'.formatter;
      };

      treefmt = {
        programs = {
          # nix
          deadnix.enable = true;

          # dockerfile
          dockerfmt = {
            enable = true;

            includes = [
              "*/Dockerfile"
              "*/Containerfile"
            ];

            priority = 1;
          };

          # json
          json-sort.enable = true;
          jsonfmt.enable = true;

          # just
          just = {
            enable = true;
            indentation = "  ";
          };

          nixfmt = {
            enable = true;
            excludes = [ "flake.nix" ];
            package = pkgs.nixfmt-rs;
          };

          pedantix = {
            enable = true;

            excludes = [
              "flake.nix"
              "default.nix"
            ];

            package = pkgs.pedantix;
            priority = -2;
          };

          # other
          prettier = {
            enable = true;

            excludes = [
              "*.yaml"
              "*.yml"
            ];

            priority = 1;

            settings = {
              embeddedLanguageFormatting = "auto";
              tabWidth = 2;
            };
          };

          shfmt.enable = true;
          statix.enable = true;

          # toml
          taplo = {
            enable = true;

            settings.formatting = {
              align_entries = true;
              allowed_blank_lines = 0;
              indent_tables = true;
              reorder_keys = true;
            };
          };

          # yaml
          yamlfmt = {
            enable = true;
            priority = 2;

            settings.formatter = {
              force_array_style = "block";
              force_quote_style = "single";
              indent = 2;
              indentless_arrays = true;
              line_ending = "lf";
              retain_line_breaks = true;
              trim_trailing_whitespace = true;
              type = "basic";
            };
          };
        };

        projectRoot = self;

        # projectRootFile = "flake.nix";
        settings = {
          excludes = [
            "LICENSE"
            "test/*"
            "*.svg"
            "*.tape"
            "*.env"
            "*.envrc*"
            "*.gitignore"
            # generated files
            "*.lock"
            ".pre-commit-config.yaml"
            "flake.nix"
          ];

          on-unmatched = "warn";
        };
      };
    };
}
