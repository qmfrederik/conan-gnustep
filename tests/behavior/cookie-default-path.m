/* A cookie set without a Path gets the default path of RFC 6265, section 5.1.4. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkPath(NSString *url, NSString *expected)
{
    NSArray *cookies = [NSHTTPCookie cookiesWithResponseHeaderFields: @{@"Set-Cookie": @"a=b"}
                                                              forURL: [NSURL URLWithString: url]];
    NSString *path = [cookies count] == 1 ? [[cookies objectAtIndex: 0] path] : nil;
    OBSERVE(@"%@: %lu cookie(s), path %@", url, (unsigned long)[cookies count], path);
    CHECK([path isEqualToString: expected],
          ([NSString stringWithFormat: @"the path for %@ is %@", url, expected]));
}

int
main(void)
{
    @autoreleasepool {
        checkPath(@"http://example.com", @"/");
        checkPath(@"http://example.com/", @"/");
        checkPath(@"http://example.com/x", @"/");
        checkPath(@"http://example.com/x/y", @"/x");
    }
    return TEST_RESULT;
}
