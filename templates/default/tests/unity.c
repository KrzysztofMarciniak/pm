#include "unity.h"
@@if HAS_LIB@@
#include "@@NAME@@/@@NAME@@.h"
@@end@@

void setUp(void) {}
void tearDown(void) {}

void test_example(void)
{
@@if HAS_LIB@@
    TEST_ASSERT_EQUAL_INT(5, @@NAME_CANON@@_add(2, 3));
@@else@@
    TEST_ASSERT_EQUAL_INT(4, 2 + 2);
@@end@@
}

int main(void)
{
    UNITY_BEGIN();
    RUN_TEST(test_example);
    return UNITY_END();
}
