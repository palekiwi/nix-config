local M = {}

M.root_markers = { "pyproject.toml", "uv.lock", ".python-version", "setup.py", "setup.cfg", ".git" }

---Directory of the Python project containing `path`, if any.
---@param path string
---@return string|nil
M.project_root = function(path)
  return vim.fs.root(path, M.root_markers)
end

---Executable `<root>/.venv/bin/<name>`, or nil when absent.
---@param root string|nil
---@param name string
---@return string|nil
M.venv_bin = function(root, name)
  if not root then
    return nil
  end
  local bin = root .. "/.venv/bin/" .. name
  if vim.fn.executable(bin) == 1 then
    return bin
  end
  return nil
end

---Project venv binary for the buffer, falling back to `name` on PATH.
---@param bufnr integer
---@param name string
---@return string
M.bin_for_buf = function(bufnr, name)
  local path = vim.api.nvim_buf_get_name(bufnr)
  return M.venv_bin(M.project_root(path), name) or name
end

return M
