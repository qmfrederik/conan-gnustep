/* Large integers and doubles are compared exactly. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSNumber *integer = [NSNumber numberWithLongLong: 9007199254740993LL];
        NSNumber *floating = [NSNumber numberWithDouble: 9007199254740992.0];
        OBSERVE(@"isEqual %d, compare %ld", [integer isEqual: floating], (long)[integer compare: floating]);
        CHECK(![integer isEqual: floating], @"2^53 + 1 is not equal to the double 2^53");
        CHECK([integer compare: floating] == NSOrderedDescending, @"2^53 + 1 is larger than the double 2^53");
    }
    return TEST_RESULT;
}
