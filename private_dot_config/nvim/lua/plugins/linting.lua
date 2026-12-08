return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      -- Le lint JS/TS est gere par le LSP Biome (repo mango migre sur Biome).
      -- Plus d'eslint_d ici : il n'y a plus de config ESLint dans mango.
      linters_by_ft = {},
    },
  },
}
