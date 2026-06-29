if vim.filetype and vim.filetype.add then
  vim.filetype.add({
    extension = {
      qtpl = "quicktemplate",
    },
  })
end

local grp = vim.api.nvim_create_augroup("quicktemplate_filetype_override", { clear = true })
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile", "BufEnter" }, {
  group = grp,
  pattern = "*.qtpl",
  callback = function(args)
    vim.bo[args.buf].filetype = "quicktemplate"
  end,
})

local default_links = {
  qtCommentBlock = "Comment",
  qtPlainBlock = "String",
  qtTagOpen = "Delimiter",
  qtTagClose = "Delimiter",
  qtControl = "Conditional",
  qtDirective = "Keyword",
  qtOutput = "Special",
  qtOutputCall = "Special",
  qtOutputModifier = "Special",
  qtOutputPrecision = "Number",
  qtOutputEq = "Operator",
  qtTodo = "Todo",
  qtGoSelector = "Identifier",
  qtGoIdent = "Identifier",
  qtGoOperator = "Operator",
}

local function apply_default_highlights()
  if vim.g.quicktemplate_disable_default_highlights then
    return
  end

  local links = vim.tbl_extend("force", default_links, vim.g.quicktemplate_highlight_links or {})
  for group, target in pairs(links) do
    vim.api.nvim_set_hl(0, group, { link = target, default = true })
  end
end

apply_default_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = grp,
  callback = apply_default_highlights,
})
