/* -removeObjectsAtIndexes: copes with index sets which are far larger than the stack. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

/* The indices must not fit on the thread's stack at sizeof(NSUInteger) each. Much larger counts take too long to remove
 * alternating objects on macOS. */
#define COUNT 100000
#define STACK_SIZE (128 * 1024)

static NSMutableArray *
numbers(NSUInteger count)
{
    NSMutableArray *array = [NSMutableArray arrayWithCapacity: count];
    for (NSUInteger i = 0; i < count; i++)
        [array addObject: [NSNumber numberWithUnsignedInteger: i]];
    return array;
}

@interface Worker : NSObject
{
@public
    NSConditionLock *done;
}
- (void) run: (id)unused;
@end

@implementation Worker
- (void) run: (id)unused
{
    @autoreleasepool {
        [done lock];

        NSMutableArray *array = numbers(COUNT);
        [array removeObjectsAtIndexes: [NSIndexSet indexSetWithIndexesInRange: NSMakeRange(0, COUNT)]];
        CHECK([array count] == 0, @"removes every object of a large array");

        array = numbers(COUNT);
        NSMutableIndexSet *even = [NSMutableIndexSet indexSet];
        for (NSUInteger i = 0; i < COUNT; i += 2)
            [even addIndex: i];
        [array removeObjectsAtIndexes: even];
        BOOL oddRemain = [array count] == COUNT / 2;
        for (NSUInteger i = 0; oddRemain && i < [array count]; i++)
            oddRemain = [[array objectAtIndex: i] unsignedIntegerValue] == 2 * i + 1;
        CHECK(oddRemain, @"removes every other object of a large array");

        [done unlockWithCondition: 1];
    }
}
@end

int
main(void)
{
    @autoreleasepool {
        NSMutableArray *array = numbers(3);
        [array removeObjectsAtIndexes: [NSIndexSet indexSet]];
        CHECK([array count] == 3, @"an empty index set removes nothing");

        NSString *raised = nil;
        @try {
            [array removeObjectsAtIndexes: [NSIndexSet indexSetWithIndex: 3]];
        } @catch (NSException *exception) {
            raised = [exception name];
        }
        OBSERVE(@"an out of range index raised %@", raised);
        CHECK([raised isEqualToString: NSRangeException], @"an out of range index raises NSRangeException");

        Worker *worker = [[Worker alloc] init];
        worker->done = [[NSConditionLock alloc] initWithCondition: 0];
        NSThread *thread = [[NSThread alloc] initWithTarget: worker selector: @selector(run:) object: nil];
        [thread setStackSize: STACK_SIZE];
        [thread start];
        /* A stack overflow crashes the process; a thread which dies otherwise runs into the CTest timeout. */
        [worker->done lockWhenCondition: 1];
        [worker->done unlock];
    }
    return TEST_RESULT;
}
