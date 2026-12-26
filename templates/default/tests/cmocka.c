#include <stdarg.h>
#include <stddef.h>
#include <setjmp.h>
#include <cmocka.h>
@@if HAS_LIB@@
#include "@@NAME@@/@@NAME@@.h"
@@end@@

static void test_example(void **state)
{
    (void)state;
@@if HAS_LIB@@
    assert_int_equal(@@NAME_CANON@@_add(2, 3), 5);
@@else@@
    assert_int_equal(2 + 2, 4);
@@end@@
}

int main(void)
{
    const struct CMUnitTest tests[] = {
        cmocka_unit_test(test_example),
    };
    return cmocka_run_group_tests(tests, NULL, NULL);
}
