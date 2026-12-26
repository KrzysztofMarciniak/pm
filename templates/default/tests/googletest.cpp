#include <gtest/gtest.h>
@@if HAS_LIB@@
#include "@@NAME@@/@@NAME@@.hpp"
@@end@@

TEST(ExampleTest, Addition)
{
@@if HAS_LIB@@
    EXPECT_EQ(@@NAME_CANON@@::add(2, 3), 5);
@@else@@
    EXPECT_EQ(2 + 2, 4);
@@end@@
}

int main(int argc, char **argv)
{
    ::testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}
