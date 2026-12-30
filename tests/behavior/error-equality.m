/* NSError objects with the same contents are equal. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSDictionary *info = @{NSLocalizedDescriptionKey: @"text"};
        NSError *first = [NSError errorWithDomain: @"domain" code: 1 userInfo: nil];
        NSError *second = [NSError errorWithDomain: @"domain" code: 1 userInfo: nil];
        CHECK([first isEqual: second] && [first hash] == [second hash], @"errors without user info are equal");
        first = [NSError errorWithDomain: @"domain" code: 1 userInfo: info];
        second = [NSError errorWithDomain: @"domain" code: 1 userInfo: [[info mutableCopy] autorelease]];
        CHECK([first isEqual: second], @"errors with equal user info are equal");
        CHECK(![first isEqual: [NSError errorWithDomain: @"domain" code: 2 userInfo: info]],
              @"errors with different codes are not equal");
    }
    return TEST_RESULT;
}
