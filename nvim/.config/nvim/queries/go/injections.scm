; extends

; SQL keyword at the start of a string literal, so queries in constants are covered too.
; vim.regex match_str does not match a newline with \s or \n, so %x0a matches it.
([
  (raw_string_literal
    (raw_string_literal_content) @injection.content)
  (interpreted_string_literal
    (interpreted_string_literal_content) @injection.content)
]
  (#match? @injection.content "^(\\s|%x0a)*(SELECT|INSERT|UPDATE|DELETE|WITH|CREATE|ALTER|DROP|TRUNCATE|REPLACE)>")
  (#set! injection.language "sql"))
