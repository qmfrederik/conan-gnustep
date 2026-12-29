/*
 * Prints how a table behaves when its columns don't cover the enclosing scroll
 * view.  The output of Cocoa (on macOS) is the reference for GNUstep, so this
 * only uses API which both have.
 */
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#include <stdio.h>

#import "measure.h"

@interface MeasureTarget : NSObject
{
  NSMutableString *events;
}
- (NSString *) takeEvents;
@end

@implementation MeasureTarget

- (id) init
{
  if ((self = [super init]) != nil)
    {
      events = [NSMutableString new];
    }
  return self;
}

- (void) dealloc
{
  [events release];
  [super dealloc];
}

- (void) record: (NSString *)name table: (NSTableView *)table
{
  [events appendFormat: @" %@(clickedColumn=%ld clickedRow=%ld)", name,
    (long)[table clickedColumn], (long)[table clickedRow]];
}

- (void) action: (id)sender
{
  [self record: @"action" table: sender];
}

- (void) doubleAction: (id)sender
{
  [self record: @"doubleAction" table: sender];
}

- (NSString *) takeEvents
{
  NSString *result = [NSString stringWithString: events];

  [events setString: @""];
  return [result length] > 0 ? result : @" none";
}

- (NSInteger) numberOfRowsInTableView: (NSTableView *)tableView
{
  return 3;
}

- (id) tableView: (NSTableView *)tableView
objectValueForTableColumn: (NSTableColumn *)column
             row: (NSInteger)row
{
  return @"x";
}

@end

static void
PrintGeometry(const char *step, NSScrollView *scrollView, NSTableView *table)
{
  NSArray *columns = [table tableColumns];
  CGFloat clipWidth = NSWidth([[scrollView contentView] bounds]);
  NSUInteger i;

  [scrollView tile];
  [table tile];

  printf("  %s: clip=%g table=%g header=%g row=%g columns=[", step, clipWidth,
         NSWidth([table frame]), NSWidth([[table headerView] frame]),
         [table numberOfRows] > 0 ? NSWidth([table rectOfRow: 0]) : 0.0);
  for (i = 0; i < [columns count]; i++)
    {
      NSTableColumn *column = [columns objectAtIndex: i];

      printf("%s%g%s", i > 0 ? " " : "", [column width],
             [column isHidden] ? "(hidden)" : "");
    }
  printf("]\n");

  /* Near the right edge of the visible area */
  printf("    columnAtPoint(clip - 5)=%ld",
         (long)[table columnAtPoint: NSMakePoint(clipWidth - 5, 5)]);
  @try
    {
      NSIndexSet *indexes = [table columnIndexesInRect:
        NSMakeRect(0, 0, clipWidth, 10)];

      printf(" columnIndexesInRect(visible width)=%lu",
             (unsigned long)[indexes count]);
      indexes = [table columnIndexesInRect:
        NSMakeRect(clipWidth - 10, 0, 5, 10)];
      printf(" columnIndexesInRect(right edge)=%lu\n",
             (unsigned long)[indexes count]);
    }
  @catch (NSException *exception)
    {
      printf(" columnIndexesInRect raised %s\n", [[exception name] UTF8String]);
    }
}

/* Clicks the second row, 5 pt from the right edge of the visible area. */
static void
Click(NSWindow *window, NSScrollView *scrollView, NSTableView *table,
      MeasureTarget *target, NSInteger clickCount)
{
  NSPoint point;
  NSEvent *down;
  NSEvent *up;

  point = NSMakePoint(NSWidth([[scrollView contentView] bounds]) - 5,
                      NSMidY([table rectOfRow: 1]));
  point = [table convertPoint: point toView: nil];
  down = [NSEvent mouseEventWithType: NSLeftMouseDown
                            location: point
                       modifierFlags: 0
                           timestamp: [[NSProcessInfo processInfo] systemUptime]
                        windowNumber: [window windowNumber]
                             context: nil
                         eventNumber: 0
                          clickCount: clickCount
                            pressure: 1.0];
  up = [NSEvent mouseEventWithType: NSLeftMouseUp
                          location: point
                     modifierFlags: 0
                         timestamp: [[NSProcessInfo processInfo] systemUptime]
                      windowNumber: [window windowNumber]
                           context: nil
                       eventNumber: 0
                        clickCount: clickCount
                          pressure: 0.0];

  /* Queue the mouse up first: mouseDown waits for it. */
  [NSApp postEvent: up atStart: NO];
#ifdef __APPLE__
  /* Synthetic mouse tracking is not reliable on headless macOS runners.
   * Geometry-only measurement is still useful here; do not enter
   * NSTableView -mouseDown:'s tracking loop. */
  printf("  %s synthetic click skipped on macOS\n",
         clickCount == 1 ? "single" : "double");
#else
  [window sendEvent: down];
  printf("  %s click right of the columns:%s selectedRow=%ld\n",
         clickCount == 1 ? "single" : "double",
         [[target takeEvents] UTF8String], (long)[table selectedRow]);
#endif
}

