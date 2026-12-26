#define DOCTEST_CONFIG_IMPLEMENT_WITH_MAIN
#include <doctest/doctest.h>
@@if HAS_LIB@@
#include "@@NAME@@/@@NAME@@.hpp"
@@end@@

TEST_CASE("addition works")
{
@@if HAS_LIB@@
    CHECK(@@NAME_CANON@@::add(2, 3) == 5);
@@else@@
    CHECK(2 + 2 == 4);
@@end@@
}
