/* -[NSXMLDocument validateAndReturnError:] sets the error when a document is invalid. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static BOOL
validate(NSString *description, NSString *xml, NSError **error)
{
    NSXMLDocument *document = [[[NSXMLDocument alloc] initWithXMLString: xml options: 0 error: NULL] autorelease];
    *error = nil;
    BOOL valid = [document validateAndReturnError: error];
    OBSERVE(@"%@: returned %d, error %@ %ld", description, valid, [*error domain], (long)[*error code]);
    return valid;
}

int
main(void)
{
    @autoreleasepool {
        NSError *error;

        CHECK(validate(@"valid per its DTD", @"<!DOCTYPE a [<!ELEMENT a EMPTY>]><a/>", &error),
              @"returns YES for a valid document");
        BOOL valid = validate(@"invalid per its DTD", @"<!DOCTYPE a [<!ELEMENT a EMPTY>]><a>text</a>", &error);
        CHECK(!valid, @"returns NO for an invalid document");
        CHECK(error != nil, @"sets the error for an invalid document");

        /* Recorded only: what Cocoa does without a DTD is not yet known. */
        validate(@"without a DTD", @"<a/>", &error);
    }
    return TEST_RESULT;
}
