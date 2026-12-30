/* for...in works on NSDictionary subclasses which implement only the primitive methods. */
#import <Foundation/Foundation.h>
#import "TestSupport.h"

@interface WrappingDictionary : NSDictionary
{
    NSDictionary *backing;
}
- (id) initWithBacking: (NSDictionary *)dictionary;
@end

@implementation WrappingDictionary
- (id) initWithBacking: (NSDictionary *)dictionary
{
    if ((self = [super init]) != nil)
        backing = [dictionary retain];
    return self;
}
- (NSUInteger) count { return [backing count]; }
- (id) objectForKey: (id)key { return [backing objectForKey: key]; }
- (NSEnumerator *) keyEnumerator { return [backing keyEnumerator]; }
@end

@interface WrappingMutableDictionary : NSMutableDictionary
{
    NSMutableDictionary *backing;
}
- (id) initWithBacking: (NSDictionary *)dictionary;
@end

@implementation WrappingMutableDictionary
- (id) initWithBacking: (NSDictionary *)dictionary
{
    if ((self = [super init]) != nil)
        backing = [dictionary mutableCopy];
    return self;
}
- (NSUInteger) count { return [backing count]; }
- (id) objectForKey: (id)key { return [backing objectForKey: key]; }
- (NSEnumerator *) keyEnumerator { return [backing keyEnumerator]; }
- (void) setObject: (id)object forKey: (id)key { [backing setObject: object forKey: key]; }
- (void) removeObjectForKey: (id)key { [backing removeObjectForKey: key]; }
@end

static void
checkEnumeration(Class class, NSUInteger count)
{
    NSMutableDictionary *plain = [NSMutableDictionary dictionary];
    for (NSUInteger i = 0; i < count; i++)
        [plain setObject: @"value" forKey: [NSNumber numberWithUnsignedInteger: i]];

    id wrapper = [[[class alloc] initWithBacking: plain] autorelease];
    NSCountedSet *seen = [NSCountedSet set];
    NSUInteger total = 0;
    @try {
        for (id key in wrapper) {
            [seen addObject: key];
            total++;
        }
    } @catch (NSException *exception) {
        OBSERVE(@"raised %@: %@", [exception name], [exception reason]);
    }
    CHECK(total == count && [seen isEqualToSet: [NSSet setWithArray: [plain allKeys]]],
          ([NSString stringWithFormat: @"%@ with %lu keys enumerates each key once",
            NSStringFromClass(class), (unsigned long)count]));
}

int
main(void)
{
    @autoreleasepool {
        Class classes[] = { [WrappingDictionary class], [WrappingMutableDictionary class] };
        for (int i = 0; i < 2; i++) {
            checkEnumeration(classes[i], 0);
            checkEnumeration(classes[i], 1);
            checkEnumeration(classes[i], 100); /* more than one batch */
        }
    }
    return TEST_RESULT;
}
