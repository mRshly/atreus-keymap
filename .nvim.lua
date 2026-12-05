local config = debug.getinfo(1, "S").source:sub(2)
local root = vim.fs.dirname(vim.fn.fnamemodify(config, ":p"))

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("AtreusCompiler", { clear = true }),
  pattern = "arduino",
  callback = function(event)
    if vim.api.nvim_buf_get_name(event.buf) ~= root .. "/Atreus.ino" then
      return
    end

    vim.cmd.compiler("gcc")
    vim.bo[event.buf].makeprg = "make -w -C " .. vim.fn.shellescape(root) .. " check"
    -- Let Quickfix resolve the sketch relative to Make's working directory.
    vim.opt_local.errorformat:prepend({
      "%E/sketch/Atreus/%f:%l:%c: error: %m",
      "%W/sketch/Atreus/%f:%l:%c: warning: %m",
      "/sketch/Atreus/%f:%l:%c: %m",
    })
  end,
})
