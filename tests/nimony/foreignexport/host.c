#include <stdint.h>

int fromMain(int x);
extern int nimGlobal, nimLet;
extern const int nimTable[3];
extern __thread int nimThreadvar;

/* The module that exports these is imported, but no Nim code uses them. */
int64_t from_module(int8_t a, uint8_t b, int16_t c, int d);
double mixed(double a, int b, float c);
int64_t many(int a, int b, int c, int d, int e, int f, int g, int8_t h);
int64_t noConvention(int8_t a, int b);
void bump(void);
extern int64_t module_state;

int callFromMain(int x) { return fromMain(x); }
int64_t callFromModule(void) { return from_module(-3, 200, -5, -7); }
double callMixed(void) { return mixed(1.5, -2, 0.25f); }
int64_t callMany(void) { return many(1, 2, 3, 4, 5, 6, -7, -8); }
int64_t callNoConvention(void) { return noConvention(-3, -4); }
int readVars(void) { return nimGlobal * 1000 + nimLet * 100 + nimTable[2] * 10 + nimThreadvar; }
void writeGlobal(int x) { nimGlobal = x; }
int64_t bumpTwice(void) { bump(); bump(); return module_state; }
