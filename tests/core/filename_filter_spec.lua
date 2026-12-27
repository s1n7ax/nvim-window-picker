describe('filename filter', function()
	it('filters literal basenames independently of paths', function()
		local filter =
			require('window-picker.filters.default-window-filter'):new()
		filter:set_config({
			include_current_win = true,
			file_name_contains = { 'skip[1]' },
			file_path_contains = { 'blocked-dir' },
		})

		local root = vim.fn.tempname()
		local function window(path)
			vim.cmd('new')
			if path then
				vim.api.nvim_buf_set_name(0, root .. '/' .. path)
			end
			return vim.api.nvim_get_current_win()
		end

		local matching = window('allowed/skip[1].txt')
		local pattern_only = window('allowed/skip1.txt')
		local directory_only = window('skip[1]/keep.txt')
		local blocked_path = window('blocked-dir/keep.txt')
		local unnamed = window()
		local windows =
			{ matching, pattern_only, directory_only, blocked_path, unnamed }
		local actual = filter:filter_windows(windows)

		for _, win in ipairs(windows) do
			vim.api.nvim_win_close(win, true)
		end

		assert.same({ pattern_only, directory_only, unnamed }, actual)
	end)
end)
