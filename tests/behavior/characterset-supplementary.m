/* A character set made from a string contains its characters outside the Basic Multilingual Plane. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSCharacterSet *set = [NSCharacterSet characterSetWithCharactersInString: @"a\U0001F418"];
        CHECK([set longCharacterIsMember: 'a'], @"contains the letter");
        CHECK([set longCharacterIsMember: 0x1F418], @"contains the emoji");
        NSRange range = [@"x\U0001F418" rangeOfCharacterFromSet: set];
        OBSERVE(@"the emoji was found at %lu, length %lu",
                (unsigned long)range.location, (unsigned long)range.length);
        CHECK(range.location == 1 && range.length == 2, @"-rangeOfCharacterFromSet: finds the emoji");
    }
    return TEST_RESULT;
}
