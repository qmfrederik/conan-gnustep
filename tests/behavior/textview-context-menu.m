/* A right click on an NSTextView asks the view for its context menu. */
#import <Cocoa/Cocoa.h>
#import "TestSupport.h"

@interface RecordingTextView : NSTextView
{
@public
    int menuRequests;
}
@end

@implementation RecordingTextView
- (NSMenu *) menuForEvent: (NSEvent *)event
{
    menuRequests++;
    return nil; /* so that no menu opens, which would block the test */
}
@end

static NSEvent *
rightMouseDown(NSWindow *window)
{
    return [NSEvent mouseEventWithType: NSEventTypeRightMouseDown
                              location: NSMakePoint(20, 180)
                         modifierFlags: 0
                             timestamp: 0
                          windowNumber: [window windowNumber]
                               context: nil
                           eventNumber: 0
                            clickCount: 1
                              pressure: 1];
}

int
main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];

        NSRect frame = NSMakeRect(0, 0, 300, 200);
        NSWindow *window = [[NSWindow alloc] initWithContentRect: frame
                                                       styleMask: NSWindowStyleMaskTitled
                                                         backing: NSBackingStoreBuffered
                                                           defer: NO];
        RecordingTextView *recording = [[RecordingTextView alloc] initWithFrame: frame];
        [recording setString: @"Hello, world"];
        [recording setSelectable: YES];
        [[window contentView] addSubview: recording];
        [window orderFront: nil];

        NSTextView *plain = [[NSTextView alloc] initWithFrame: frame];
        NSMenu *menu = [[NSMenu alloc] initWithTitle: @"Custom"];
        [menu addItemWithTitle: @"Custom item" action: NULL keyEquivalent: @""];
        [plain setMenu: menu];
        [[window contentView] addSubview: plain];
        NSMenu *returned = [plain menuForEvent: rightMouseDown(window)];
        OBSERVE(@"-menuForEvent: returned the menu '%@' with %ld items",
                [returned title], (long)[returned numberOfItems]);
        for (NSMenuItem *item in [returned itemArray])
            OBSERVE(@"  item '%@', action %@", [item title], NSStringFromSelector([item action]));
        OBSERVE(@"-menu is %@the menu given to -setMenu:", [plain menu] == menu ? @"" : @"not ");
        /* Cocoa returns another menu object with the same items, so compare the items rather than the menus. */
        CHECK([[[returned itemArray] valueForKey: @"title"] isEqual: [[menu itemArray] valueForKey: @"title"]],
              @"-menuForEvent: returns the items of the menu given to -setMenu:");

        /* Last, because a library which ignores -menuForEvent: may open its own menu and block here. */
        [recording rightMouseDown: rightMouseDown(window)];
        OBSERVE(@"-menuForEvent: was called %d time(s)", recording->menuRequests);
        CHECK(recording->menuRequests > 0, @"-rightMouseDown: calls -menuForEvent:");
    }
    return TEST_RESULT;
}
