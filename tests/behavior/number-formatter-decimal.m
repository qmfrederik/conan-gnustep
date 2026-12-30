/* The decimal style of NSNumberFormatter keeps up to three fraction digits. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSNumberFormatter *formatter = [[[NSNumberFormatter alloc] init] autorelease];
        [formatter setLocale: [[[NSLocale alloc] initWithLocaleIdentifier: @"en_US"] autorelease]];
        [formatter setNumberStyle: NSNumberFormatterDecimalStyle];
        OBSERVE(@"maximumFractionDigits: %lu", (unsigned long)[formatter maximumFractionDigits]);

        NSString *string = [formatter stringFromNumber: [NSNumber numberWithDouble: 1.5]];
        OBSERVE(@"1.5: %@", string);
        CHECK([string isEqualToString: @"1.5"], @"formats 1.5");
        string = [formatter stringFromNumber: [NSNumber numberWithDouble: 1234567.8915]];
        OBSERVE(@"1234567.8915: %@", string);
        CHECK([string isEqualToString: @"1,234,567.892"], @"formats 1234567.8915");
    }
    return TEST_RESULT;
}
