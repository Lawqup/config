return {
	'nvim-treesitter/nvim-treesitter',
	branch = 'main',
	lazy = false,
	build = ':TSUpdate',
	config = function()
		local treesitter = require('nvim-treesitter')
		treesitter.setup({ install_dir = vim.fn.stdpath('data') .. '/site' })
		treesitter.install({
			'c', 'lua', 'vim', 'vimdoc', 'query',
			'markdown', 'markdown_inline', 'python', 'bash',
		})

		local group = vim.api.nvim_create_augroup('TreesitterHighlight', { clear = true })
		vim.api.nvim_create_autocmd('FileType', {
			group = group,
			callback = function(event)
				local lang = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
				if not lang then return end
				if pcall(vim.treesitter.start, event.buf, lang) then return end
				-- Preserve automatic installation for supported languages encountered later.
				if not require('nvim-treesitter.parsers')[lang] then return end
				treesitter.install({ lang }):await(function(err)
					if err then return end
					vim.schedule(function()
						if vim.api.nvim_buf_is_valid(event.buf) then
							pcall(vim.treesitter.start, event.buf, lang)
						end
					end)
				end)
			end,
		})
	end,
}
