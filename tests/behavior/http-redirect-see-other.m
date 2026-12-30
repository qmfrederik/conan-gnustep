/* A POST which is answered with 303 See Other is followed with a GET. Run through run-with-server.py. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"
#import "HTTPSupport.h"

int
main(int argc, char **argv)
{
    @autoreleasepool {
        if (argc < 2)
            return 2;
        NSMutableURLRequest *request = requestFor(argv[1], @"/see-other");
        [request setHTTPMethod: @"POST"];
        [request setHTTPBody: [@"a=1" dataUsingEncoding: NSUTF8StringEncoding]];
        NSError *error = nil;
        NSData *data = fetch(request, NULL, &error);
        OBSERVE(@"the server got '%@', error %@", text(data), error);
        CHECK([text(data) isEqualToString: @"GET /target"], @"follows with a GET");
    }
    return TEST_RESULT;
}
