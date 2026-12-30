/* NSCalendar finds the next date with a given component. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

#ifndef __APPLE__
/* Declared here, so that the test builds against a library which does not have the method yet. */
@interface NSCalendar (Behavior)
- (NSDate *) nextDateAfterDate: (NSDate *)date matchingUnit: (NSCalendarUnit)unit value: (NSInteger)value
                        options: (NSUInteger)options;
@end
#endif

int
main(void)
{
    @autoreleasepool {
        NSCalendar *calendar = [[[NSCalendar alloc] initWithCalendarIdentifier: NSCalendarIdentifierGregorian]
                                autorelease];
        [calendar setTimeZone: [NSTimeZone timeZoneForSecondsFromGMT: 0]];
        @try {
            NSDate *next = [calendar nextDateAfterDate: [NSDate dateWithTimeIntervalSince1970: 0]
                                          matchingUnit: NSCalendarUnitHour value: 5 options: NSCalendarMatchNextTime];
            OBSERVE(@"next date: %@", next);
            CHECK([next timeIntervalSince1970] == 5 * 3600, @"finds 05:00 on the same day");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"-nextDateAfterDate:matchingUnit:value:options: is implemented");
        }
    }
    return TEST_RESULT;
}
