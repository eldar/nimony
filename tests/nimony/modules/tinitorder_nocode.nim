# A module without top-level code has no init proc. Whoever imports it runs
# the init procs of its imports in its place, in the same order, and nothing
# runs twice.
import std / syncio
import deps / minitnocode_via   # no code: imports a, then via2 (no code), which imports b
import deps / minitnocode_c     # has code, and imports via again
echo "main ", viaValue() + via2Value()
