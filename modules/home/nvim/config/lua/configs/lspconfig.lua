-- Grab NvChad's default capabilities and attachments
local configs = require("nvchad.configs.lspconfig")

-- 1. Setup your standard servers (HTML, CSS, etc.)
local servers = { "html", "cssls" }

for _, lsp in ipairs(servers) do
  -- Merge NvChad defaults into the server configuration
  vim.lsp.config(lsp, {
    capabilities = configs.capabilities,
    on_attach = configs.on_attach,
    on_init = configs.on_init,
  })
  vim.lsp.enable(lsp) -- 🚀 Actually turn it on
end

-- 2. Setup your system Clangd (for NixOS)
vim.lsp.config("clangd", {
  cmd = { "clangd" }, -- Forces Neovim to look into your Nix system PATH
  capabilities = configs.capabilities,
  on_attach = configs.on_attach,
  on_init = configs.on_init,
})
vim.lsp.enable("clangd") -- 🚀 Turn on Clangd
