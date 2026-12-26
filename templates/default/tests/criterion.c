#include <criterion/criterion.h>
@@if HAS_LIB@@
#include "@@NAME@@/@@NAME@@.h"
@@end@@

Test(example, addition)
{
@@if HAS_LIB@@
    cr_assert_eq(@@NAME_CANON@@_add(2, 3), 5);
@@else@@
    cr_assert_eq(2 + 2, 4);
@@end@@
}
