/* The ordinality of a day in its year starts at 1. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSCalendar *calendar = [[[NSCalendar alloc] initWithCalendarIdentifier: NSCalendarIdentifierGregorian]
                                autorelease];
        [calendar setTimeZone: [NSTimeZone timeZoneForSecondsFromGMT: 0]];
        struct { NSTimeInterval time; NSUInteger day; } cases[] = { {0, 1}, {31 * 86400, 32}, {364 * 86400, 365} };
        for (int i = 0; i < 3; i++) {
            NSUInteger day = [calendar ordinalityOfUnit: NSCalendarUnitDay inUnit: NSCalendarUnitYear
                                                forDate: [NSDate dateWithTimeIntervalSince1970: cases[i].time]];
            OBSERVE(@"expected day %lu, got %lu", (unsigned long)cases[i].day, (unsigned long)day);
            CHECK(day == cases[i].day,
                  ([NSString stringWithFormat: @"day %lu of 1970", (unsigned long)cases[i].day]));
        }
    }
    return TEST_RESULT;
}
