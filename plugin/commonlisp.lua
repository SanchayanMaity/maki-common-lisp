maki.api.set_slot("index.languages", function(prev, file)
  local specs, err = prev(file)
  specs = specs or { err }
  if file.ext == "cl" or file.ext == "lisp" then
    local ok, add_err = maki.treesitter.language.add("commonlisp")
    table.insert(specs, ok and require("commonlisp.spec") or add_err)
  end
  return specs
end)