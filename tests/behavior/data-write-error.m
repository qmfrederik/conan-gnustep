/* -[NSData writeToFile:options:error:] sets the error when it fails. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkFailure(NSString *name, NSString *path, NSInteger expectedCode)
{
    NSData *data = [@"data" dataUsingEncoding: NSUTF8StringEncoding];
    NSUInteger options[] = { 0, NSDataWritingAtomic };

    for (int i = 0; i < 2; i++) {
        NSString *description = [NSString stringWithFormat: @"%@%@", name, i == 1 ? @", atomically" : @""];
        NSError *error = nil;
        BOOL written = [data writeToFile: path options: options[i] error: &error];
        OBSERVE(@"%@: returned %d, error %@ %ld", description, written, [error domain], (long)[error code]);
        CHECK(!written, ([NSString stringWithFormat: @"%@: returns NO", description]));
        CHECK([[error domain] isEqualToString: NSCocoaErrorDomain],
              ([NSString stringWithFormat: @"%@: sets an NSCocoaErrorDomain error", description]));
        if (expectedCode != 0)
            CHECK([error code] == expectedCode,
                  ([NSString stringWithFormat: @"%@: error code %ld", description, (long)expectedCode]));
    }
}

int
main(void)
{
    @autoreleasepool {
        NSFileManager *manager = [NSFileManager defaultManager];
        NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:
                          [[NSProcessInfo processInfo] globallyUniqueString]];
        NSString *directory = [root stringByAppendingPathComponent: @"directory"];
        [manager createDirectoryAtPath: directory withIntermediateDirectories: YES attributes: nil error: NULL];

        /* The other codes are only recorded, until macOS has shown what they are. */
        checkFailure(@"missing directory", [root stringByAppendingPathComponent: @"missing/file"],
                     NSFileNoSuchFileError);
        checkFailure(@"onto a directory", directory, 0);

#ifndef _WIN32
        NSDictionary *readOnly = @{NSFilePosixPermissions: [NSNumber numberWithShort: 0500]};
        NSDictionary *writable = @{NSFilePosixPermissions: [NSNumber numberWithShort: 0700]};
        [manager setAttributes: readOnly ofItemAtPath: directory error: NULL];
        checkFailure(@"read-only directory", [directory stringByAppendingPathComponent: @"file"], 0);
        [manager setAttributes: writable ofItemAtPath: directory error: NULL];
#endif

        [manager removeItemAtPath: root error: NULL];
    }
    return TEST_RESULT;
}
