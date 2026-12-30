/* The -predicateFormat of a predicate can be parsed again. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSArray *formats = @[@"name BEGINSWITH[cd] \"a\\\"b\"", @"ANY x.y IN {1, 2}"];
        for (NSString *format in formats) {
            @try {
                NSPredicate *predicate = [NSPredicate predicateWithFormat: format];
                NSString *written = [predicate predicateFormat];
                OBSERVE(@"%@ written as %@", format, written);
                NSPredicate *read = [NSPredicate predicateWithFormat: written];
                CHECK([[read predicateFormat] isEqualToString: written],
                      ([NSString stringWithFormat: @"round-trips %@", format]));
            } @catch (NSException *exception) {
                OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
                CHECK(NO, ([NSString stringWithFormat: @"round-trips %@", format]));
            }
        }
    }
    return TEST_RESULT;
}
