{ pkgs, ... }:
{
  programs.neovim.plugins = [
    {
      type = "lua";
      plugin = pkgs.vimPlugins.conform-nvim;
      config = ''
        -- Prefer the project's own copy of a tool (nearest .venv, then $PATH, e.g. from a
        -- direnv devShell), falling back to the version pinned in the Nix config.
        local function project_bin(name, fallback)
          return function(_, ctx)
            local venv_root = vim.fs.root(ctx.dirname, ".venv")
            if venv_root then
              local venv_bin = venv_root .. "/.venv/bin/" .. name
              if vim.fn.executable(venv_bin) == 1 then
                return venv_bin
              end
            end
            local on_path = vim.fn.exepath(name)
            if on_path ~= "" then
              return on_path
            end
            return fallback
          end
        end

        local function read_file(path)
          local f = io.open(path, "r")
          if not f then
            return nil
          end
          local content = f:read("*a")
          f:close()
          return content
        end

        -- Pick Python formatters based on the project's config. Override per-project
        -- (e.g. in .lvimrc) with: let b:python_formatters = ['ruff_format']
        -- An empty list disables formatting.
        local function python_formatters(bufnr)
          local override = vim.b[bufnr].python_formatters or vim.g.python_formatters
          if override then
            return override
          end

          local root = vim.fs.root(bufnr, { "pyproject.toml", "ruff.toml", ".ruff.toml", "setup.cfg", ".git" })
          if root then
            local pyproject = read_file(root .. "/pyproject.toml") or ""
            if pyproject:find("%[tool%.black%]") then
              return { "isort", "black" }
            end
            if vim.uv.fs_stat(root .. "/ruff.toml")
              or vim.uv.fs_stat(root .. "/.ruff.toml")
              or pyproject:find("%[tool%.ruff") then
              return { "ruff_organize_imports", "ruff_format" }
            end
          end
          return { "isort", "black" }
        end

        require("conform").setup({
          formatters_by_ft = {
            go = { "goimports" },
            markdown = { "deno_fmt" },
            nix = { "nixfmt" },
            python = python_formatters,
            typescript = { "prettier" },
          },
          formatters = {
            black = { command = project_bin("black", "${pkgs.black}/bin/black") },
            isort = {
              command = project_bin("isort", "${pkgs.isort}/bin/isort"),
              -- Default to the black profile only when the project has no isort config.
              prepend_args = function(_, ctx)
                local root = vim.fs.root(ctx.dirname, { ".isort.cfg", "pyproject.toml", "setup.cfg", ".editorconfig" })
                if root then
                  if vim.uv.fs_stat(root .. "/.isort.cfg") then
                    return {}
                  end
                  if (read_file(root .. "/pyproject.toml") or ""):find("%[tool%.isort%]")
                    or (read_file(root .. "/setup.cfg") or ""):find("%[isort%]")
                    or (read_file(root .. "/setup.cfg") or ""):find("%[tool:isort%]") then
                    return {}
                  end
                end
                return { "--profile", "black" }
              end,
            },
            ruff_format = { command = project_bin("ruff", "${pkgs.ruff}/bin/ruff") },
            ruff_organize_imports = { command = project_bin("ruff", "${pkgs.ruff}/bin/ruff") },
            deno_fmt = { command = "${pkgs.deno}/bin/deno" },
            goimports = { command = "${pkgs.gotools}/bin/goimports" },
            nixfmt = { command = "${pkgs.nixfmt}/bin/nixfmt" },
            prettier = {
              command = "${pkgs.prettier}/bin/prettier",
              prepend_args = { "--trailing-comma", "es5" },
            },
          },
        })
        vim.keymap.set('n', '<C-f>', function()
          require("conform").format {
            lsp_fallback = "always",
            timeout_ms = 5000,
          }
        end, opts)
      '';
    }
  ];
}
