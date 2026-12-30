/* Requests against the server of run-with-server.py, whose base URL is the first argument of the test. */
#import <Foundation/Foundation.h>

static NSMutableURLRequest *
requestFor(const char *base, NSString *path)
{
    NSURL *url = [NSURL URLWithString: [NSString stringWithFormat: @"%s%@", base, path]];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL: url];
    [request setCachePolicy: NSURLRequestReloadIgnoringLocalCacheData];
    return request;
}

/* Performs the request with the shared NSURLSession, and returns the body. */
static NSData *
fetch(NSURLRequest *request, NSHTTPURLResponse **response, NSError **error)
{
    __block BOOL done = NO;
    __block NSData *body = nil;
    __block NSURLResponse *received = nil;
    __block NSError *failure = nil;

    [[[NSURLSession sharedSession] dataTaskWithRequest: request
                                     completionHandler: ^(NSData *data, NSURLResponse *reply, NSError *problem) {
        body = [data retain];
        received = [reply retain];
        failure = [problem retain];
        done = YES;
    }] resume];

    NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow: 20];
    while (!done && [deadline timeIntervalSinceNow] > 0) {
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.01]];
        [NSThread sleepForTimeInterval: 0.01];
    }

    if (response != NULL)
        *response = (NSHTTPURLResponse *)[received autorelease];
    if (error != NULL)
        *error = [failure autorelease];
    return [body autorelease];
}

static NSString *
text(NSData *data)
{
    return data == nil ? nil : [[[NSString alloc] initWithData: data encoding: NSUTF8StringEncoding] autorelease];
}
