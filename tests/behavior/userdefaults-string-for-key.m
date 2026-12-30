/* -[NSUserDefaults stringForKey:] returns numbers as strings. Run with: -BehaviorArgument 42 */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

static void
checkString(NSString *name, id value, NSString *expected)
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSString *key = @"BehaviorValue";

    [defaults setObject: value forKey: key];
    NSString *string = [defaults stringForKey: key];
    OBSERVE(@"%@: -stringForKey: returned %@", name, string);
    CHECK(string == expected || [string isEqualToString: expected],
          ([NSString stringWithFormat: @"-stringForKey: for %@", name]));
    [defaults removeObjectForKey: key];
}

int
main(void)
{
    @autoreleasepool {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];

        checkString(@"a string", @"text", @"text");
        checkString(@"an integer", [NSNumber numberWithInt: 42], @"42");
        checkString(@"a double", [NSNumber numberWithDouble: 1.5], @"1.5");
        checkString(@"YES", [NSNumber numberWithBool: YES], @"1");
        checkString(@"NO", [NSNumber numberWithBool: NO], @"0");
        checkString(@"an array", @[@"a"], nil);
        checkString(@"data", [@"a" dataUsingEncoding: NSUTF8StringEncoding], nil);

        NSString *argument = [defaults stringForKey: @"BehaviorArgument"];
        OBSERVE(@"command line argument: -stringForKey: returned %@", argument);
        CHECK([argument isEqualToString: @"42"], @"-stringForKey: for a value given on the command line");

        /* Recorded only: what -stringArrayForKey: does with numbers is not yet known. */
        [defaults setObject: @[@1, @2] forKey: @"BehaviorArray"];
        OBSERVE(@"an array of numbers: -stringArrayForKey: returned %@",
                [defaults stringArrayForKey: @"BehaviorArray"]);
        [defaults removeObjectForKey: @"BehaviorArray"];
    }
    return TEST_RESULT;
}
