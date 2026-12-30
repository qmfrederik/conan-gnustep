/* Reading a string from a missing file sets the error. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkError(NSString *description, NSString *string, NSError *error)
{
    OBSERVE(@"%@: returned %@, error %@ %ld", description, string, [error domain], (long)[error code]);
    CHECK(string == nil && [[error domain] isEqualToString: NSCocoaErrorDomain]
          && [error code] == NSFileReadNoSuchFileError, description);
}

int
main(void)
{
    @autoreleasepool {
        NSString *path = @"/no/such/file";
        NSError *error = nil;
        NSString *string = [NSString stringWithContentsOfFile: path encoding: NSUTF8StringEncoding error: &error];
        checkError(@"+stringWithContentsOfFile:encoding:error:", string, error);

        NSStringEncoding encoding;
        error = nil;
        string = [NSString stringWithContentsOfFile: path usedEncoding: &encoding error: &error];
        checkError(@"+stringWithContentsOfFile:usedEncoding:error:", string, error);
    }
    return TEST_RESULT;
}
