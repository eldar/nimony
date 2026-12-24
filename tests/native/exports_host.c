/* Linked with exports_main and exports_lib (tester.nim, `exportTests`). */
int from_main(int x);
long long from_lib(signed char a, int b);
extern int lib_state;

int drive(void) {
  int ok = 0;
  if (from_main(41) == 42) ok |= 1;
  if (from_lib(-3, -2) == -32) ok |= 2;
  if (lib_state == 7) ok |= 4;
  return ok;
}