static void
Measure(const char *name, const CGFloat *widths, const CGFloat *maxWidths,
        NSUInteger count, NSInteger hidden, BOOL autoresize)
{
  NSWindow *window;
  NSScrollView *scrollView;
  NSTableView *table;
  MeasureTarget *target = [MeasureTarget new];
  NSUInteger i;

  printf("\n%s\n", name);

  window = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 700, 200)
                                       styleMask: NSTitledWindowMask
                                         backing: NSBackingStoreBuffered
                                           defer: NO];
  [window setReleasedWhenClosed: NO];
  scrollView = [[NSScrollView alloc]
    initWithFrame: NSMakeRect(0, 0, 400, 150)];
  table = [[NSTableView alloc]
    initWithFrame: [[scrollView contentView] bounds]];
#ifdef __APPLE__
  /* The default style of recent versions adds insets, which hide the basic
   * geometry. */
  if (@available(macOS 11.0, *))
    {
      [table setStyle: NSTableViewStylePlain];
    }
#endif

  for (i = 0; i < count; i++)
    {
      NSTableColumn *column = [[NSTableColumn alloc] initWithIdentifier:
        [NSString stringWithFormat: @"%lu", (unsigned long)i]];

      [column setMinWidth: 10];
      [column setMaxWidth: maxWidths[i]];
      [column setWidth: widths[i]];
      [column setEditable: NO];
      [table addTableColumn: column];
      [column release];
    }
  if (hidden >= 0)
    {
      [[[table tableColumns] objectAtIndex: hidden] setHidden: YES];
    }
#ifdef __APPLE__
  [table setColumnAutoresizingStyle: autoresize
    ? NSTableViewUniformColumnAutoresizingStyle
    : NSTableViewNoColumnAutoresizing];
#else
  [table setAutoresizesAllColumnsToFit: autoresize];
#endif
  [table setDataSource: (id)target];
  [table setTarget: target];
  [table setAction: @selector(action:)];
  [table setDoubleAction: @selector(doubleAction:)];
  [scrollView setDocumentView: table];
  [[window contentView] addSubview: scrollView];
  [window makeKeyAndOrderFront: nil];
  [table reloadData];
  [window display];

  PrintGeometry("initial", scrollView, table);
  if (autoresize)
    {
      [table sizeToFit];
      PrintGeometry("after sizeToFit", scrollView, table);
    }
  Click(window, scrollView, table, target, 1);
  Click(window, scrollView, table, target, 2);

  [scrollView setFrameSize: NSMakeSize(600, 150)];
  PrintGeometry("widened to 600", scrollView, table);
  [scrollView setFrameSize: NSMakeSize(150, 150)];
  PrintGeometry("narrowed to 150", scrollView, table);
  [scrollView setFrameSize: NSMakeSize(400, 150)];
  PrintGeometry("back to 400", scrollView, table);
  [table sizeLastColumnToFit];
  PrintGeometry("after sizeLastColumnToFit", scrollView, table);
  fflush(stdout);

  [window orderOut: nil];
  [table release];
  [scrollView release];
  [window release];
  [target release];
}

typedef struct
{
  const char *name;
  const char *title;
  BOOL capped;
  NSUInteger count;
  NSInteger hidden;
} MeasureCase;

/* Keep in sync with MEASUREMENTS in CMakeLists.txt, which runs each case
 * (as fixed/<name> and autoresize/<name>) as a separate test. */
static const MeasureCase cases[] = {
  { "narrow", "Columns narrower than the clip view", NO, 3, -1 },
  { "capped", "Columns with maximum widths", YES, 3, -1 },
  { "last-hidden", "Last column hidden", YES, 3, 2 },
  { "middle-hidden", "Middle column hidden", YES, 3, 1 },
  { "no-columns", "No columns", YES, 0, -1 },
};

int
MeasureTables(NSString *name)
{
  const CGFloat widths[] = { 70, 50, 40 };
  const CGFloat capped[] = { 80, 70, 100 };
  const CGFloat uncapped[] = { 1000, 1000, 1000 };
  BOOL all = [name isEqualToString: @"all"];
  BOOL found = NO;
  BOOL autoresize;
  NSUInteger i;

  /* Don't lose the output when redirected to a file and the process hangs. */
  setvbuf(stdout, NULL, _IONBF, 0);

  for (autoresize = NO; autoresize <= YES; autoresize++)
    {
      for (i = 0; i < sizeof(cases) / sizeof(cases[0]); i++)
        {
          NSString *caseName = [NSString stringWithFormat: @"%s/%s",
            autoresize ? "autoresize" : "fixed", cases[i].name];
          NSString *title;

          if (!all && ![name isEqualToString: caseName])
            {
              continue;
            }
          found = YES;
          title = [NSString stringWithFormat: @"[%@] %s", caseName,
            cases[i].title];
          Measure([title UTF8String], widths,
                  cases[i].capped ? capped : uncapped, cases[i].count,
                  cases[i].hidden, autoresize);
        }
    }
  fflush(stdout);

  if (!found)
    {
      fprintf(stderr, "Unknown measurement '%s'; use all, fixed/<case> or "
              "autoresize/<case>\n", [name UTF8String]);
      return 2;
    }
  return 0;
}
