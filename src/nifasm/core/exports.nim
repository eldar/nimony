#
#           nifasm — the NIF assembler
#        (c) Copyright 2026 Andreas Rumpf
#
#    See the file "license.txt", included in this distribution.
#

## What a relocatable object offers to the code it is linked with.
##
## A finished executable has one way in, its entry, and dead-code elimination
## follows from that: nifasm generates what the entry reaches. An object
## (`--emit-obj`) has more. C code that nifasm never sees can call every proc and
## read every variable that the program exports under a C name, so each of them is
## a root of the reachability walk too, and each becomes a global symbol of the
## object. The entry needs no special case here: it is the export named `main`,
## which the C runtime calls.
##
## This also means that nifasm cannot find the exports by following names, as it
## finds everything else. An imported module that nothing refers to can still
## export something. So the driver names all modules of the program on the command
## line, and nifasm asks each of them for its `(exports …)` table. The table is a
## symbol, so the module's index has its position and the rest of the module stays
## unread.
##
## In an executable the tables are ignored. Nothing can look up a name in it, and
## what only an export would keep alive is dead code there.

import std / [assertions, tables, syncio]
import nifcore, nifmodules
import "../image" / tracetable           # ExportsSymbol
import context, sem, cursors, diagnostics, modules, typesem, tags, model, decls, tagpool

include compat2   # getOrQuit on host Nim

proc handleExports*(n: var Cursor; ctx: var GenContext) =
  ## `(exports D (exportc N S)*)`: makes each `S` a root and records it under `N`.
  if not ctx.emitObj:
    skip n
    return
  n.into:
    skip n                               # the table's own name
    while n.hasMore:
      if declTag(n) != ExportcD: error("Expected (exportc <name> <symbol>) in (exports …)", n)
      n.into:
        if n.kind != StrLit: error("Expected the external name of an export", n)
        let name = getStr(n)
        inc n
        if n.kind != Symbol: error("Expected the symbol that is exported", n)
        # Resolving the symbol also marks it as used.
        let sym = lookupWithAutoImport(ctx, ctx.scope, getSymId(n), n)
        if sym == nil: error("Unknown exported symbol: " & getSym(n), n)
        if ctx.exportIndex.hasKey(name):
          let other = ctx.exports[ctx.exportIndex.getOrDefault(name)].sym
          quit "nifasm: `" & name & "` is exported twice, by " &
               ctx.nameOf(other.name) & " and by " & ctx.nameOf(sym.name)
        ctx.exportIndex[name] = ctx.exports.len
        ctx.exports.add Export(name: name, sym: sym)
        inc n

proc collectForeignExports*(ctx: var GenContext; modules: seq[string]; n: Cursor) =
  ## Reads the exports of the program's other modules. pass 2 handles those of
  ## the main module, where they are a declaration like any other. `n` is only a
  ## position for error messages.
  for modname in modules:
    openForeignModule(ctx, modname, n)
    let m = ctx.modules.getOrQuit(modname)
    let fm = m.foreign
    let table = ExportsSymbol & "." & modname
    if fm != nil and hasDecl(fm, table):
      var decl = getDecl(fm, table, asmTags, ctx.pool)
      handleExports(decl, ctx)
