#include "@@NAME@@/@@NAME@@.h"

/* Internal helpers stay static; only what is declared in the public header
 * is part of lib@@NAME@@.a's interface. */

int @@NAME_CANON@@_add(int a, int b)
{
    return a + b;
}

const char *@@NAME_CANON@@_version(void)
{
    return "1.0";
}
