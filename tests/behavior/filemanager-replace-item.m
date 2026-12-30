/* NSFileManager can replace one file with another. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

#ifndef __APPLE__
/* Declared here, so that the test builds against a library which does not have the method yet. */
@interface NSFileManager (Behavior)
- (BOOL) replaceItemAtURL: (NSURL *)original withItemAtURL: (NSURL *)replacement
           backupItemName: (NSString *)backup options: (NSUInteger)options
         resultingItemURL: (NSURL **)result error: (NSError **)error;
@end
#endif

int
main(void)
{
    @autoreleasepool {
        NSFileManager *manager = [NSFileManager defaultManager];
        NSString *root = [NSTemporaryDirectory() stringByAppendingPathComponent:
                          [[NSProcessInfo processInfo] globallyUniqueString]];
        NSString *original = [root stringByAppendingPathComponent: @"original"];
        NSString *replacement = [root stringByAppendingPathComponent: @"replacement"];
        [manager createDirectoryAtPath: root withIntermediateDirectories: YES attributes: nil error: NULL];
        [@"old" writeToFile: original atomically: NO encoding: NSUTF8StringEncoding error: NULL];
        [@"new" writeToFile: replacement atomically: NO encoding: NSUTF8StringEncoding error: NULL];
        @try {
            NSError *error = nil;
            BOOL replaced = [manager replaceItemAtURL: [NSURL fileURLWithPath: original]
                                        withItemAtURL: [NSURL fileURLWithPath: replacement]
                                       backupItemName: nil options: 0 resultingItemURL: NULL error: &error];
            OBSERVE(@"returned %d, error %@", replaced, error);
            NSString *content = [NSString stringWithContentsOfFile: original
                                                          encoding: NSUTF8StringEncoding error: NULL];
            CHECK(replaced && [content isEqualToString: @"new"], @"the original has the new content");
            CHECK(![manager fileExistsAtPath: replacement], @"the replacement file is gone");
        } @catch (NSException *exception) {
            OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
            CHECK(NO, @"-replaceItemAtURL:... is implemented");
        }
        [manager removeItemAtPath: root error: NULL];
    }
    return TEST_RESULT;
}
