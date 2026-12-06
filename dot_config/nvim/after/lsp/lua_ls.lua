-- @type vim.lsp.Config
local config = {
	-- @type lspconfig.setting.lua_ls
	settings = {
		Lua = {
			runtime = {
				version = 'LuaJIT',
			},
			-- Make the server aware of Neovim runtime files
			workspace = {
				checkThirdParty = false,
				library = { vim.env.VIMRUNTIME },
			},
		},
	},
}

return config
