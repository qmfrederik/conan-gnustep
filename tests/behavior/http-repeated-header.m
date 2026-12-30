/* The values of a repeated response header are joined. Run through run-with-server.py. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"
#import "HTTPSupport.h"

int
main(int argc, char **argv)
{
    @autoreleasepool {
        if (argc < 2)
            return 2;
        NSHTTPURLResponse *response = nil;
        NSError *error = nil;
        fetch(requestFor(argv[1], @"/repeated"), &response, &error);
        NSString *value = [[response allHeaderFields] objectForKey: @"X-Behavior"];
        OBSERVE(@"X-Behavior: %@, error %@", value, error);
        CHECK([value isEqualToString: @"1, 2"], @"joins the values with a comma");
    }
    return TEST_RESULT;
}
