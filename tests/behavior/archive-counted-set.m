/* An NSCountedSet survives keyed archiving with its counts. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSCountedSet *set = [NSCountedSet set];
        [set addObject: @"a"];
        [set addObject: @"a"];
        [set addObject: @"b"];
        @try {
            NSCountedSet *read = [NSKeyedUnarchiver unarchiveObjectWithData:
                                  [NSKeyedArchiver archivedDataWithRootObject: set]];
            OBSERVE(@"%lu objects, counts %lu and %lu", (unsigned long)[read count],
                    (unsigned long)[read countForObject: @"a"], (unsigned long)[read countForObject: @"b"]);
            CHECK([read countForObject: @"a"] == 2 && [read countForObject: @"b"] == 1, @"keeps the counts");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"archives a counted set");
        }
    }
    return TEST_RESULT;
}
