return function(_U)
  -- defmacro/defgeneric/defmethod share the defun node and differ only in
  -- the keyword, so one template covers the whole def family.
  local DEFUN = [[((list_lit (defun (defun_header
    keyword: (defun_keyword) @context
    function_name: (_) @name
    specifier: (_)? @context.specifier
    lambda_list: (_) @context.trailing)) @definition.%s
    (#match? @context "^(cl:)?%s$")))]]

  -- The grammar only parses lowercase def keywords into the defun node, so
  -- uppercase forms fall back to a sym_lit head. The head patterns stay
  -- unanchored on purpose: a leading "." would drop metadata-prefixed
  -- definitions like ^:foo (defvar *x*).
  local DEFUN_UPPER = [[((list_lit (sym_lit) @context . (_) @name . (_) @context.trailing) @definition.%s
    (#match? @context "(?i)^(cl:)?(defun|defmacro|defgeneric|defmethod)$"))]]

  local CONSTANTS = [[((list_lit (sym_lit) @context . (_) @name . (_) @context.trailing) @definition.constant
    (#match? @context "(?i)^(defvar|defparameter|defconstant)$"))
    ((list_lit (sym_lit) @context . (_) @name) @definition.constant
    (#match? @context "(?i)^(defvar|defparameter|defconstant)$"))]]

  local query = {}
  for _, kind in ipairs({ { "function", "defun" }, { "macro", "defmacro" },
    { "function", "defgeneric" }, { "method", "defmethod" } }) do
    query[#query + 1] = DEFUN:format(kind[1], kind[2])
    query[#query + 1] = DEFUN_UPPER:format(kind[1])
  end
  query[#query + 1] = CONSTANTS
  query[#query + 1] = [[((list_lit (sym_lit) @context . (_) @name) @definition.type
    (#match? @context "(?i)^(defclass|defstruct|define-condition)$"))]]
  -- The module line shows only the package name, so the head gets a capture
  -- name the indexer does not render.
  query[#query + 1] = [[((list_lit (sym_lit) @head . (_) @name) @definition.module
    (#match? @head "(?i)^defpackage$"))]]

  return {
    version = 1,
    parser = "commonlisp",
    import_separator = ":",
    query = table.concat(query, "\n"),
  }
end