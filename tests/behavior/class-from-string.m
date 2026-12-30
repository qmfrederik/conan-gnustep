/* NSClassFromString returns Nil for unknown names, whatever their characters. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkUnknown(NSString *description, NSString *name)
{
    Class class = Nil;
    BOOL raised = NO;
    @try {
        class = NSClassFromString(name);
        OBSERVE(@"%@: returned %@", description, class);
    } @catch (NSException *exception) {
        raised = YES;
        OBSERVE(@"%@: raised %@", description, [exception name]);
    }
    CHECK(!raised && class == Nil, ([NSString stringWithFormat: @"returns Nil for %@", description]));
}

int
main(void)
{
    @autoreleasepool {
        CHECK(NSClassFromString(@"NSObject") == [NSObject class], @"finds NSObject");
        checkUnknown(@"nil", nil);
        checkUnknown(@"an accented name", @"\u00c9l\u00e9phant");
        checkUnknown(@"a CJK name", @"\u30af\u30e9\u30b9");
        checkUnknown(@"an emoji name", @"\U0001F418");

        unichar characters[] = { 'N', 'S', 'O', 'b', 'j', 'e', 'c', 't', 0, 'x' };
        checkUnknown(@"a name with an embedded NUL", [NSString stringWithCharacters: characters length: 10]);

        /* Last, as it crashes a library which copies the name to the stack. Larger than the main thread's stack. */
        NSString *longName = [@"" stringByPaddingToLength: 16 * 1024 * 1024 withString: @"a" startingAtIndex: 0];
        checkUnknown(@"a very long name", longName);
    }
    return TEST_RESULT;
}
