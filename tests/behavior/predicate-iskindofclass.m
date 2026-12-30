/* A predicate format can call -isKindOfClass: on the evaluated object. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        @try {
            NSPredicate *predicate = [NSPredicate predicateWithFormat: @"self isKindOfClass: %@", [NSString class]];
            OBSERVE(@"parsed as %@: %@", NSStringFromClass([predicate class]), predicate);
            CHECK([predicate evaluateWithObject: @"text"], @"matches an instance of the class");
            CHECK(![predicate evaluateWithObject: [NSNumber numberWithInt: 1]], @"doesn't match another object");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"+predicateWithFormat: accepts 'self isKindOfClass: %@'");
        }
    }
    return TEST_RESULT;
}
