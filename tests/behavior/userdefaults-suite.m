/* NSUserDefaults can be created for a named suite. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

#ifndef __APPLE__
/* Declared here, so that the test builds against a library which does not have the method yet. */
@interface NSUserDefaults (Behavior)
- (id) initWithSuiteName: (NSString *)suiteName;
@end
#endif

int
main(void)
{
    @autoreleasepool {
        @try {
            NSUserDefaults *suite = [[[NSUserDefaults alloc] initWithSuiteName: @"behavior.tests.suite"] autorelease];
            [suite setObject: @"value" forKey: @"BehaviorSuiteKey"];
            CHECK([[suite stringForKey: @"BehaviorSuiteKey"] isEqualToString: @"value"], @"the suite keeps a value");
            id standard = [[NSUserDefaults standardUserDefaults] objectForKey: @"BehaviorSuiteKey"];
            OBSERVE(@"standard defaults see %@", standard);
            CHECK(standard == nil, @"the value is not visible in the standard defaults");
            [suite removeObjectForKey: @"BehaviorSuiteKey"];
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"-initWithSuiteName: is implemented");
        }
    }
    return TEST_RESULT;
}
