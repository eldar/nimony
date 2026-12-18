# Modules without startup code have no init proc (#3540); the init procs
# behind them still run, in the same order.
import std / syncio
import deps / [minitnc_empty1, minitnc_code2, minitnc_globals, minitnc_when,
  minitnc_plain, minitnc_wasmoved, minitnc_generic]
echo "main ", e1(), " ", g, " ", counter(), " ", counter()
echo "globals ", plain(), " ", plain(), " ", hooked()
echo "generic ", tally(1), " ", tally('c'), " ", tally(2)
