/* NSUndoManager can register a block as an undo action. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

#ifndef __APPLE__
/* Declared here, so that the test builds against a library which does not have the method yet. */
@interface NSUndoManager (Behavior)
- (void) registerUndoWithTarget: (id)target handler: (void (^)(id))handler;
@end
#endif

int
main(void)
{
    @autoreleasepool {
        NSUndoManager *manager = [[[NSUndoManager alloc] init] autorelease];
        NSMutableArray *array = [NSMutableArray array];
        @try {
            [manager setGroupsByEvent: NO];
            [manager beginUndoGrouping];
            [manager registerUndoWithTarget: array handler: ^(id target) { [target addObject: @"undone"]; }];
            [manager endUndoGrouping];
            CHECK([manager canUndo], @"can undo");
            [manager undo];
            CHECK([array isEqual: @[@"undone"]], @"undo runs the block on the target");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"-registerUndoWithTarget:handler: is implemented");
        }
    }
    return TEST_RESULT;
}
