///|
test "parse_module matches Menhir LALR reduction lookahead for unary constructors" {
  // Menhir merges TopDef and ParenFirst states for `type_expr -> type_inst annot`,
  // so `)` / `*` / `,` reduce `shared` (running the arity check) before failing,
  // whereas `]` triggers a raw syntax error before reducing.
  let err_rparen = try {
    ignore(
      @atd.parse_module(
        b"type tag =  shared) string\n priorityA = int",
        pos_fname="fuzz.atd",
      ),
    )
    ""
  } catch {
    @atd.AtdError(msg) => msg
  }
  assert_eq(
    err_rparen, "File \"fuzz.atd\", line 1, characters 10-18:\nshared expects one argument",
  )
  let err_rbrack = try {
    ignore(@atd.parse_module(b"type tag = shared]", pos_fname="fuzz.atd"))
    ""
  } catch {
    @atd.AtdError(msg) => msg
  }
  assert_eq(
    err_rbrack, "Syntax error:\nFile \"fuzz.atd\", line 1, characters 18-18",
  )
}
