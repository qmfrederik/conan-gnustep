/* A new table view lets vertical mouse motion begin a drag. Tables loaded from a nib are not covered yet. */
#import <Cocoa/Cocoa.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];

        NSRect frame = NSMakeRect(0, 0, 200, 100);
        NSTableView *table = [[[NSTableView alloc] initWithFrame: frame] autorelease];
        CHECK([table verticalMotionCanBeginDrag], @"NSTableView: verticalMotionCanBeginDrag is YES");
        NSOutlineView *outline = [[[NSOutlineView alloc] initWithFrame: frame] autorelease];
        CHECK([outline verticalMotionCanBeginDrag], @"NSOutlineView: verticalMotionCanBeginDrag is YES");
    }
    return TEST_RESULT;
}
