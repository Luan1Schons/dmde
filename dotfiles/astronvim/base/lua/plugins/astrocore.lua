return {
  {
    "AstroNvim/astrocore",
    opts = {
      options = {
        g = {
          mapleader = " ",
        },
        opt = {
          relativenumber = true,
          number = true,
          spell = false,
          signcolumn = "yes",
          wrap = false,
        },
      },
      mappings = {
        n = {
          ["<Leader>bn"] = { "<cmd>tabnew<cr>", desc = "New tab" },
        },
      },
    },
  },
}
