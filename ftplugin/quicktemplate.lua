if vim.b.quicktemplate_ftplugin_loaded then
  return
end
vim.b.quicktemplate_ftplugin_loaded = true

local group = vim.api.nvim_create_augroup("quicktemplate_format_on_save", { clear = false })
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  buffer = 0,
  callback = function(args)
    if vim.g.quicktemplate_format_on_save == false then
      return
    end
    if not vim.bo[args.buf].modifiable or vim.bo[args.buf].readonly then
      return
    end
    local view = vim.fn.winsaveview()
    vim.api.nvim_buf_call(args.buf, function()
      vim.cmd("silent keepjumps normal! gg=G")
    end)
    vim.fn.winrestview(view)
  end,
})
