/* NSByteCountFormatter shows fractions of megabytes and gigabytes. Run in an English locale. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkCount(long long count, NSString *expected)
{
    NSString *string = [NSByteCountFormatter stringFromByteCount: count
                                                      countStyle: NSByteCountFormatterCountStyleFile];
    OBSERVE(@"%lld bytes: '%@'", count, string);
    /* A no-break space is as good as a space. */
    string = [string stringByReplacingOccurrencesOfString: @"\u00a0" withString: @" "];
    CHECK([string isEqualToString: expected],
          ([NSString stringWithFormat: @"formats %lld bytes as %@", count, expected]));
}

int
main(void)
{
    @autoreleasepool {
        checkCount(1000, @"1 KB");
        checkCount(1500000, @"1.5 MB");
        checkCount(2400000000LL, @"2.4 GB");
    }
    return TEST_RESULT;
}
