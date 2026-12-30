/* Changing case can change the number of characters. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSString *upper = [@"stra\u00dfe \ufb01" uppercaseString];
        OBSERVE(@"uppercase: %@", upper);
        CHECK([upper isEqualToString: @"STRASSE FI"], @"-uppercaseString expands a sharp s and a ligature");

        NSString *lower = [@"\u0130" lowercaseString];
        OBSERVE(@"lowercase of U+0130 has length %lu", (unsigned long)[lower length]);
        CHECK([lower isEqualToString: @"i\u0307"], @"-lowercaseString of a dotted capital I keeps the dot");
    }
    return TEST_RESULT;
}
