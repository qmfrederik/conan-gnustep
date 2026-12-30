/* A string can be enumerated by composed character sequences. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkEnumeration(NSString *description, NSString *string, NSUInteger expected)
{
    NSMutableString *joined = [NSMutableString string];
    __block NSUInteger count = 0;
    NSString *raised = nil;
    @try {
        [string enumerateSubstringsInRange: NSMakeRange(0, [string length])
                                   options: NSStringEnumerationByComposedCharacterSequences
                                usingBlock: ^(NSString *substring, NSRange range, NSRange enclosing, BOOL *stop) {
            [joined appendString: substring];
            count++;
        }];
    } @catch (NSException *exception) {
        raised = [exception name];
    }
    OBSERVE(@"%@: %lu sequence(s), raised %@", description, (unsigned long)count, raised);
    CHECK(raised == nil && count == expected && [joined isEqualToString: string],
          ([NSString stringWithFormat: @"enumerates %@", description]));
}

int
main(void)
{
    @autoreleasepool {
        checkEnumeration(@"an empty string", @"", 0);
        checkEnumeration(@"two letters", @"ab", 2);
        checkEnumeration(@"a letter with a combining accent", @"e\u0301", 1);
        checkEnumeration(@"an emoji between letters", @"a\U0001F418b", 3);
        checkEnumeration(@"a flag", @"\U0001F1E7\U0001F1EA", 1);
    }
    return TEST_RESULT;
}
