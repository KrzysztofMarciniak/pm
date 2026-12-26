#include <catch2/catch_all.hpp>
@@if HAS_LIB@@
#include "@@NAME@@/@@NAME@@.hpp"
@@end@@

TEST_CASE("addition works", "[example]")
{
@@if HAS_LIB@@
    REQUIRE(@@NAME_CANON@@::add(2, 3) == 5);
@@else@@
    REQUIRE(2 + 2 == 4);
@@end@@
}
