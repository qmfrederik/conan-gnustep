/* NSFileManager reports failures with Cocoa error codes. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkError(NSString *description, BOOL failed, NSError *error, NSInteger code)
{
    OBSERVE(@"%@: failed %d, error %@ %ld", description, failed, [error domain], (long)[error code]);
    CHECK(failed && [[error domain] isEqualToString: NSCocoaErrorDomain] && [error code] == code,
          ([NSString stringWithFormat: @"%@: NSCocoaErrorDomain %ld", description, (long)code]));
}

int
main(void)
{
    @autoreleasepool {
        NSFileManager *manager = [NSFileManager defaultManager];
        NSString *missing = @"/no/such/file";
        NSString *target = [NSTemporaryDirectory() stringByAppendingPathComponent:
                            [[NSProcessInfo processInfo] globallyUniqueString]];
        NSError *error;
        BOOL failed;

        error = nil;
        failed = ![manager removeItemAtPath: missing error: &error];
        checkError(@"removing a missing file", failed, error, NSFileNoSuchFileError);
        error = nil;
        failed = [manager contentsOfDirectoryAtPath: missing error: &error] == nil;
        checkError(@"listing a missing directory", failed, error, NSFileReadNoSuchFileError);
        error = nil;
        failed = ![manager moveItemAtPath: missing toPath: target error: &error];
        checkError(@"moving a missing file", failed, error, NSFileNoSuchFileError);
        error = nil;
        failed = [manager attributesOfItemAtPath: missing error: &error] == nil;
        checkError(@"attributes of a missing file", failed, error, NSFileReadNoSuchFileError);
        error = nil;
        failed = ![manager createDirectoryAtPath: NSTemporaryDirectory() withIntermediateDirectories: NO
                                      attributes: nil error: &error];
        checkError(@"creating an existing directory", failed, error, NSFileWriteFileExistsError);
    }
    return TEST_RESULT;
}
