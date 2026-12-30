/* An NSError without user info still has a readable description. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSError *errors[] = {
            [NSError errorWithDomain: NSCocoaErrorDomain code: NSFileReadNoSuchFileError userInfo: nil],
            [NSError errorWithDomain: NSPOSIXErrorDomain code: 2 userInfo: nil]
        };
        for (int i = 0; i < 2; i++) {
            NSString *description = [errors[i] localizedDescription];
            OBSERVE(@"%@ %ld: %@", [errors[i] domain], (long)[errors[i] code], description);
            CHECK([description length] > 0 && [description rangeOfString: @"Error Domain="].location == NSNotFound,
                  ([NSString stringWithFormat: @"readable description for %@", [errors[i] domain]]));
        }
    }
    return TEST_RESULT;
}
