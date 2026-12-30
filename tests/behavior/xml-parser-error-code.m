/* NSXMLParser reports what is wrong with a document. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

@interface Delegate : NSObject <NSXMLParserDelegate>
@end
@implementation Delegate
@end

int
main(void)
{
    @autoreleasepool {
        Delegate *delegate = [[[Delegate alloc] init] autorelease];
        for (int i = 0; i < 2; i++) {
            NSString *description = i == 0 ? @"without a delegate" : @"with a delegate";
            NSXMLParser *parser = [[[NSXMLParser alloc] initWithData:
                                    [@"<r><a></r>" dataUsingEncoding: NSUTF8StringEncoding]] autorelease];
            if (i == 1)
                [parser setDelegate: delegate];
            BOOL parsed = [parser parse];
            NSError *error = [parser parserError];
            OBSERVE(@"%@: parsed %d, error %@ %ld", description, parsed, [error domain], (long)[error code]);
            CHECK(!parsed, ([NSString stringWithFormat: @"%@: fails for mismatched tags", description]));
            /* The exact code is only recorded: macOS reported 111 without a delegate. */
            CHECK([[error domain] isEqualToString: NSXMLParserErrorDomain] && [error code] != 0,
                  ([NSString stringWithFormat: @"%@: reports an error code", description]));
        }
    }
    return TEST_RESULT;
}
