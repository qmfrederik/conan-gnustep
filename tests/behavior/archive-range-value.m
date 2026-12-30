/* An NSValue holding a range can be archived. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        @try {
            NSValue *read = [NSKeyedUnarchiver unarchiveObjectWithData:
                             [NSKeyedArchiver archivedDataWithRootObject: [NSValue valueWithRange: NSMakeRange(1, 2)]]];
            NSRange range = [read rangeValue];
            OBSERVE(@"read {%lu, %lu}", (unsigned long)range.location, (unsigned long)range.length);
            CHECK(range.location == 1 && range.length == 2, @"keeps the range");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"archives a range");
        }
    }
    return TEST_RESULT;
}
