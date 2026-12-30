/* NSJSONSerialization keeps the value of large numbers. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static NSString *
serialize(id object)
{
    NSData *data = [NSJSONSerialization dataWithJSONObject: object options: 0 error: NULL];
    return [[[NSString alloc] initWithData: data encoding: NSUTF8StringEncoding] autorelease];
}

static void
checkRoundTrip(NSString *json)
{
    id object = [NSJSONSerialization JSONObjectWithData: [json dataUsingEncoding: NSUTF8StringEncoding]
                                                options: 0 error: NULL];
    NSString *written = object != nil ? serialize(object) : nil;
    OBSERVE(@"%@ read and written again: %@", json, written);
    CHECK([written isEqualToString: json], ([NSString stringWithFormat: @"round-trips %@", json]));
}

int
main(void)
{
    @autoreleasepool {
        checkRoundTrip(@"[9223372036854775807]");
        checkRoundTrip(@"[9223372036854775808]");
        checkRoundTrip(@"[18446744073709551615]");

        NSString *written = serialize(@[[NSDecimalNumber decimalNumberWithString: @"12345678901234567890.12345"]]);
        OBSERVE(@"decimal number written as %@", written);
        CHECK([written isEqualToString: @"[12345678901234567890.12345]"],
              @"writes all digits of a decimal number");
    }
    return TEST_RESULT;
}
