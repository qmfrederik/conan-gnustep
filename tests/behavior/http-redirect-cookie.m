/* A cookie set by a redirect is sent with the redirected request. Run through run-with-server.py. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"
#import "HTTPSupport.h"

int
main(int argc, char **argv)
{
    @autoreleasepool {
        if (argc < 2)
            return 2;
        /* The shared storage outlives the process, so remove the cookie of an earlier run. */
        NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
        for (NSHTTPCookie *cookie in [NSArray arrayWithArray: [storage cookies]])
            if ([[cookie name] isEqualToString: @"behavior"])
                [storage deleteCookie: cookie];

        NSError *error = nil;
        NSData *data = fetch(requestFor(argv[1], @"/set-cookie"), NULL, &error);
        OBSERVE(@"the server got the cookie '%@', error %@", text(data), error);
        CHECK([text(data) isEqualToString: @"behavior=1"], @"sends the cookie");
    }
    return TEST_RESULT;
}
