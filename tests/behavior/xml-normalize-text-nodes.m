/* -normalizeAdjacentTextNodesPreservingCDATA: merges adjacent text nodes. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkMerge(NSUInteger count)
{
    NSXMLElement *element = [[[NSXMLElement alloc] initWithName: @"a"] autorelease];
    NSMutableString *expected = [NSMutableString string];
    for (NSUInteger i = 0; i < count; i++) {
        NSString *text = [NSString stringWithFormat: @"%lu", (unsigned long)i];
        [element addChild: [NSXMLNode textWithStringValue: text]];
        [expected appendString: text];
    }

    [element normalizeAdjacentTextNodesPreservingCDATA: NO];
    OBSERVE(@"%lu text nodes: now %lu, with value '%@'",
            (unsigned long)count, (unsigned long)[element childCount], [element stringValue]);
    CHECK([element childCount] == 1 && [[element stringValue] isEqualToString: expected],
          ([NSString stringWithFormat: @"merges %lu adjacent text nodes", (unsigned long)count]));
}

int
main(void)
{
    @autoreleasepool {
        checkMerge(1);
        checkMerge(2);
        checkMerge(3);
    }
    return TEST_RESULT;
}
