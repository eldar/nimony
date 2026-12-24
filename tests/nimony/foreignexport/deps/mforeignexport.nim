## Everything here is for C. No Nim module refers to any of it by its Nim name.

var state {.exportc: "module_state".}: int64 = 10

proc bump() {.exportc: "bump", cdecl.} =
  {.cast(assumeSync).}: state = state + 5

proc fromModule(a: int8; b: uint8; c: int16; d: cint): int64 {.exportc: "from_module", cdecl.} =
  a.int64 * 1000000 + b.int64 * 1000 + c.int64 * 10 + d.int64

proc mixed(a: float64; b: cint; c: float32): float64 {.exportc, cdecl.} =
  a + b.float64 + c.float64

proc many(a, b, c, d, e, f, g: cint; h: int8): int64 {.exportc, cdecl.} =
  ## More parameters than there are argument registers.
  a.int64 + b.int64 + c.int64 + d.int64 + e.int64 + f.int64 + g.int64 * 10 + h.int64 * 100

proc noConvention(a: int8; b: cint): int64 {.exportc.} =
  ## `exportc` alone says that C calls this proc, so `a` and `b` arrive as C
  ## passes them, with undefined upper bits.
  a.int64 * 100 + b.int64

proc twice(x: cint): cint {.exportc: "nim_twice", cdecl.} = x * 2
