return {
  -- Serveur LSP Biome : lint + diagnostics in-editor pour les repos utilisant Biome (ex. mango).
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        biome = {
          -- Ne demarre Biome que si un biome.json / biome.jsonc est present a la racine du projet.
          root_dir = function(fname)
            return require("lspconfig.util").root_pattern("biome.json", "biome.jsonc")(fname)
          end,
        },
        -- Autocompletion + go-to-definition sur les classes importees depuis un *.module.css.
        cssmodules_ls = {},
        -- Autocompletion des proprietes/valeurs CSS + hover + aperçu des couleurs via LSP.
        cssls = {
          settings = {
            -- Evite de dupliquer les diagnostics (Biome gere le lint) et les faux positifs
            -- lies aux at-rules Tailwind (@apply, @tailwind, @screen...).
            css = { validate = true, lint = { unknownAtRules = "ignore" } },
            scss = { validate = true, lint = { unknownAtRules = "ignore" } },
            less = { validate = true, lint = { unknownAtRules = "ignore" } },
          },
        },
      },
    },
  },

  -- S'assure que les binaires LSP sont disponibles via Mason.
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "biome",
        "cssmodules-language-server",
        "css-lsp",
      },
    },
  },

  -- Affiche un apercu des codes couleur (#hex, rgb(), hsl(), couleurs nommees) directement
  -- dans le buffer, et les propose aussi dans le menu d'autocompletion.
  {
    "brenoprata10/nvim-highlight-colors",
    event = "LazyFile",
    opts = {
      render = "virtual", -- "background" | "foreground" | "virtual"
      virtual_symbol = "■",
      virtual_symbol_position = "inline",
      enable_named_colors = true,
      enable_tailwind = true,
    },
  },
}
