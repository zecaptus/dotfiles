return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = (function()
        -- Choix du formateur pour TS/JS :
        --  - Monorepo Kiwi (/kiwi/ strict, pas kiwi-light) : packages/app -> biome, reste -> prettier
        --  - Tous les autres projets : biome (comportement global inchangé)
        local function js_formatter(bufnr)
          local path = vim.api.nvim_buf_get_name(bufnr)
          -- match strict du monorepo kiwi : "/kiwi/" évite de capturer "/kiwi-light/"
          local is_kiwi = path:match("/kiwi/") ~= nil
          if is_kiwi then
            if path:match("/kiwi/packages/app/") then
              return { "biome" }
            end
            return { "prettier" }
          end
          return { "biome" }
        end

        return {
          javascript = js_formatter,
          javascriptreact = js_formatter,
          typescript = js_formatter,
          typescriptreact = js_formatter,
          json = js_formatter,
          jsonc = js_formatter,
          css = { "prettier" },
          html = { "prettier" },
          yaml = { "prettier" },
          markdown = { "prettier" },
        }
      end)(),

      default_format_opts = {
        timeout_ms = 3000,
        lsp_format = "fallback",
      },
      formatters = {
        biome = {
          -- Biome resout le pattern "includes" (ex. "src/**") RELATIVEMENT a son cwd.
          -- Il faut donc : (1) lancer biome depuis le dossier du biome.json, et
          -- (2) lui passer un --stdin-file-path RELATIF a ce cwd.
          -- Un chemin absolu ne matche jamais "src/**" -> "formatter is currently disabled".
          cwd = require("conform.util").root_file({ "biome.json", "biome.jsonc" }),
          require_cwd = true,
          args = function(_, ctx)
            -- Recalcule la racine du biome.json (ctx.cwd n'existe pas dans le contexte conform).
            local root = vim.fs.root(ctx.dirname, { "biome.json", "biome.jsonc" })
            local path = ctx.filename
            if root and vim.startswith(ctx.filename, root) then
              -- chemin relatif a la racine du biome.json (retire "root/")
              path = ctx.filename:sub(#root + 2)
            end
            return { "format", "--stdin-file-path", path }
          end,
        },
      },
    },
  },

  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "biome",
        "prettier",
      },
    },
  },
}
