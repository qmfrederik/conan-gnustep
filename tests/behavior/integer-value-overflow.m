/* -intValue, -integerValue and -longLongValue of a string stop at the limits of their types. */
#import <Foundation/Foundation.h>
#include <limits.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSString *large = @"99999999999999999999";
        NSString *small = @"-99999999999999999999";

        OBSERVE(@"%@: int %d, integer %ld, long long %lld", large,
                [large intValue], (long)[large integerValue], [large longLongValue]);
        OBSERVE(@"%@: int %d, integer %ld, long long %lld", small,
                [small intValue], (long)[small integerValue], [small longLongValue]);
        CHECK([large intValue] == INT_MAX, @"-intValue of a too large number");
        CHECK([large integerValue] == NSIntegerMax, @"-integerValue of a too large number");
        CHECK([large longLongValue] == LLONG_MAX, @"-longLongValue of a too large number");
        CHECK([small intValue] == INT_MIN, @"-intValue of a too small number");
        CHECK([small integerValue] == NSIntegerMin, @"-integerValue of a too small number");
        CHECK([small longLongValue] == LLONG_MIN, @"-longLongValue of a too small number");
    }
    return TEST_RESULT;
}
