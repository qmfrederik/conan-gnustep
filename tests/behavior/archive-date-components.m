/* NSDateComponents can be archived. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSDateComponents *components = [[[NSDateComponents alloc] init] autorelease];
        [components setYear: 2000];
        [components setMonth: 2];
        [components setDay: 3];
        @try {
            NSDateComponents *read = [NSKeyedUnarchiver unarchiveObjectWithData:
                                      [NSKeyedArchiver archivedDataWithRootObject: components]];
            OBSERVE(@"read %ld-%ld-%ld", (long)[read year], (long)[read month], (long)[read day]);
            CHECK([read year] == 2000 && [read month] == 2 && [read day] == 3, @"keeps the components");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"archives date components");
        }
    }
    return TEST_RESULT;
}
