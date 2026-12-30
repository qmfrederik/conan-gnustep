/* Relative URLs resolve as in the examples of RFC 3986, section 5.4. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSURL *base = [NSURL URLWithString: @"http://a/b/c/d;p?q"];
        NSString *examples[][2] = {
            { @"g", @"http://a/b/c/g" },
            { @"./g", @"http://a/b/c/g" },
            { @"g/", @"http://a/b/c/g/" },
            { @"/g", @"http://a/g" },
            { @"//g", @"http://g" },
            { @"?y", @"http://a/b/c/d;p?y" },
            { @"#s", @"http://a/b/c/d;p?q#s" },
            { @"../g", @"http://a/b/g" },
            { @"../../g", @"http://a/g" }
        };
        for (size_t i = 0; i < sizeof(examples) / sizeof(examples[0]); i++) {
            NSString *resolved = [[NSURL URLWithString: examples[i][0] relativeToURL: base] absoluteString];
            OBSERVE(@"'%@' resolved to %@", examples[i][0], resolved);
            CHECK([resolved isEqualToString: examples[i][1]],
                  ([NSString stringWithFormat: @"'%@' resolves to %@", examples[i][0], examples[i][1]]));
        }
    }
    return TEST_RESULT;
}
