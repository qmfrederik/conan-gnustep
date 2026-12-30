/* -[NSScanner scanDouble:] gives the same value as strtod in the C locale. */
#import <Foundation/Foundation.h>
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#import "TestSupport.h"

/* Returns whether scanning consumes the whole string and matches strtod bit for bit. */
static BOOL
matches(const char *text, BOOL report)
{
    NSScanner *scanner = [NSScanner scannerWithString: [NSString stringWithUTF8String: text]];
    double scanned = 0, expected = strtod(text, NULL);
    BOOL result = [scanner scanDouble: &scanned]
        && [scanner scanLocation] == strlen(text)
        && memcmp(&scanned, &expected, sizeof(double)) == 0;
    if (!result && report)
        OBSERVE(@"%s: scanned %.17g up to %lu, strtod gives %.17g",
                text, scanned, (unsigned long)[scanner scanLocation], expected);
    return result;
}

int
main(void)
{
    @autoreleasepool {
        const char *fixed[] = {
            "0.1", "-0.1", "1.7976931348623157e308", "2.2250738585072014e-308", "4.9406564584124654e-324",
            "3.14159265358979323846264338327950288", "123456789012345678901234567890",
            "0.000000000000000000000000000000123456789012345678"
        };
        for (size_t i = 0; i < sizeof(fixed) / sizeof(fixed[0]); i++)
            CHECK(matches(fixed[i], YES), ([NSString stringWithFormat: @"scans %s", fixed[i]]));

        /* Random bit patterns from a fixed seed (xorshift), so that every run and platform uses the same values */
        uint64_t state = 0x9E3779B97F4A7C15ULL;
        int tested = 0, mismatches = 0;
        while (tested < 100000) {
            state ^= state << 13;
            state ^= state >> 7;
            state ^= state << 17;
            double value;
            memcpy(&value, &state, sizeof(value));
            if (!isfinite(value))
                continue;
            char text[64];
            snprintf(text, sizeof(text), "%.17g", value);
            @autoreleasepool {
                if (!matches(text, mismatches < 5))
                    mismatches++;
            }
            tested++;
        }
        OBSERVE(@"%d of %d random doubles differ from strtod", mismatches, tested);
        CHECK(mismatches == 0, @"round-trips random doubles");

        NSScanner *scanner = [NSScanner scannerWithString: @"3,5"];
        /* Cocoa takes an NSLocale; GNUstep declares a dictionary, hence the cast. */
        [scanner setLocale: (id)[[[NSLocale alloc] initWithLocaleIdentifier: @"de_DE"] autorelease]];
        double value = 0;
        BOOL scanned = [scanner scanDouble: &value];
        OBSERVE(@"'3,5' in de_DE: scanned %d, value %.17g", scanned, value);
        CHECK(scanned && value == 3.5, @"uses the decimal separator of the locale");
    }
    return TEST_RESULT;
}
