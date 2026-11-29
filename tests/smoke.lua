-- Run: nvim --headless -c "luafile tests/smoke.lua"
local failures = {}
local function check(label, ok)
	if not ok then
		table.insert(failures, label)
	end
end

check("lazy.nvim absent", package.loaded["lazy"] == nil)
check("vim.pack manages plugins", #vim.pack.get() > 30)

for _, mod in ipairs({
	"telescope", "blink.cmp", "dap", "dapui", "conform", "gitsigns", "which-key",
	"neo-tree", "bufferline", "noice", "mini.statusline", "mini.pairs",
	"nvim-treesitter", "treesitter-context", "ibl", "trouble", "octo", "neogit",
	"toggleterm", "gopher",
}) do
	check("require " .. mod, (pcall(require, mod)))
end

for _, cmd in ipairs({ "Telescope", "Neogit", "DiffviewOpen", "Trouble", "VenvSelect", "Git", "Mason", "Octo", "GoTagAdd" }) do
	check("command " .. cmd, vim.fn.exists(":" .. cmd) == 2)
end

local theme_ok, theme = pcall(dofile, vim.fn.expand("~/.config/theme/nvim.lua"))
check("colorscheme", vim.g.colors_name == (theme_ok and theme.colorscheme or "catppuccin-mocha"))
for _, lhs in ipairs({ "<Space>f", "<Space>dc", "<Space><Space>", "<Space>e", "<Space>xx", "<Space>gb", "<M-h>" }) do
	check("map " .. lhs, vim.fn.maparg(lhs, "n") ~= "")
end

-- Split focus lives on Ctrl+hjkl; Shift+hjkl keep their built-in meanings.
for key, direction in pairs({ h = "left", j = "lower", k = "upper", l = "right" }) do
	local map = vim.fn.maparg("<C-" .. key .. ">", "n", false, true)
	check("ctrl+" .. key .. " focuses the " .. direction .. " window", (map.desc or ""):find(direction, 1, true) ~= nil)
	check(key:upper() .. " is not remapped", vim.fn.maparg(key:upper(), "n") == "")
	check("ctrl+shift+" .. key .. " is free", vim.fn.maparg("<C-S-" .. key .. ">", "n") == "")
end
check("<leader>a generates a docstring", vim.fn.maparg("<Space>a", "n", false, true).desc == "Add Docstring")

local errors = vim.tbl_filter(function(line)
	return line:match("E%d+:") or line:match("Error")
end, vim.split(vim.fn.execute("messages"), "\n"))
check("no startup errors: " .. table.concat(errors, " | "), #errors == 0)

if #failures > 0 then
	io.stderr:write("FAIL\n" .. table.concat(failures, "\n") .. "\n")
	vim.cmd("cquit 1")
end
io.stdout:write("PASS\n")
vim.cmd("qall!")
