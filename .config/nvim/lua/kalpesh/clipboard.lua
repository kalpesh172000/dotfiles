vim.opt.clipboard = "unnamedplus"

-- Over SSH, pbcopy can't reach the macOS pasteboard (exit 1 -> EPIPE in nvim),
-- and it would copy to the Mac's clipboard anyway, not your local machine's.
-- Use OSC 52 so the terminal on your local machine (Windows Terminal) receives the copy.
if os.getenv("SSH_TTY") or os.getenv("SSH_CONNECTION") then
    local osc52 = require("vim.ui.clipboard.osc52")
    -- Windows Terminal doesn't support OSC 52 paste, so `p` pastes the last yank from this nvim.
    local cache = { {}, "v" }
    local function copy(reg)
        local send = osc52.copy(reg)
        return function(lines, regtype)
            cache = { lines, regtype }
            send(lines, regtype)
        end
    end
    local function paste() return cache end
    vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = copy("+"), ["*"] = copy("*") },
        paste = { ["+"] = paste, ["*"] = paste },
    }
end
