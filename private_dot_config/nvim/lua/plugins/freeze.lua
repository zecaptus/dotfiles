return {
  "charm-and-friends/freeze.nvim",
  cmd = "Freeze",
  keys = {
    { "<leader>cs", ":Freeze<CR>", mode = { "n", "v" }, desc = "Capture code screenshot" },
    { "<leader>cy", ":FreezeCopy<CR>", mode = "n", desc = "Copy code screenshot to clipboard" },
    { "<leader>cy", ":'<,'>FreezeCopy<CR>", mode = "v", desc = "Copy code screenshot to clipboard" },
  },
  config = function(_, opts)
    require("freeze").setup(opts)
    vim.api.nvim_create_user_command("FreezeCopy", function(o)
      local start_line = o.line1
      local end_line = o.line2

      local filename = vim.fn.expand("%:t")
      local tmpdir = vim.fn.tempname()
      vim.fn.mkdir(tmpdir, "p")
      local src = tmpdir .. "/" .. (filename ~= "" and filename or "code")
      local png = tmpdir .. "/out.png"

      local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
      vim.fn.writefile(lines, src)

      vim.fn.system({
        "freeze", src,
        "--show-line-numbers",
        "--lines", start_line .. "," .. end_line,
        "--theme", "tokyonight-storm",
        "--background", "#24283b",
        "--window",
        "--border.radius", "8",
        "--border.width", "1",
        "--border.color", "#414868",
        "--shadow.blur", "20",
        "--shadow.x", "0",
        "--shadow.y", "8",
        "--font.size", "13",
        "--font.ligatures",
        "-o", png,
      })

      local script = ('set the clipboard to (read (POSIX file "%s") as «class PNGf»)'):format(png)
      vim.fn.jobstart({ "osascript", "-e", script }, {
        on_exit = function()
          vim.fn.delete(tmpdir, "rf")
          vim.notify("Screenshot copied to clipboard", vim.log.levels.INFO)
        end,
      })
    end, { range = true })
  end,
  opts = {
    theme = "tokyonight-storm",
    background = "#24283b",
    window = true,
    border = {
      radius = 8,
      width = 1,
      color = "#414868",
    },
    shadow = {
      blur = 20,
      x = 0,
      y = 8,
    },
    padding = { 20, 40 },
    margin = { 20, 40 },
    font = {
      size = 13,
      ligatures = true,
    },
  },
}
