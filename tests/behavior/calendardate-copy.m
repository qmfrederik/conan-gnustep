/* A copy of an NSCalendarDate doesn't change when the original is changed. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

@interface CustomDate : NSCalendarDate
@end
@implementation CustomDate
@end

static void
checkCopy(Class class)
{
    NSCalendarDate *original = [[[class alloc] initWithYear: 2000 month: 1 day: 2 hour: 3 minute: 4 second: 5
                                                  timeZone: [NSTimeZone timeZoneForSecondsFromGMT: 0]] autorelease];
    [original setCalendarFormat: @"%Y"];
    NSCalendarDate *copy = [[original copy] autorelease];
    OBSERVE(@"%@: the copy is %@ object", NSStringFromClass(class), copy == original ? @"the same" : @"another");

    [original setCalendarFormat: @"%d"];
    [original setTimeZone: [NSTimeZone timeZoneForSecondsFromGMT: 3600]];
    OBSERVE(@"%@: the copy now has format %@ and offset %ld", NSStringFromClass(class),
            [copy calendarFormat], (long)[[copy timeZone] secondsFromGMT]);
    CHECK([[copy calendarFormat] isEqualToString: @"%Y"],
          ([NSString stringWithFormat: @"%@: the copy keeps its calendar format", NSStringFromClass(class)]));
    CHECK([[copy timeZone] secondsFromGMT] == 0,
          ([NSString stringWithFormat: @"%@: the copy keeps its time zone", NSStringFromClass(class)]));
}

int
main(void)
{
    @autoreleasepool {
        checkCopy([NSCalendarDate class]);
        checkCopy([CustomDate class]);
    }
    return TEST_RESULT;
}
