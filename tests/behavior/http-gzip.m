/* A gzip-encoded response body is decompressed. Run through run-with-server.py. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"
#import "HTTPSupport.h"

int
main(int argc, char **argv)
{
    @autoreleasepool {
        if (argc < 2)
            return 2;
        NSError *error = nil;
        NSData *data = fetch(requestFor(argv[1], @"/gzip"), NULL, &error);
        OBSERVE(@"NSURLSession: %@, error %@", data, error);
        CHECK([text(data) isEqualToString: @"hello"], @"NSURLSession returns the decompressed body");

        NSURLResponse *response = nil;
        data = [NSURLConnection sendSynchronousRequest: requestFor(argv[1], @"/gzip")
                                     returningResponse: &response error: &error];
        OBSERVE(@"NSURLConnection: %@", data);
        CHECK([text(data) isEqualToString: @"hello"], @"NSURLConnection returns the decompressed body");
    }
    return TEST_RESULT;
}
