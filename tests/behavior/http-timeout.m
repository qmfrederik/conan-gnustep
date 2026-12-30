/* A request which takes longer than its timeout fails. Run through run-with-server.py. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"
#import "HTTPSupport.h"

int
main(int argc, char **argv)
{
    @autoreleasepool {
        if (argc < 2)
            return 2;
        NSMutableURLRequest *request = requestFor(argv[1], @"/slow");
        [request setTimeoutInterval: 1];
        NSError *error = nil;
        NSDate *start = [NSDate date];
        NSData *data = fetch(request, NULL, &error);
        OBSERVE(@"after %.1f s: body %@, error %@ %ld", -[start timeIntervalSinceNow], text(data),
                [error domain], (long)[error code]);
        CHECK([[error domain] isEqualToString: NSURLErrorDomain] && [error code] == NSURLErrorTimedOut,
              @"fails with NSURLErrorTimedOut");
    }
    return TEST_RESULT;
}
