/* Methods cope with inputs which are larger than the stack. Run with: selector, protocol, path, template or host.
 * Each runs in its own process, as a failure is a crash. */
#import <Foundation/Foundation.h>
#include <string.h>
#import "TestSupport.h"

#define LENGTH (16 * 1024 * 1024)

int
main(int argc, char **argv)
{
    @autoreleasepool {
        const char *what = argc > 1 ? argv[1] : "";
        NSString *name = [@"" stringByPaddingToLength: LENGTH withString: @"a" startingAtIndex: 0];

        if (strcmp(what, "selector") == 0) {
            SEL selector = NSSelectorFromString(name);
            CHECK([NSStringFromSelector(selector) length] == LENGTH, @"NSSelectorFromString with a very long name");
        } else if (strcmp(what, "protocol") == 0) {
            CHECK(NSProtocolFromString(name) == nil, @"NSProtocolFromString with a very long name");
        } else if (strcmp(what, "path") == 0) {
            NSString *path = [@"/x" stringByAppendingPathComponent: name];
            CHECK([path length] == LENGTH + 3, @"-stringByAppendingPathComponent: with a very long component");
        } else if (strcmp(what, "template") == 0) {
            NSRegularExpression *expression = [NSRegularExpression regularExpressionWithPattern: @"x"
                                                                                        options: 0 error: NULL];
            NSString *result = [expression stringByReplacingMatchesInString: @"x" options: 0
                                                                      range: NSMakeRange(0, 1) withTemplate: name];
            CHECK([result length] == LENGTH, @"regular expression replacement with a very long template");
        } else if (strcmp(what, "host") == 0) {
            NSURL *url = [NSURL URLWithString: [NSString stringWithFormat: @"http://%@/", name]];
            /* Whether such a URL is accepted is only recorded; the check is that asking doesn't crash. */
            OBSERVE(@"URL %@, host of length %lu", url != nil ? @"created" : @"rejected",
                    (unsigned long)[[url host] length]);
            CHECK(YES, @"a URL with a very long host");
        } else {
            CHECK(NO, @"a known argument");
        }
    }
    return TEST_RESULT;
}
