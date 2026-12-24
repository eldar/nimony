# C code calls the procs and reads the variables that a program exports with
# `exportc` (nimony#3618). The native backend gave the linker none of the names.

import std/syncio
import deps/mforeignexport

{.compile: "host.c".}

proc fromMain(x: cint): cint {.exportc, cdecl.} = x + 1
const table {.exportc: "nimTable".}: array[3, cint] = [cint 1, 2, 3]
var global {.exportc: "nimGlobal".}: cint = 5
let constant {.exportc: "nimLet".}: cint = 9
var threadLocal {.threadvar, exportc: "nimThreadvar".}: cint

proc callFromMain(x: cint): cint {.importc, cdecl.}
proc callFromModule(): int64 {.importc, cdecl.}
proc callMixed(): float64 {.importc, cdecl.}
proc callMany(): int64 {.importc, cdecl.}
proc callNoConvention(): int64 {.importc, cdecl.}
proc readVars(): cint {.importc, cdecl.}
proc writeGlobal(x: cint) {.importc, cdecl.}
proc bumpTwice(): int64 {.importc, cdecl.}

# Nim code can use an exported name too.
proc twiceByName(x: cint): cint {.importc: "nim_twice", cdecl.}

threadLocal = 4
echo callFromMain(41).int
echo callFromModule()
echo callMixed()
echo callMany()
echo callNoConvention()
echo readVars().int
writeGlobal(77)
echo global.int
echo bumpTwice()
echo twiceByName(21).int
