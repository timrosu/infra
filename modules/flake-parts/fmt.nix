{ lib, inputs, ... }:
{
  flake-file.inputs = {
    git-hooks = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:cachix/git-hooks.nix";
    };

    pedantix.url = "github:swarsel/pedantix";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  imports = [
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks.flakeModule
    inputs.pedantix.flakeModules.default
  ];

  perSystem =
    { pkgs, self', ... }:
    {
      pre-commit.settings.hooks.nix-fmt = {
        enable = true;
        entry = lib.getExe self'.formatter;
      };

      treefmt = {
        projectRoot = self';
        programs = {
          # nix
          deadnix.enable = true;
          statix.enable = true;
          nixfmt = {
            enable = true;
            package = pkgs.nixfmt-rs;
          };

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

          # yaml
          yamlfmt = {
            enable = true;
            settings.formatter = {
              type = "basic";
              line_ending = "lf";
              indent = 2;
              indentless_arrays = true;
              trim_trailing_whitespace = true;
              force_quote_style = "single";
              force_array_style = "block";
              retain_line_breaks = true;
            };
            priority = 2;
          };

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

          # other
          prettier = {
            enable = true;
            settings.tabWidth = 2;
            settings.embeddedLanguageFormatting = "auto";
            excludes = [
              "*.yaml"
              "*.yml"
            ];
            priority = 1;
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

          shfmt.enable = true;
        };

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
