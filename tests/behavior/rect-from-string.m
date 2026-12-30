/* NSRectFromString also reads numbers without braces, such as a saved window frame. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkRect(NSString *string, double x, double y, double width, double height)
{
    NSRect rect = NSRectFromString(string);
    OBSERVE(@"'%@': %g, %g, %g, %g", string, (double)rect.origin.x, (double)rect.origin.y,
            (double)rect.size.width, (double)rect.size.height);
    CHECK(rect.origin.x == x && rect.origin.y == y && rect.size.width == width && rect.size.height == height,
          ([NSString stringWithFormat: @"reads '%@'", string]));
}

int
main(void)
{
    @autoreleasepool {
        checkRect(@"{{1, 2}, {3, 4}}", 1, 2, 3, 4);
        checkRect(@"1 2 3 4", 1, 2, 3, 4);
        checkRect(@"1 2 3 4 0 0 100 100", 1, 2, 3, 4); /* a saved window frame: the window, then the screen */
    }
    return TEST_RESULT;
}
