/* NSXMLParser reports what is wrong with a document. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSXMLParser *parser = [[[NSXMLParser alloc] initWithData:
                                [@"<r><a></r>" dataUsingEncoding: NSUTF8StringEncoding]] autorelease];
        BOOL parsed = [parser parse];
        NSError *error = [parser parserError];
        OBSERVE(@"parsed %d, error %@ %ld", parsed, [error domain], (long)[error code]);
        CHECK(!parsed, @"fails for mismatched tags");
        /* 76 is NSXMLParserTagNameMismatchError */
        CHECK([[error domain] isEqualToString: NSXMLParserErrorDomain] && [error code] == 76,
              @"reports a tag name mismatch");
    }
    return TEST_RESULT;
}
