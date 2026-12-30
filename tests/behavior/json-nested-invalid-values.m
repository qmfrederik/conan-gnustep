/* NSJSONSerialization rejects invalid values at any depth. */
#import <Foundation/Foundation.h>
#include <math.h>
#import "TestSupport.h"

static void
checkInvalid(NSString *name, id object)
{
    CHECK(![NSJSONSerialization isValidJSONObject: object],
          ([NSString stringWithFormat: @"+isValidJSONObject: is NO for %@", name]));

    NSData *data = nil;
    NSError *error = nil;
    NSString *outcome;
    @try {
        data = [NSJSONSerialization dataWithJSONObject: object options: 0 error: &error];
        outcome = data != nil ? @"returned data" : [NSString stringWithFormat: @"returned nil, error %@", error];
    } @catch (NSException *exception) {
        outcome = [NSString stringWithFormat: @"raised %@", [exception name]];
    }
    OBSERVE(@"+dataWithJSONObject: %@", outcome);
    CHECK(data == nil, ([NSString stringWithFormat: @"+dataWithJSONObject: produces no data for %@", name]));
}

static NSString *
serialize(id object)
{
    NSData *data = [NSJSONSerialization dataWithJSONObject: object options: 0 error: NULL];
    return [[[NSString alloc] initWithData: data encoding: NSUTF8StringEncoding] autorelease];
}

int
main(void)
{
    @autoreleasepool {
        id invalid = [NSValue valueWithPointer: NULL];
        id badKey = [NSDictionary dictionaryWithObject: @"value" forKey: [NSNumber numberWithInt: 1]];

        CHECK([NSJSONSerialization isValidJSONObject: (@[@{@"a": @[@1, @"two"]}])],
              @"+isValidJSONObject: is YES for a valid nested object");

        checkInvalid(@"an invalid value in an array", @[invalid]);
        checkInvalid(@"an invalid value in a dictionary", @{@"a": invalid});
        checkInvalid(@"an invalid value two levels deep", (@[@{@"a": @[invalid]}]));
        checkInvalid(@"a non-string key in a nested dictionary", @[badKey]);
        checkInvalid(@"a nested NaN", @[[NSNumber numberWithDouble: NAN]]);
        checkInvalid(@"a nested infinity", @{@"a": [NSNumber numberWithDouble: INFINITY]});

        BOOL yes = YES, no = NO;
        NSString *booleans = serialize(@[@(yes), @(no)]);
        OBSERVE(@"boxed BOOL variables serialize as %@", booleans);
        CHECK([booleans isEqualToString: @"[true,false]"], @"boxed BOOL variables serialize as true and false");
    }
    return TEST_RESULT;
}
