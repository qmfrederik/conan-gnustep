/* -[NSFileManager destinationOfSymbolicLinkAtPath:error:] returns the target of a link. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

#ifndef __APPLE__
/* Declared here, so that the test builds against a library which doesn't have the method yet. */
@interface NSFileManager (Behavior)
- (NSString *) destinationOfSymbolicLinkAtPath: (NSString *)path error: (NSError **)error;
@end
#endif

int
main(void)
{
    @autoreleasepool {
        NSFileManager *manager = [NSFileManager defaultManager];
        NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:
                          [[NSProcessInfo processInfo] globallyUniqueString]];
        NSString *link = [root stringByAppendingPathComponent: @"link"];
        NSString *file = [root stringByAppendingPathComponent: @"file"];
        [manager createDirectoryAtPath: root withIntermediateDirectories: YES attributes: nil error: NULL];
        [manager createFileAtPath: file contents: [NSData data] attributes: nil];
        CHECK([manager createSymbolicLinkAtPath: link withDestinationPath: @"missing-target" error: NULL],
              @"creates a link");

        @try {
            NSError *error = nil;
            NSString *destination = [manager destinationOfSymbolicLinkAtPath: link error: &error];
            OBSERVE(@"link: %@", destination);
            CHECK([destination isEqualToString: @"missing-target"], @"returns the target as stored in the link");

            error = nil;
            destination = [manager destinationOfSymbolicLinkAtPath: file error: &error];
            OBSERVE(@"not a link: %@, error %@ %ld", destination, [error domain], (long)[error code]);
            CHECK(destination == nil && error != nil, @"returns nil and an error for a file which is not a link");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"-destinationOfSymbolicLinkAtPath:error: is implemented");
        }

        [manager removeItemAtPath: root error: NULL];
    }
    return TEST_RESULT;
}
