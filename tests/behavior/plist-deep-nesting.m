/* Reading a very deeply nested, unterminated property list fails with an error. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSString *string = [@"" stringByPaddingToLength: 200000 withString: @"(" startingAtIndex: 0];
        NSError *error = nil;
        id plist = [NSPropertyListSerialization propertyListWithData: [string dataUsingEncoding: NSUTF8StringEncoding]
                                                             options: 0 format: NULL error: &error];
        OBSERVE(@"returned %@, error %@ %ld", plist == nil ? @"nil" : @"an object",
                [error domain], (long)[error code]);
        CHECK(plist == nil && error != nil, @"returns nil and an error");
    }
    return TEST_RESULT;
}
