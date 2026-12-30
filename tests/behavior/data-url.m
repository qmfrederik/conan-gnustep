/* NSURLSession loads data: URLs. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"
#import "HTTPSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSURL *url = [NSURL URLWithString: @"data:text/plain;base64,aGk="];
        NSError *error = nil;
        NSData *data = fetch([NSURLRequest requestWithURL: url], NULL, &error);
        OBSERVE(@"body %@, error %@ %ld", text(data), [error domain], (long)[error code]);
        CHECK([text(data) isEqualToString: @"hi"], @"returns the data of the URL");
    }
    return TEST_RESULT;
}
