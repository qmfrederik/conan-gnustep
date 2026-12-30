/* A document which refers to an entity declared in its DTD can be traversed. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

int
main(void)
{
    @autoreleasepool {
        NSError *error = nil;
        NSXMLDocument *document = [[[NSXMLDocument alloc]
            initWithXMLString: @"<!DOCTYPE a [<!ENTITY e \"value\">]><a>&e;</a>" options: 0 error: &error] autorelease];
        CHECK(document != nil, @"parses the document");

        NSString *raised = nil;
        @try {
            for (NSXMLNode *node = document; node != nil; node = [node nextNode])
                OBSERVE(@"node of kind %lu, name %@", (unsigned long)[node kind], [node name]);
            OBSERVE(@"root element: %@", [[document rootElement] XMLString]);
            CHECK([[[document rootElement] stringValue] isEqualToString: @"value"],
                  @"the value of the root element is that of the entity");
        } @catch (NSException *exception) {
            raised = [exception reason];
            OBSERVE(@"raised: %@", raised);
        }
        CHECK(raised == nil, @"traverses the document without raising");
    }
    return TEST_RESULT;
}
