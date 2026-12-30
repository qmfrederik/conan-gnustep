/* Property lists keep integers above the signed 64 bit maximum. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        unsigned long long values[] = { 9223372036854775808ULL, 18446744073709551615ULL };
        NSPropertyListFormat formats[] = { NSPropertyListBinaryFormat_v1_0, NSPropertyListXMLFormat_v1_0 };

        for (int f = 0; f < 2; f++) {
            NSString *format = f == 0 ? @"binary" : @"XML";
            for (int v = 0; v < 2; v++) {
                NSArray *array = @[[NSNumber numberWithUnsignedLongLong: values[v]]];
                NSData *data = [NSPropertyListSerialization dataWithPropertyList: array format: formats[f]
                                                                         options: 0 error: NULL];
                NSArray *read = data == nil ? nil : [NSPropertyListSerialization propertyListWithData: data
                    options: 0 format: NULL error: NULL];
                NSNumber *number = [read lastObject];
                OBSERVE(@"%@ format: %llu read back as %@", format, values[v], number);
                CHECK(number != nil && [number isEqual: [array lastObject]],
                      ([NSString stringWithFormat: @"%@ format keeps %llu", format, values[v]]));
            }
        }
    }
    return TEST_RESULT;
}
