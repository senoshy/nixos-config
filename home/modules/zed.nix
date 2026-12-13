{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.home.zed;
in {
  options.home.zed = {
    enable = lib.mkEnableOption "Zed editor IDE configuration";
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."rustfmt/rustfmt.toml".text = ''
      max_width = 100
      fn_call_width = 30
      struct_lit_width = 30
      array_width = 30
    '';

    programs.zed-editor = {
      enable = true;

      extensions = [
        "cmake"
        "live-server"
        "lua"
        "make"
        "nix"
        "toml"
      ];

      extraPackages = with pkgs; [
        # C / C++
        clang-tools
        cmake
        gdb
        lldb
        neocmakelsp
        ninja

        # Nix
        alejandra
        nixd
        statix

        # Python
        basedpyright
        python3Packages.debugpy
        ruff

        # Lua
        lua-language-server
        stylua

        # Rust
        cargo
        clippy
        rust-analyzer
        rustc
        rustfmt

        # TOML
        taplo
      ];

      userSettings = {
        cli_default_open_behavior = "existing_window";
        load_direnv = "shell_hook";

        buffer_font_family = "Liga SFMono Nerd Font";
        buffer_font_size = 14;
        ui_font_family = "Liga SFMono Nerd Font";
        ui_font_size = 14;

        format_on_save = "on";
        ensure_final_newline_on_save = true;
        remove_trailing_whitespace_on_save = true;
        show_whitespaces = "selection";

        inlay_hints = {
          enabled = true;
          show_type_hints = true;
          show_parameter_hints = true;
          show_other_hints = true;
        };

        diagnostics = {
          inline = {
            enabled = true;
          };
        };

        git = {
          inline_blame = {
            enabled = true;
          };
        };

        tabs = {
          file_icons = true;
          git_status = true;
        };

        project_panel = {
          git_status = true;
        };

        telemetry = {
          diagnostics = false;
          metrics = false;
        };

        languages = let
          cLang = {
            language_servers = ["clangd"];
            formatter = "language_server";
            tab_size = 4;
          };
        in {
          C = cLang;
          "C++" = cLang;

          Nix = {
            language_servers = ["nixd" "!nil"];
            formatter = {
              external = {
                command = "alejandra";
                arguments = ["-q" "-"];
              };
            };
            tab_size = 2;
          };

          Python = {
            language_servers = ["basedpyright" "ruff" "!pyright" "!pylsp"];
            formatter = [
              {code_action = "source.organizeImports.ruff";}
              {code_action = "source.fixAll.ruff";}
              {language_server = {name = "ruff";};}
            ];
            tab_size = 4;
          };

          Lua = {
            language_servers = ["lua-language-server"];
            formatter = {
              external = {
                command = "stylua";
                arguments = ["-" "--stdin-filepath" "{buffer_path}"];
              };
            };
            tab_size = 2;
          };

          Rust = {
            language_servers = ["rust-analyzer"];
            formatter = "language_server";
            tab_size = 4;
          };

          TOML = {
            language_servers = ["taplo"];
            formatter = "language_server";
            tab_size = 2;
          };
        };

        lsp = {
          clangd = {
            binary = {
              path_lookup = true;
              arguments = [
                "--background-index"
                "--clang-tidy"
                "--completion-style=detailed"
                "--header-insertion=iwyu"
                "--function-arg-placeholders=0"
              ];
            };
          };

          neocmakelsp = {
            binary = {
              path_lookup = true;
            };
          };

          nixd = {
            binary = {
              path_lookup = true;
            };
            settings = {
              formatting = {
                command = ["alejandra"];
              };
            };
          };

          basedpyright = {
            binary = {
              path_lookup = true;
            };
            settings = {
              basedpyright = {
                analysis = {
                  typeCheckingMode = "standard";
                  diagnosticMode = "openFilesOnly";
                  autoImportCompletions = true;
                  inlayHints = {
                    variableTypes = true;
                    callArgumentNames = true;
                    functionReturnTypes = true;
                    genericTypes = true;
                  };
                };
              };
            };
          };

          ruff = {
            binary = {
              path_lookup = true;
            };
          };

          lua-language-server = {
            binary = {
              path_lookup = true;
            };
            settings = {
              Lua = {
                hint = {
                  enable = true;
                  paramName = "All";
                  setType = true;
                };
                diagnostics = {
                  globals = ["vim"];
                };
                telemetry = {
                  enable = false;
                };
              };
            };
          };

          rust-analyzer = {
            binary = {
              path_lookup = true;
            };
            initialization_options = {
              check = {
                command = "clippy";
              };
              cargo = {
                allFeatures = true;
              };
              procMacro = {
                enable = true;
              };
              inlayHints = {
                bindingModeHints = {
                  enable = true;
                };
                closureReturnTypeHints = {
                  enable = "with_block";
                };
                lifetimeElisionHints = {
                  enable = "skip_trivial";
                };
              };
            };
          };

          taplo = {
            binary = {
              path_lookup = true;
            };
          };
        };
      };
    };
  };
}
